import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'firebase_options.dart';

bool firebaseReady = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    firebaseReady = true;
  } catch (_) {
    firebaseReady = false;
  }
  runApp(const PrimeArenaApp());
}

const Color bg = Color(0xFF080611);
const Color panel = Color(0xFF171126);
const Color red = Color(0xFFFF3158);
const Color purple = Color(0xFF9B4DFF);
const Color gold = Color(0xFFFFD36E);
const Color lilac = Color(0xFFD8B5FF);

class PrimeArenaApp extends StatelessWidget {
  const PrimeArenaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PRIME ARENA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class AppPrefs {
  static bool sound = true;
  static bool vibration = true;
}

class FeedbackService {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> tap() async {
    if (AppPrefs.vibration) {
      await HapticFeedback.selectionClick();
    }
    if (AppPrefs.sound) {
      try {
        await _player.stop();
        await _player.play(AssetSource('audio/button.mp3'));
      } catch (_) {
        // Sound is optional; app remains usable if playback is unavailable.
      }
    }
  }
}

// ---------------------------------------------------------------------------
// Splash
// ---------------------------------------------------------------------------

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<Timer> _timers = [];
  AudioPlayer? _introPlayer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 850))..forward();

    if (AppPrefs.sound) {
      _introPlayer = AudioPlayer();
      _introPlayer!.play(AssetSource('audio/intro.mp3')).catchError((_) {});
    }

    if (AppPrefs.vibration) {
      HapticFeedback.lightImpact();
      _timers.add(Timer(const Duration(milliseconds: 850), () {
        if (mounted) HapticFeedback.selectionClick();
      }));
      _timers.add(Timer(const Duration(milliseconds: 1750), () {
        if (mounted) HapticFeedback.selectionClick();
      }));
      _timers.add(Timer(const Duration(milliseconds: 2650), () {
        if (mounted) HapticFeedback.lightImpact();
      }));
    }

    _timers.add(Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const AuthGate()),
        );
      }
    }));
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _introPlayer?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.15),
            radius: 1.05,
            colors: [Color(0xFF48156A), Color(0xFF1B0D32), bg],
          ),
        ),
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: .82, end: 1).animate(
              CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(38),
                      boxShadow: [BoxShadow(color: purple.withOpacity(.45), blurRadius: 36, spreadRadius: 3)],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset('assets/images/prime_arena_icon.png', fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 22),
                  const Text('PRIME ARENA', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  const SizedBox(height: 8),
                  const Text('ENTER THE ARENA', style: TextStyle(color: Color(0xFFC58BFF), letterSpacing: 4, fontSize: 11)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Auth (Firebase)
// ---------------------------------------------------------------------------

String authErrorText(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-email':
        return 'Email sahi nahi hai.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Email ya password galat hai.';
      case 'user-disabled':
        return 'Ye account band kar diya gaya hai.';
      case 'email-already-in-use':
        return 'Is email se account pehle se bana hai.';
      case 'weak-password':
        return 'Password kam se kam 6 characters ka rakho.';
      case 'network-request-failed':
        return 'Internet check karo aur dobara try karo.';
      case 'too-many-requests':
        return 'Bahut zyada try ho gaye. Thodi der baad try karo.';
      default:
        return 'Error: ${e.message ?? e.code}';
    }
  }
  return 'Kuch galat ho gaya. Dobara try karo.';
}

void showMsg(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

InputDecoration authField(String hint, IconData icon, {Widget? suffix}) {
  return InputDecoration(
    prefixIcon: Icon(icon, color: purple),
    suffixIcon: suffix,
    hintText: hint,
    filled: true,
    fillColor: panel,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: purple.withOpacity(.5)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: purple.withOpacity(.5)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: purple, width: 1.6),
    ),
  );
}

class AuthBackground extends StatelessWidget {
  final Widget child;
  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D0D31), bg, Color(0xFF180A20)],
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}

class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  const GradientButton({super.key, required this.label, required this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [red, purple]),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: purple.withOpacity(.22), blurRadius: 16)],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          onPressed: loading ? null : onPressed,
          child: loading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
              : Text(label, style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    if (!firebaseReady) return const LoginScreen();
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: purple)));
        }
        if (snapshot.hasData) return const HomeScreen();
        return const LoginScreen();
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _hide = true;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool _checkReady() {
    if (!firebaseReady) {
      showMsg(context, 'Firebase setup nahi hua. google-services.json check karo.');
      return false;
    }
    return true;
  }

  Future<void> _signIn() async {
    await FeedbackService.tap();
    if (!mounted || !_checkReady()) return;
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      showMsg(context, 'Email aur password dono daalo.');
      return;
    }
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      if (mounted) showMsg(context, authErrorText(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _google() async {
    await FeedbackService.tap();
    if (!mounted || !_checkReady()) return;
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.signInWithProvider(GoogleAuthProvider());
    } catch (e) {
      final cancelled = e is FirebaseAuthException &&
          (e.code == 'web-context-canceled' || e.code == 'canceled' || e.code == 'popup-closed-by-user');
      if (mounted && !cancelled) showMsg(context, authErrorText(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _forgot() async {
    await FeedbackService.tap();
    if (!mounted || !_checkReady()) return;
    final email = _email.text.trim();
    if (email.isEmpty) {
      showMsg(context, 'Pehle upar email daalo.');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) showMsg(context, 'Password reset link email par bhej diya.');
    } catch (e) {
      if (mounted) showMsg(context, authErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: purple.withOpacity(.4), blurRadius: 26)],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset('assets/images/prime_arena_icon.png', fit: BoxFit.cover),
                ),
                const SizedBox(height: 16),
                const Text('PRIME ARENA', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2)),
                const SizedBox(height: 4),
                const Text('Login to enter the arena', style: TextStyle(color: Colors.white60, fontSize: 12)),
                const SizedBox(height: 28),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: authField('Email', Icons.email_rounded),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _password,
                  obscureText: _hide,
                  autofillHints: const [AutofillHints.password],
                  decoration: authField(
                    'Password',
                    Icons.lock_rounded,
                    suffix: IconButton(
                      icon: Icon(_hide ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.white54),
                      onPressed: () => setState(() => _hide = !_hide),
                    ),
                  ),
                  onSubmitted: (_) => _signIn(),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _forgot,
                    child: const Text('Forgot password?', style: TextStyle(color: lilac, fontSize: 12)),
                  ),
                ),
                const SizedBox(height: 4),
                GradientButton(label: 'SIGN IN', onPressed: _signIn, loading: _busy),
                const SizedBox(height: 18),
                const Row(
                  children: [
                    Expanded(child: Divider(color: Colors.white24)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('OR', style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 2)),
                    ),
                    Expanded(child: Divider(color: Colors.white24)),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: panel,
                      side: BorderSide(color: purple.withOpacity(.6)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: _busy ? null : _google,
                    icon: const Text('G', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFFFFD36E))),
                    label: const Text('SIGN IN WITH GOOGLE', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Naya hai? ", style: TextStyle(color: Colors.white60)),
                    GestureDetector(
                      onTap: () async {
                        await FeedbackService.tap();
                        if (context.mounted) {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
                        }
                      },
                      child: const Text('CREATE ACCOUNT', style: TextStyle(color: red, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _hide = true;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    await FeedbackService.tap();
    if (!mounted) return;
    if (!firebaseReady) {
      showMsg(context, 'Firebase setup nahi hua. google-services.json check karo.');
      return;
    }
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      showMsg(context, 'Email aur password dono daalo.');
      return;
    }
    if (password.length < 6) {
      showMsg(context, 'Password kam se kam 6 characters ka rakho.');
      return;
    }
    if (password != _confirm.text) {
      showMsg(context, 'Dono password match nahi karte.');
      return;
    }
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    } catch (e) {
      if (mounted) showMsg(context, authErrorText(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CREATE ACCOUNT')),
      body: AuthBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: authField('Email', Icons.email_rounded),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _password,
                  obscureText: _hide,
                  decoration: authField(
                    'Password (min 6 characters)',
                    Icons.lock_rounded,
                    suffix: IconButton(
                      icon: Icon(_hide ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.white54),
                      onPressed: () => setState(() => _hide = !_hide),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _confirm,
                  obscureText: _hide,
                  decoration: authField('Confirm password', Icons.lock_outline_rounded),
                  onSubmitted: (_) => _register(),
                ),
                const SizedBox(height: 22),
                GradientButton(label: 'CREATE ACCOUNT', onPressed: _register, loading: _busy),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Home
// ---------------------------------------------------------------------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        title: const Text('PRIME ARENA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        actions: [
          IconButton(
            tooltip: 'Wallet options (demo)',
            onPressed: () async {
              await FeedbackService.tap();
              if (context.mounted) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen()));
              }
            },
            icon: const Icon(Icons.currency_rupee_rounded, color: gold),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () async {
              await FeedbackService.tap();
              if (context.mounted) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              }
            },
            icon: const Icon(Icons.settings_rounded, color: Colors.white),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1D0D31), bg, Color(0xFF180A20)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  colors: [Color(0xFF55205E), Color(0xFF251342), Color(0xFF171020)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: purple.withOpacity(.65)),
                boxShadow: [BoxShadow(color: purple.withOpacity(.18), blurRadius: 28, offset: const Offset(0, 10))],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WELCOME TO', style: TextStyle(color: Colors.white70, letterSpacing: 3, fontSize: 11)),
                  SizedBox(height: 5),
                  Text('THE ARENA', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                  SizedBox(height: 7),
                  Text('Your battleground. Your moment.', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'FEATURED GAME',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 2, color: lilac),
            ),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () async {
                await FeedbackService.tap();
                if (context.mounted) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomModesScreen()));
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: red.withOpacity(.65), width: 1.2),
                  boxShadow: [BoxShadow(color: red.withOpacity(.14), blurRadius: 22)],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset('assets/images/free_fire_max.png', width: double.infinity, height: 230, fit: BoxFit.cover),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 15, 16, 17),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('FREE FIRE MAX', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                                SizedBox(height: 4),
                                Text('Tap for CS, Lone Wolf & BR Customs', style: TextStyle(color: Colors.white60, fontSize: 12)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [red, purple]),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Center(
              child: Text('PLAY • COMPETE • CONQUER', style: TextStyle(color: Colors.white38, letterSpacing: 2, fontSize: 10)),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Custom modes
// ---------------------------------------------------------------------------

class CustomModesScreen extends StatelessWidget {
  const CustomModesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final modes = <Map<String, Object>>[
      {
        'title': 'CS CUSTOMS',
        'subtitle': 'Clash Squad • Tactical Round Battles',
        'badge': '4v4 / 2v2',
        'image': 'assets/images/cs_customs.png',
        'accent': red,
      },
      {
        'title': 'LONE WOLF CUSTOMS',
        'subtitle': '1v1 / 2v2 • Iron Cage Duels',
        'badge': 'LONE WOLF',
        'image': 'assets/images/lone_wolf.jpg',
        'accent': gold,
      },
      {
        'title': 'BR CUSTOMS',
        'subtitle': 'Battle Royale • Survival & Kills',
        'badge': 'SQUAD / SOLO',
        'image': 'assets/images/br_customs.png',
        'accent': purple,
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('FREE FIRE MAX CUSTOMS')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1D0D31), bg, Color(0xFF180A20)],
          ),
        ),
        child: ListView.separated(
          padding: const EdgeInsets.all(18),
          itemCount: modes.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final item = modes[index];
            final String title = item['title']! as String;
            final String subtitle = item['subtitle']! as String;
            final String badge = item['badge']! as String;
            final String imagePath = item['image']! as String;
            final Color accent = item['accent']! as Color;

            return InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () async {
                await FeedbackService.tap();
                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TournamentScreen(modeTitle: title, bannerImage: imagePath),
                    ),
                  );
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: accent.withOpacity(.65), width: 1.2),
                  boxShadow: [BoxShadow(color: accent.withOpacity(.14), blurRadius: 20)],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ModeImage(path: imagePath, height: 175),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: accent.withOpacity(.16),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: accent.withOpacity(.5)),
                                  ),
                                  child: Text(
                                    badge,
                                    style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                                const SizedBox(height: 3),
                                Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: Colors.white70, size: 28),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tournament
// ---------------------------------------------------------------------------

class ModeImage extends StatelessWidget {
  final String path;
  final double height;

  const ModeImage({super.key, required this.path, required this.height});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: double.infinity,
        height: height,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF55205E), Color(0xFF171020)]),
        ),
        child: const Icon(Icons.sports_esports_rounded, size: 54, color: Colors.white38),
      ),
    );
  }
}

class TournamentScreen extends StatelessWidget {
  final String modeTitle;
  final String bannerImage;

  const TournamentScreen({
    super.key,
    required this.modeTitle,
    required this.bannerImage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(modeTitle)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: ModeImage(path: bannerImage, height: 165),
          ),
          const SizedBox(height: 18),
          const Text(
            'UPCOMING CUSTOMS',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 2, color: lilac),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: purple.withOpacity(.45)),
            ),
            child: const Column(
              children: [
                Icon(Icons.emoji_events_outlined, size: 48, color: Colors.white38),
                SizedBox(height: 12),
                Text('No tournaments yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                SizedBox(height: 6),
                Text(
                  'New customs will appear here soon.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Wallet (demo only)
// ---------------------------------------------------------------------------

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final TextEditingController _custom = TextEditingController();
  int? selectedAmount;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  int? _resolveAmount() {
    final rawText = _custom.text.trim();
    if (rawText.isNotEmpty) {
      return int.tryParse(rawText);
    }
    return selectedAmount;
  }

  @override
  Widget build(BuildContext context) {
    const amounts = [20, 50, 60, 80, 100, 150];
    final int? effectiveAmount = _resolveAmount();

    return Scaffold(
      appBar: AppBar(title: const Text('ADD AMOUNT')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF29113D), bg, Color(0xFF1B0B24)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(colors: [Color(0xFF63306D), Color(0xFF24143D), Color(0xFF171020)]),
                border: Border.all(color: gold.withOpacity(.6)),
                boxShadow: [BoxShadow(color: purple.withOpacity(.22), blurRadius: 24)],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CUSTOM ADD', style: TextStyle(color: gold, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  SizedBox(height: 7),
                  Text('Choose an amount', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
                  SizedBox(height: 5),
                  Text('Select a preset amount or enter your own.', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _custom,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.currency_rupee_rounded, color: gold),
                hintText: 'Enter custom amount',
                filled: true,
                fillColor: panel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: purple.withOpacity(.5)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: purple.withOpacity(.5)),
                ),
              ),
              onChanged: (_) => setState(() => selectedAmount = null),
            ),
            const SizedBox(height: 18),
            const Text('QUICK AMOUNTS', style: TextStyle(color: lilac, fontWeight: FontWeight.w800, letterSpacing: 2)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: amounts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final amount = amounts[index];
                final active = selectedAmount == amount && _custom.text.trim().isEmpty;
                return InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () async {
                    await FeedbackService.tap();
                    setState(() {
                      selectedAmount = amount;
                      _custom.clear();
                    });
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: active
                          ? const LinearGradient(colors: [red, purple])
                          : const LinearGradient(colors: [Color(0xFF28163C), Color(0xFF171020)]),
                      border: Border.all(color: active ? gold : purple.withOpacity(.45)),
                    ),
                    child: Text('₹$amount', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [red, purple]),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: purple.withOpacity(.22), blurRadius: 16)],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () async {
                    final amount = _resolveAmount();
                    if (amount == null || amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter or select a valid amount.')),
                      );
                      return;
                    }
                    await FeedbackService.tap();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('₹$amount selected (demo only — no payment).')),
                      );
                    }
                  },
                  child: Text(
                    effectiveAmount != null && effectiveAmount > 0
                        ? 'CONTINUE WITH ₹$effectiveAmount'
                        : 'ADD CUSTOM AMOUNT',
                    style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.06),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Demo screen only — no money is collected and no payment is processed.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _settingTile(
            icon: AppPrefs.sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            title: 'Button Sound',
            subtitle: 'Play the supplied tap sound',
            value: AppPrefs.sound,
            onChanged: (v) async {
              setState(() => AppPrefs.sound = v);
              if (v) await FeedbackService.tap();
            },
          ),
          const SizedBox(height: 12),
          _settingTile(
            icon: Icons.vibration_rounded,
            title: 'Haptic Feedback',
            subtitle: 'Vibrate on taps and actions',
            value: AppPrefs.vibration,
            onChanged: (v) {
              setState(() => AppPrefs.vibration = v);
              if (v) HapticFeedback.mediumImpact();
            },
          ),
          const SizedBox(height: 20),
          Card(
            color: panel,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: purple.withOpacity(.45)),
            ),
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded, color: purple),
              title: const Text('About'),
              subtitle: const Text('App information and credits'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await FeedbackService.tap();
                if (context.mounted) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: panel,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: red.withOpacity(.45)),
            ),
            child: ListTile(
              leading: const Icon(Icons.logout_rounded, color: red),
              title: const Text('Logout'),
              subtitle: Text(firebaseReady ? (FirebaseAuth.instance.currentUser?.email ?? 'Signed in') : ''),
              onTap: () async {
                await FeedbackService.tap();
                if (firebaseReady) await FirebaseAuth.instance.signOut();
                if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: purple.withOpacity(.35)),
      ),
      child: SwitchListTile(
        secondary: Icon(icon, color: purple),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        value: value,
        activeColor: red,
        onChanged: onChanged,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// About
// ---------------------------------------------------------------------------

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ABOUT')),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(22),
          padding: const EdgeInsets.all(26),
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(colors: [Color(0xFF3A1550), Color(0xFF171020)]),
            border: Border.all(color: purple.withOpacity(.55)),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.emoji_events_rounded, size: 58, color: red),
              SizedBox(height: 14),
              Text('PRIME ARENA', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              SizedBox(height: 24),
              Text('Developer', style: TextStyle(color: Colors.white54)),
              SizedBox(height: 4),
              Text('henrycom', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 18),
              Text('Owner', style: TextStyle(color: Colors.white54)),
              SizedBox(height: 4),
              Text('primegamerzmax', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

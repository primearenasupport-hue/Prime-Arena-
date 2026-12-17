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

const Color bg = Color(0xFF12002B);
const Color panel = Color(0xFF240046);
const Color red = Color(0xFFFF3158);
const Color purple = Color(0xFF7B2FFF);
const Color gold = Color(0xFFFFC107);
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
                    icon: const Text('G', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFFFFC107))),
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
// Home - Updated design (photo jaisa) - Firebase/Auth/Splash upar same hai
// ---------------------------------------------------------------------------
int demoBalance = 0; // Real balance: shuru me 0, deposit approve hone par badhega

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  @override Widget build(BuildContext context) {
    final pages = [
      _HomeTab(go: (i) => setState(() => tab = i)),
      const CustomModesScreen(),
      const LeaderboardScreen(),
      const WalletScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab, onTap: (i) async { await FeedbackService.tap(); setState(() => tab = i); },
        backgroundColor: const Color(0xFF1A0033), selectedItemColor: gold, unselectedItemColor: Colors.white60, type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events_rounded), label: 'Tournaments'),
          BottomNavigationBarItem(icon: Icon(Icons.leaderboard_rounded), label: 'Leaderboard'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_rounded), label: 'Wallet'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

Widget _bg(Widget child) => Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2A005E), bg, Color(0xFF0A0018)])), child: child);

class _HomeTab extends StatelessWidget {
  final void Function(int) go; const _HomeTab({required this.go});
  @override Widget build(BuildContext context) {
    return _bg(SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('👑 PRIME ARENA', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: gold)),
        Row(children: [
          GestureDetector(onTap: () => go(3), child: Chip(backgroundColor: panel, label: Text('🪙 ₹$demoBalance', style: const TextStyle(fontWeight: FontWeight.bold)))),
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())), icon: const Icon(Icons.settings_rounded)),
        ]),
      ]),
      const SizedBox(height: 8),
      Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: purple), boxShadow: [BoxShadow(color: purple.withOpacity(.5), blurRadius: 24)]), clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          Image.asset('assets/images/free_fire_max.png', height: 210, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(height: 210, color: const Color(0xFF5A00C8))),
          Container(height: 210, decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black.withOpacity(.75), Colors.transparent]))),
          Positioned(left: 18, top: 18, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('GRAND\nTOURNAMENT', style: TextStyle(fontSize: 32, height: 1, fontWeight: FontWeight.w900)),
            const Text('WIN UPTO ₹1,00,000', style: TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: () => go(1), style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black), child: const Text('JOIN NOW', style: TextStyle(fontWeight: FontWeight.w900))),
          ])),
        ])),
      const SizedBox(height: 20),
      const Text('Tournaments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      Container(margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: purple.withOpacity(.6))), child: const Column(children: [Icon(Icons.emoji_events_rounded, size: 44, color: gold), SizedBox(height: 10), Text('Abhi koi match live nahi hai', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)), SizedBox(height: 6), Text('Naye matches admin panel se jald aayenge', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60))])),
    ])));
  }
  Widget _tCard(BuildContext context, String name, String prize, String img, bool live) => Card(color: panel, margin: const EdgeInsets.only(top: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: purple.withOpacity(.6))),
    child: ListTile(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TournamentScreen(modeTitle: name, bannerImage: img))),
      leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(img, width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(width: 56, height: 56, color: purple, child: const Icon(Icons.emoji_events, color: gold)))),
      title: Row(children: [Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w900))), if (live) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)), child: const Text('LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)))]),
      subtitle: Text('$prize\nStarts in 00:12:45'),
      trailing: ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TournamentScreen(modeTitle: name, bannerImage: img))), style: ElevatedButton.styleFrom(backgroundColor: purple, foregroundColor: Colors.white), child: const Text('Join')),
    ));
}

class CustomModesScreen extends StatelessWidget {
  const CustomModesScreen({super.key});
  @override Widget build(BuildContext context) {
    final modes = <List<String>>[
      ['CS CUSTOMS','Clash Squad - 4v4 / 2v2','assets/images/cs_customs.png'],
      ['LONE WOLF CUSTOMS','1v1 / 2v2 - Iron Cage Duels','assets/images/lone_wolf.jpg'],
      ['BR CUSTOMS','Battle Royale - Squad / Solo','assets/images/br_customs.png'],
    ];
    return _bg(SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Tournaments', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      ...modes.map((m) => GestureDetector(
        onTap: () async { await FeedbackService.tap(); if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => TournamentScreen(modeTitle: m[0], bannerImage: m[2]))); },
        child: Container(margin: const EdgeInsets.only(top: 16), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: purple.withOpacity(.65))), clipBehavior: Clip.antiAlias,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ModeImage(path: m[2], height: 165), Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m[0], style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)), Text(m[1], style: const TextStyle(color: Colors.white60))]))]),
        ))),
    ])));
  }
}

class ModeImage extends StatelessWidget {
  final String path; final double height;
  const ModeImage({super.key, required this.path, required this.height});
  @override Widget build(BuildContext context) => Image.asset(path, width: double.infinity, height: height, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(width: double.infinity, height: height, alignment: Alignment.center, color: const Color(0xFF3D0099), child: const Icon(Icons.sports_esports_rounded, size: 54, color: Colors.white38)));
}

class TournamentScreen extends StatefulWidget {
  final String modeTitle; final String bannerImage;
  const TournamentScreen({super.key, required this.modeTitle, required this.bannerImage});
  @override State<TournamentScreen> createState() => _TournamentScreenState();
}
class _TournamentScreenState extends State<TournamentScreen> {
  int secs = 765; Timer? timer;
  @override void initState() { super.initState(); timer = Timer.periodic(const Duration(seconds: 1), (_) { if (secs > 0 && mounted) setState(() => secs--); }); }
  @override void dispose() { timer?.cancel(); super.dispose(); }
  @override Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Tournament')),
      body: _bg(ListView(padding: const EdgeInsets.all(16), children: [
        ClipRRect(borderRadius: BorderRadius.circular(22), child: ModeImage(path: widget.bannerImage, height: 180)),
        const SizedBox(height: 14),
        Text(widget.modeTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const Text('₹50,000 PRIZE POOL', textAlign: TextAlign.center, style: TextStyle(color: gold, fontSize: 21, fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        const Center(child: Text('Tournament Ends In')),
        Center(child: Text('${two(secs ~/ 3600)} : ${two((secs % 3600) ~/ 60)} : ${two(secs % 60)}', style: const TextStyle(color: gold, fontSize: 34, fontWeight: FontWeight.w900))),
        const SizedBox(height: 12),
        const Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [Text('Entry Fee\n₹49', textAlign: TextAlign.center), Text('Players\n10,000+', textAlign: TextAlign.center), Text('Your Rank\n#125', textAlign: TextAlign.center), Text('Your Score\n2450', textAlign: TextAlign.center)]),
        const SizedBox(height: 20),
        const Text('Tournament Rules', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const Text('• Solo Mode\n• Map: Bermuda\n• No Emulators\n• No Hacks / Team-up\n• Room ID match se 10 min pehle milega'),
        const SizedBox(height: 24),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () async { await FeedbackService.tap(); if (context.mounted) showMsg(context, '✅ Joined! Room ID match time par milega'); }, style: ElevatedButton.styleFrom(backgroundColor: purple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: const Text('Join Match', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)))),
      ])));
  }
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});
  @override Widget build(BuildContext context) {
    final rows = <List<String>>[['ProPlayerFF','125,000'],['GamingKing','98,500'],['FreeFirePro','87,250'],['IT_Rahul','76,900'],['LegendGamer','72,410'],['DarkKing','68,800']];
    return _bg(SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Leaderboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 18),
      const Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [Text('🥈\nGamingKing\n98,500', textAlign: TextAlign.center), Text('👑\nProPlayerFF\n125,000', textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: gold)), Text('🥉\nFreeFirePro\n87,250', textAlign: TextAlign.center)]),
      const SizedBox(height: 16),
      ...List.generate(rows.length, (i) => Card(color: panel, child: ListTile(leading: CircleAvatar(backgroundColor: purple, child: Text('${i + 1}')), title: Text(rows[i][0], style: const TextStyle(fontWeight: FontWeight.bold)), trailing: Text(rows[i][1], style: const TextStyle(color: gold, fontWeight: FontWeight.w900))))),
    ])));
  }
}

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override State<WalletScreen> createState() => _WalletScreenState();
}
class _WalletScreenState extends State<WalletScreen> {
  int amount = 250; bool deposit = true;
  @override Widget build(BuildContext context) {
    final methods = deposit ? ['UPI','Paytm','Google Pay','PhonePe'] : ['UPI','Paytm','Bank Transfer'];
    return _bg(SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      Text(deposit ? 'Deposit' : 'Withdrawal', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF5A00C8), Color(0xFF2A005E)]), border: Border.all(color: gold.withOpacity(.6))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(deposit ? 'Your Balance' : 'Available Balance'), Text('₹$demoBalance', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900))]), const Text('🪙', style: TextStyle(fontSize: 42))])),
      const SizedBox(height: 14),
      Row(children: [Expanded(child: ElevatedButton(onPressed: () => setState(() => deposit = true), style: ElevatedButton.styleFrom(backgroundColor: deposit ? purple : panel, foregroundColor: Colors.white), child: const Text('Deposit'))), const SizedBox(width: 10), Expanded(child: ElevatedButton(onPressed: () => setState(() => deposit = false), style: ElevatedButton.styleFrom(backgroundColor: !deposit ? purple : panel, foregroundColor: Colors.white), child: const Text('Withdrawal')))]),
      if (deposit) ...[
        const SizedBox(height: 16),
        Wrap(spacing: 10, children: [20,50,100,250,500,1000].map((a) => ChoiceChip(label: Text('₹$a'), selected: amount == a, selectedColor: gold, onSelected: (_) => setState(() => amount = a))).toList()),
        Container(margin: const EdgeInsets.only(top: 14), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF3D0099), borderRadius: BorderRadius.circular(16)), child: const Text('🎁 Get 100% Bonus on your first deposit!')),
      ],
      const SizedBox(height: 16),
      Text(deposit ? 'Select Payment Method' : 'Select Withdrawal Method', style: const TextStyle(fontWeight: FontWeight.w900)),
      ...methods.map((m) => Card(color: panel, child: ListTile(leading: const Icon(Icons.payment_rounded, color: gold), title: Text(m), subtitle: Text(deposit ? 'Instant Deposit' : 'Instant Withdrawal'), trailing: const Icon(Icons.chevron_right)))),
      const SizedBox(height: 18),
      SizedBox(width: double.infinity, child: ElevatedButton(
        onPressed: () async { await FeedbackService.tap(); if (!context.mounted) return; if (deposit) { Navigator.push(context, MaterialPageRoute(builder: (_) => DepositQrScreen(amount: amount))); } else { showMsg(context, 'Withdrawal request bhej di (demo)'); } },
        style: ElevatedButton.styleFrom(backgroundColor: deposit ? gold : purple, foregroundColor: deposit ? Colors.black : Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        child: Text(deposit ? 'Deposit Now  ₹$amount →' : 'Request Withdrawal →', style: const TextStyle(fontWeight: FontWeight.w900)))),
      const SizedBox(height: 12),
      const Text('Payment ke baad balance admin approve karne par add hoga.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
    ])));
  }
}

class DepositQrScreen extends StatelessWidget {
  final int amount;
  const DepositQrScreen({super.key, required this.amount});
  @override Widget build(BuildContext context) {
    return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Deposit - Scan Karo')),
      body: _bg(ListView(padding: const EdgeInsets.all(16), children: [
        Text('₹$amount Deposit', textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: gold)),
        const SizedBox(height: 8),
        const Text('Kisi bhi UPI app se ye scanner scan karke payment karo', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 18),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/images/deposit_qr.png', width: double.infinity, fit: BoxFit.contain, errorBuilder: (_,__,___) => Container(padding: const EdgeInsets.all(30), color: Colors.white, child: const Text('QR image nahi mili. deposit_qr.png repo me upload karo.', style: TextStyle(color: Colors.black))))),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)), child: const SelectableText('UPI ID: primesalim@fam', textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
        const SizedBox(height: 10),
        Text('Payment me amount ₹$amount hi daalna', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () async { await FeedbackService.tap(); if (context.mounted) showMsg(context, 'Request mil gayi. Payment check karke balance add kar diya jayega.'); }, style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: const Text('Payment Kar Diya', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)))),
      ])));
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override Widget build(BuildContext context) {
    final email = firebaseReady ? (FirebaseAuth.instance.currentUser?.email ?? 'FF_Gamer123') : 'FF_Gamer123';
    final menu = ['My Profile','My Matches','My Rewards','Invite Friends','Help & Support'];
    return _bg(SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)), IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())), icon: const Icon(Icons.settings_rounded))]),
      const Center(child: CircleAvatar(radius: 46, backgroundColor: purple, child: Text('🎮', style: TextStyle(fontSize: 42)))),
      Center(child: Text(email, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
      const Center(child: Text('ID: 4752345', style: TextStyle(color: Colors.white60))),
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [const Text('25\nTournaments', textAlign: TextAlign.center), const Text('12.5K\nPoints', textAlign: TextAlign.center), Text('₹$demoBalance\nBalance', textAlign: TextAlign.center)]),
      const SizedBox(height: 16),
      ...menu.map((m) => Card(color: panel, child: ListTile(title: Text(m), trailing: const Icon(Icons.chevron_right), onTap: () => showMsg(context, '$m jald aa raha hai')))),
    ])));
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

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'firebase_options.dart';

bool firebaseReady = false;
const youtubeLink = 'https://youtube.com/@primegamerzmax';
const instagramLink = 'https://www.instagram.com/ffempire.esports';
const telegramLink = 'https://t.me/prrimegamerzt';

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
const Color panel = Color(0x59240046);
const Color red = Color(0xFFFF3158);
const Color purple = Color(0xFF7B2FFF);
const Color gold = Color(0xFFFFC107);
const Color lilac = Color(0xFFD8B5FF);

class PrimeArenaApp extends StatelessWidget {
  const PrimeArenaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FF EMPIRE ESPORTS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.dark),
        useMaterial3: true,
        elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(elevation: 10, shadowColor: Colors.black54, side: const BorderSide(color: Colors.white, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)))),
        cardTheme: CardThemeData(color: panel, elevation: 8, shadowColor: Colors.black54, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: Colors.white, width: 1.2))),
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
                    child: Image.asset('assets/images/ff_empire_icon.png', fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 22),
                  const Text('FF EMPIRE ESPORTS', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: 2)),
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
        return 'Invalid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Wrong email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'network-request-failed':
        return 'Check your internet and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return 'Error: ${e.message ?? e.code}';
    }
  }
  return 'Something went wrong. Please try again.';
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
      showMsg(context, 'Firebase is not set up. Check google-services.json.');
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
      showMsg(context, 'Enter both email and password.');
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
      showMsg(context, 'Enter your email above first.');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) showMsg(context, 'Password reset link sent to your email.');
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
                  child: Image.asset('assets/images/ff_empire_icon.png', fit: BoxFit.cover),
                ),
                const SizedBox(height: 16),
                const Text('FF EMPIRE ESPORTS', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2)),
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
                    const Text("New here? ", style: TextStyle(color: Colors.white60)),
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
      showMsg(context, 'Firebase is not set up. Check google-services.json.');
      return;
    }
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      showMsg(context, 'Enter both email and password.');
      return;
    }
    if (password.length < 6) {
      showMsg(context, 'Password must be at least 6 characters.');
      return;
    }
    if (password != _confirm.text) {
      showMsg(context, 'Passwords do not match.');
      return;
    }
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
      if (mounted) { Navigator.of(context).popUntil((r) => r.isFirst); Navigator.push(context, MaterialPageRoute(builder: (_) => const ChristmasScreen())); }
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

Widget _homeBg(Widget child) => _bg(child, 'assets/images/home_bg.jpg');
Widget _walletBg(Widget child) => _bg(child, 'assets/images/wallet_bg.jpg');
Widget _bg(Widget child, [String img = 'assets/images/settings_bg.jpg']) => Stack(children: [Positioned.fill(child: Image.asset(img, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: bg))), Positioned.fill(child: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withOpacity(.35), Colors.black.withOpacity(.65)])))), child]);

class _HomeTab extends StatelessWidget {
  final void Function(int) go; const _HomeTab({required this.go});
  @override Widget build(BuildContext context) {
    return _bg(SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('👑 FF EMPIRE ESPORTS', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: gold)),
        Row(children: [
          TapScale(child: IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())), icon: const Icon(Icons.notifications_rounded, color: gold))),
          GestureDetector(onTap: () => go(3), child: Chip(backgroundColor: panel, label: const BalanceText(prefix: '🪙 ₹'))),
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())), icon: const Icon(Icons.settings_rounded)),
        ]),
      ]),
      const SizedBox(height: 8),
      const SupportBanner(),
      const SizedBox(height: 20),
      const Text('Tournaments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      const MatchesList(),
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
      ['CS CUSTOMS','Clash Squad - 1v1 / 2v2 / 3v3 / 4v4','assets/images/cs_customs.png'],
      ['LONE WOLF CUSTOMS','1v1 / 2v2 - Iron Cage Duels','assets/images/lone_wolf.jpg'],
      ['BR CUSTOMS','Battle Royale - Squad / Solo','assets/images/br_customs.png'],
    ];
    return _bg(SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Tournaments', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      ...modes.map((m) => GestureDetector(
        onTap: () async { await FeedbackService.tap(); if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => ModeMatchesScreen(mode: m[0], image: m[2]))); },
        child: Container(margin: const EdgeInsets.only(top: 16), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: purple.withOpacity(.65))), clipBehavior: Clip.antiAlias,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ModeImage(path: m[2], height: 165), Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m[0], style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)), Text(m[1], style: const TextStyle(color: Colors.white60))]))])),
        )),
    ])));
  }
}

class ModeMatchesScreen extends StatelessWidget {
  final String mode; final String image;
  const ModeMatchesScreen({super.key, required this.mode, required this.image});
  @override Widget build(BuildContext context) {
    return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: Text(mode)),
      body: _bg(ListView(padding: const EdgeInsets.all(16), children: [
        ClipRRect(borderRadius: BorderRadius.circular(22), child: ModeImage(path: image, height: 180)),
        const SizedBox(height: 8),
        MatchesList(mode: mode),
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
        const Text('• Solo Mode\n• Map: Bermuda\n• No Emulators\n• No Hacks / Team-up\n• Room ID will be shared 10 minutes before the match'),
        const SizedBox(height: 24),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () async { await FeedbackService.tap(); if (context.mounted) showMsg(context, '✅ Joined! Room ID will be shared at match time'); }, style: ElevatedButton.styleFrom(backgroundColor: purple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: const Text('Join Match', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)))),
      ])));
  }
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});
  @override Widget build(BuildContext context) {
    final rows = <List<String>>[['ProPlayerFF','125,000'],['GamingKing','98,500'],['FreeFirePro','87,250'],['IT_Rahul','76,900'],['LegendGamer','72,410'],['DarkKing','68,800']];
    Widget glass(Widget child) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(colors: [Colors.white.withOpacity(.22), Colors.white.withOpacity(.06)]), border: Border.all(color: Colors.white.withOpacity(.45)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.35), blurRadius: 14, offset: const Offset(0, 6))]),
      child: child);
    return Stack(children: [
      Positioned.fill(child: Image.asset('assets/images/leaderboard_bg.jpg', fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: bg))),
      Positioned.fill(child: Container(color: Colors.black.withOpacity(.45))),
      SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Leaderboard', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black, blurRadius: 10)])),
        const SizedBox(height: 18),
        glass(const Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [Text('🥈\nGamingKing\n98,500', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)), Text('👑\nProPlayerFF\n125,000', textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: gold)), Text('🥉\nFreeFirePro\n87,250', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))])),
        const SizedBox(height: 6),
        ...List.generate(rows.length, (i) => glass(Row(children: [
          CircleAvatar(backgroundColor: i == 0 ? gold : purple, child: Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.w900, color: i == 0 ? Colors.black : Colors.white))),
          const SizedBox(width: 14),
          Expanded(child: Text(rows[i][0], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
          Text(rows[i][1], style: const TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.w900)),
        ]))),
      ])),
    ]);
  }
}

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override State<WalletScreen> createState() => _WalletScreenState();
}
class _WalletScreenState extends State<WalletScreen> {
  int amount = 250; bool deposit = true; String method = 'UPI'; final upiCtrl = TextEditingController();
  @override void dispose() { upiCtrl.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final methods = ['UPI','Paytm','Google Pay','PhonePe'];
    return _bg(SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const BonusBanner(),
      Text(deposit ? 'Deposit' : 'Withdrawal', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF5A00C8), Color(0xFF2A005E)]), border: Border.all(color: gold.withOpacity(.6))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(deposit ? 'Your Balance' : 'Available Balance'), const BalanceText(prefix: '₹', size: 30)]), const Text('🪙', style: TextStyle(fontSize: 42))])),
      const SizedBox(height: 14),
      Row(children: [Expanded(child: ElevatedButton(onPressed: () => setState(() => deposit = true), style: ElevatedButton.styleFrom(backgroundColor: deposit ? purple : panel, foregroundColor: Colors.white), child: const Text('Deposit'))), const SizedBox(width: 10), Expanded(child: ElevatedButton(onPressed: () => setState(() => deposit = false), style: ElevatedButton.styleFrom(backgroundColor: !deposit ? purple : panel, foregroundColor: Colors.white), child: const Text('Withdrawal')))]),
      const SizedBox(height: 16),
      Wrap(spacing: 10, children: [20,50,100,250,500,1000].map((a) => ChoiceChip(label: Text('₹$a'), selected: amount == a, selectedColor: gold, onSelected: (_) => setState(() => amount = a))).toList()),
      if (!deposit) ...[
        const SizedBox(height: 14),
        TextField(controller: upiCtrl, decoration: InputDecoration(hintText: 'Your UPI ID, e.g. name@paytm', filled: true, fillColor: panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
        const SizedBox(height: 8),
        const Text('Minimum withdrawal ₹50. The amount will be deducted from your balance and sent to your UPI by admin.', style: TextStyle(color: Colors.white60, fontSize: 12)),
      ],
      const SizedBox(height: 16),
      if (deposit) ...[
      const Text('Select Payment Method', style: TextStyle(fontWeight: FontWeight.w900)),
      ...methods.map((m) => Card(color: panel, child: ListTile(leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(m == 'Paytm' ? 'assets/images/paytm.png' : (m == 'Google Pay' ? 'assets/images/gpay.png' : (m == 'PhonePe' ? 'assets/images/phonepe.png' : 'assets/images/upi.png')), width: 44, height: 44, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.payment_rounded, color: gold))), title: Text(m), subtitle: const Text('Instant Deposit'), trailing: const Icon(Icons.chevron_right), onTap: () async { await FeedbackService.tap(); if (context.mounted) await openUpiApp(context, m, amount); }))),
      ],
      const SizedBox(height: 18),
      SizedBox(width: double.infinity, child: ElevatedButton(
        onPressed: () async { await FeedbackService.tap(); if (!context.mounted) return; if (deposit) { Navigator.push(context, MaterialPageRoute(builder: (_) => DepositQrScreen(amount: amount))); } else { final msg = await requestWithdrawal(amount, 'UPI', upiCtrl.text.trim()); if (context.mounted) showMsg(context, msg); } },
        style: ElevatedButton.styleFrom(backgroundColor: deposit ? gold : purple, foregroundColor: deposit ? Colors.black : Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        child: Text(deposit ? 'Deposit Now  ₹$amount →' : 'Request Withdrawal  ₹$amount →', style: const TextStyle(fontWeight: FontWeight.w900)))),
      const SizedBox(height: 12),
      const Text('Balance will be added after admin approves your payment.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
    ])));
  }
}

class DepositQrScreen extends StatefulWidget {
  final int amount;
  const DepositQrScreen({super.key, required this.amount});
  @override State<DepositQrScreen> createState() => _DepositQrScreenState();
}
class _DepositQrScreenState extends State<DepositQrScreen> {
  String? proof;
  int get amount => widget.amount;
  @override Widget build(BuildContext context) {
    return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Deposit - Scan to Pay')),
      body: _bg(ListView(padding: const EdgeInsets.all(16), children: [
        Text('₹$amount Deposit', textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: gold)),
        const SizedBox(height: 8),
        const Text('Scan this QR code with any UPI app to pay', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 18),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/images/deposit_qr.png', width: double.infinity, fit: BoxFit.contain, errorBuilder: (_,__,___) => Container(padding: const EdgeInsets.all(30), color: Colors.white, child: const Text('QR image not found. Upload deposit_qr.png to the repo.', style: TextStyle(color: Colors.black))))),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)), child: const SelectableText('UPI ID: 9816932897@mbk', textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
        const SizedBox(height: 10),
        Text('Enter exactly ₹$amount in the payment', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 20),
        GestureDetector(onTap: () async { final img = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 600, imageQuality: 28); if (img != null) { final bytes = await img.readAsBytes(); setState(() => proof = base64Encode(bytes)); } },
          child: Container(padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12), decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: const LinearGradient(colors: [Color(0xFFFFB347), Color(0xFFFF6A00), Color(0xFFB33C00)]), border: Border.all(color: Colors.white70), boxShadow: const [BoxShadow(color: Color(0x99FF6A00), blurRadius: 18)]),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.upload_rounded, color: Colors.white), const SizedBox(width: 8), Flexible(child: Text(proof == null ? 'Upload Payment Screenshot Here For Proof' : 'Screenshot Selected ✓ Tap to Change', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white)))]))),
        if (proof != null) Padding(padding: const EdgeInsets.only(top: 12), child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.memory(base64Decode(proof!), height: 180, fit: BoxFit.contain))),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () async { await FeedbackService.tap(); if (proof == null) { if (context.mounted) showMsg(context, 'Please upload your payment screenshot first'); return; } try { await saveDepositRequest(amount, proof); if (context.mounted) { showMsg(context, 'Request sent to admin. Balance will be added after verification.'); Navigator.pop(context); } } catch (e) { if (context.mounted) showMsg(context, 'Request failed: $e'); } }, style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: const Text('I Have Paid', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)))),
      ])));
  }
}


class TapScale extends StatefulWidget { final Widget child; const TapScale({super.key, required this.child}); @override State<TapScale> createState() => _TapScaleState(); }
class _TapScaleState extends State<TapScale> { double scale = 1; @override Widget build(BuildContext context) => Listener(onPointerDown: (_) => setState(() => scale = 0.95), onPointerUp: (_) => setState(() => scale = 1), onPointerCancel: (_) => setState(() => scale = 1), child: AnimatedScale(scale: scale, duration: const Duration(milliseconds: 120), curve: Curves.easeOut, child: widget.child)); }
class BonusBanner extends StatelessWidget { const BonusBanner({super.key}); @override Widget build(BuildContext context) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(stream: db.collection('config').doc('bonus').snapshots(), builder: (context, snap) { final d = snap.data?.data() ?? {}; final on = (d['depositAmount'] as num?)?.toInt() ?? 0; final get = (d['bonusAmount'] as num?)?.toInt() ?? 0; if (on <= 0 || get <= 0) return const SizedBox.shrink(); return Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0x66FFD700), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white, width: 1.5)), child: Text('🎁 BONUS OFFER\nDeposit ₹$on and get ₹$get BONUS free!', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, height: 1.4))); }); }
class NotificationsScreen extends StatelessWidget { const NotificationsScreen({super.key}); @override Widget build(BuildContext context) {
  final uid = myUid;
  return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Notifications')),
  body: _bg(ListView(padding: const EdgeInsets.all(16), children: [
    const BonusBanner(),
    Card(color: panel, child: const ListTile(leading: Icon(Icons.campaign_rounded, color: gold), title: Text('Important Information', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('Enter your exact game name while joining. Room ID and Password will appear here and in My Matches before match time. No hacking, no teaming.'))),
    const SizedBox(height: 14),
    const Text('Your Room ID / Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: gold)),
    const SizedBox(height: 10),
    if (uid == null) const Text('Login first', style: TextStyle(color: Colors.white60)) else
    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: db.collection('users').doc(uid).collection('myMatches').snapshots(), builder: (context, snap) {
      final docs = snap.data?.docs ?? [];
      if (docs.isEmpty) return const Text('No joined matches yet. Join a match, Room ID will show here.', style: TextStyle(color: Colors.white60));
      return Column(children: docs.map((d) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(stream: db.collection('matches').doc(d.id).snapshots(), builder: (context, ms) {
        final m = ms.data?.data() ?? {};
        final rid = (m['roomId'] ?? '').toString(); final rpass = (m['roomPass'] ?? '').toString();
        return Card(color: panel, child: ListTile(leading: const Icon(Icons.meeting_room_rounded, color: gold), title: Text('${m['title'] ?? d.data()['title'] ?? 'Match'}', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(rid.isEmpty ? 'Room ID will appear here before the match' : 'Room ID: $rid\nPassword: $rpass')));
      })).toList());
    }),
  ])));
} }
class ChristmasScreen extends StatefulWidget { const ChristmasScreen({super.key}); @override State<ChristmasScreen> createState() => _ChristmasScreenState(); }
class _ChristmasScreenState extends State<ChristmasScreen> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  @override void dispose() { c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: const Color(0xFF0B2E1F), body: Stack(children: [
    Center(child: AnimatedBuilder(animation: c, builder: (_, __) => Transform.scale(scale: 1 + c.value * 0.08, child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('🎄', style: TextStyle(fontSize: 110)),
      const Text('MERRY', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 4)),
      const Text('CHRISTMAS', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: gold, letterSpacing: 4)),
      const SizedBox(height: 12), const Text('❄️  🎅  ⭐  🎁  ❄️', style: TextStyle(fontSize: 30)), const SizedBox(height: 16),
      const Padding(padding: EdgeInsets.symmetric(horizontal: 30), child: Text('Welcome to FF EMPIRE ESPORTS!\nPlay daily matches and win prizes.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5))),
    ])))),
    Positioned(top: 50, right: 18, child: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: Colors.white, size: 34))),
    Positioned(left: 24, right: 24, bottom: 40, child: TapScale(child: ElevatedButton(onPressed: () => Navigator.pop(context), style: ElevatedButton.styleFrom(backgroundColor: const Color(0x66FFD700), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 18), side: const BorderSide(color: Colors.white, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))), child: const Text('CLOSE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18))))),
  ]));
}
class RedeemCodeScreen extends StatefulWidget { const RedeemCodeScreen({super.key}); @override State<RedeemCodeScreen> createState() => _RedeemCodeScreenState(); }
class _RedeemCodeScreenState extends State<RedeemCodeScreen> {
  final codeCtrl = TextEditingController(); bool busy = false;
  Future<void> redeem() async {
    final code = codeCtrl.text.trim().toUpperCase(); final uid = myUid;
    if (code.isEmpty || uid == null) { showMsg(context, 'Enter your code'); return; }
    setState(() => busy = true);
    try {
      final ref = db.collection('redeemCodes').doc(code);
      final amt = await db.runTransaction<int>((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) throw 'Invalid code';
        final m = snap.data() ?? {};
        if (m['used'] == true) throw 'Code already used';
        final a = (m['amount'] as num?)?.toInt() ?? 0;
        tx.update(ref, {'used': true, 'usedBy': uid, 'usedAt': FieldValue.serverTimestamp()});
        tx.set(db.collection('users').doc(uid), {'email': myEmail, 'balance': FieldValue.increment(a)}, SetOptions(merge: true));
        return a;
      });
      codeCtrl.clear();
      if (mounted) showMsg(context, '₹$amt added to your balance');
    } catch (e) { if (mounted) showMsg(context, '$e'); }
    if (mounted) setState(() => busy = false);
  }
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Redeem Your Code')),
    body: _bg(Padding(padding: const EdgeInsets.all(18), child: Column(children: [
      const SizedBox(height: 30), const Icon(Icons.card_giftcard_rounded, size: 80, color: gold), const SizedBox(height: 20),
      TextField(controller: codeCtrl, textCapitalization: TextCapitalization.characters, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 6), decoration: InputDecoration(hintText: 'ENTER CODE', filled: true, fillColor: const Color(0x40FFFFFF), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: const BorderSide(color: Colors.white, width: 1.5)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: const BorderSide(color: gold, width: 2)))),
      const SizedBox(height: 18),
      TapScale(child: SizedBox(width: double.infinity, child: ElevatedButton(onPressed: busy ? null : redeem, style: ElevatedButton.styleFrom(backgroundColor: const Color(0x66FFD700), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 18), side: const BorderSide(color: Colors.white, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))), child: Text(busy ? 'Checking...' : 'REDEEM', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18))))),
    ]))));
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
      const ProfileStats(),
      const SizedBox(height: 16),
      ...menu.map((m) => Card(color: panel, child: ListTile(title: Text(m), trailing: const Icon(Icons.chevron_right), onTap: () { if (m == 'Invite Friends') { Share.share('FF EMPIRE ESPORTS is a Free Fire tournament app where you can play daily CS, BR and Lone Wolf matches, win real prizes, deposit easily with UPI, withdraw winnings to your UPI, get Room ID and password inside the app, and enjoy fair matches with strict rules. Download now: https://resplendent-naiad-a3f21b.netlify.app/'); } else if (m == 'My Matches') { Navigator.push(context, MaterialPageRoute(builder: (_) => const MyMatchesScreen())); } else if (m == 'Help & Support') { showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: panel, title: const Text('Contact Support'), content: const SelectableText('primearenasupport@gmail.com'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))])); } else { showMsg(context, '$m is coming soon'); } }))),
      const AdminPanelTile(),
      Card(color: panel, child: ListTile(leading: const Icon(Icons.receipt_long_rounded, color: gold), title: const Text('My Orders', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('Wallet reload status'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyOrdersScreen())))),
          Card(color: panel, child: ListTile(leading: const Icon(Icons.payments_rounded, color: gold), title: const Text('My Withdrawals', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('Withdrawal status'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyWithdrawalsScreen())))),
      Card(color: panel, child: ListTile(leading: const Icon(Icons.emoji_events_rounded, color: gold), title: const Text('My Tournaments', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('Room ID and password'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyMatchesScreen())))),
      TapScale(child: Card(color: panel, child: ListTile(leading: const Icon(Icons.card_giftcard_rounded, color: gold), title: const Text('Redeem Your Code', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('Enter code and get balance'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RedeemCodeScreen()))))),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.emoji_events_rounded, size: 58, color: red),
              SizedBox(height: 14),
              Text('FF EMPIRE ESPORTS', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              SizedBox(height: 24),
              Text('Developer', style: TextStyle(color: Colors.white54)),
              SizedBox(height: 4),
              Text('henrycom', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              GestureDetector(onTap: () => launchUrl(Uri.parse('https://www.instagram.com/yoharryco'), mode: LaunchMode.externalApplication), child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/images/insta.png', width: 46, height: 46, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.camera_alt_rounded, size: 42, color: Color(0xFFE1306C))))),
              SizedBox(height: 18),
              Text('Owner', style: TextStyle(color: Colors.white54)),
              SizedBox(height: 4),
              Text('FF EMPIRE ESPORTS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              GestureDetector(onTap: () => launchUrl(Uri.parse(instagramLink), mode: LaunchMode.externalApplication), child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/images/insta.png', width: 46, height: 46, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.camera_alt_rounded, size: 42, color: Color(0xFFE1306C))))),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== Real data: Firestore (matches, balance, deposits, admin) =====
FirebaseFirestore get db => FirebaseFirestore.instance;
String? get myUid => firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;
String get myEmail => firebaseReady ? (FirebaseAuth.instance.currentUser?.email ?? '') : '';

class BalanceText extends StatelessWidget {
  final String prefix; final String suffix; final double size;
  const BalanceText({super.key, this.prefix = '', this.suffix = '', this.size = 14});
  @override Widget build(BuildContext context) {
    final uid = myUid;
    if (uid == null) return Text('${prefix}0$suffix', style: TextStyle(fontSize: size, fontWeight: FontWeight.w900), textAlign: TextAlign.center);
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: db.collection('users').doc(uid).snapshots(),
      builder: (context, snap) {
        final bal = (snap.data?.data()?['balance'] as num?)?.toInt() ?? 0;
        return Text('$prefix$bal$suffix', style: TextStyle(fontSize: size, fontWeight: FontWeight.w900), textAlign: TextAlign.center);
      });
  }
}

Future<void> saveDepositRequest(int amount, [String? proof]) async {
  final uid = myUid; if (uid == null) return;
  await db.collection('deposits').add({'uid': uid, 'email': myEmail, 'amount': amount, 'status': 'pending', 'proofImage': proof ?? '', 'createdAt': FieldValue.serverTimestamp()});
}

Future<String> joinRealMatch(String matchId, Map<String, dynamic> m, String gameName, int slot) async {
  final uid = myUid; if (uid == null) return 'Please login first';
  final fee = (m['entryFee'] as num?)?.toInt() ?? 0;
  final userRef = db.collection('users').doc(uid);
  final myRef = userRef.collection('myMatches').doc(matchId);
  try {
    await db.runTransaction((tx) async {
      final mySnap = await tx.get(myRef);
      final partRef = db.collection('matches').doc(matchId).collection('participants').doc(uid);
      final partSnap = await tx.get(partRef);
      if (mySnap.exists) {
        tx.set(partRef, {'email': myEmail, 'gameName': gameName, 'slot': slot}, SetOptions(merge: true));
        tx.set(myRef, {'gameName': gameName, 'slot': slot}, SetOptions(merge: true));
        return;
      }
      final matchRef = db.collection('matches').doc(matchId);
      final matchSnap = await tx.get(matchRef);
      final totalSlots = (matchSnap.data()?['slots'] as num?)?.toInt() ?? 50;
      final joined = (matchSnap.data()?['joinedCount'] as num?)?.toInt() ?? 0;
      if (joined >= totalSlots) throw 'All slots are full';
      final userSnap = await tx.get(userRef);
      final bal = (userSnap.data()?['balance'] as num?)?.toInt() ?? 0;
      if (bal < fee) throw 'Insufficient balance. Please deposit first';
      tx.set(userRef, {'email': myEmail, 'balance': bal - fee}, SetOptions(merge: true));
      tx.set(myRef, {'matchId': matchId, 'title': m['title'] ?? '', 'mode': m['mode'] ?? '', 'prize': m['prize'] ?? 0, 'entryFee': fee, 'status': m['status'] ?? 'upcoming', 'roomId': m['roomId'] ?? '', 'roomPass': m['roomPass'] ?? '', 'gameName': gameName, 'slot': slot, 'joinedAt': FieldValue.serverTimestamp()});
      tx.set(partRef, {'email': myEmail, 'joinedAt': FieldValue.serverTimestamp()});
    });
    return 'Joined! See this match in Profile > My Matches';
  } catch (e) { return e.toString(); }
}


Future<void> askGameNameAndJoin(BuildContext context, String matchId, Map<String, dynamic> m) async {
  Navigator.push(context, MaterialPageRoute(builder: (_) => RulesScreen(matchId: matchId, m: m)));
}

class MatchesList extends StatelessWidget {
  final String? mode;
  const MatchesList({super.key, this.mode});
  @override Widget build(BuildContext context) {
    if (!firebaseReady) return const Padding(padding: EdgeInsets.all(20), child: Text('Firebase is not set up'));
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collection('matches').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: gold)));
        final docs = (snap.data?.docs ?? []).where((d) => mode == null || d.data()['mode'] == mode).toList();
        if (docs.isEmpty) return Container(margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: purple.withOpacity(.6))), child: Column(children: [Icon(Icons.emoji_events_rounded, size: 44, color: gold), SizedBox(height: 10), Text('No tournaments yet', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)), SizedBox(height: 6), Text('New tournaments will be added soon', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60))]));
        return Column(children: docs.map((d) {
          final m = d.data(); final live = m['status'] == 'live'; final totalSlots = (m['slots'] as num?)?.toInt() ?? 50; final joined = (m['joinedCount'] as num?)?.toInt() ?? 0; final left = totalSlots - joined > 0 ? totalSlots - joined : 0;
          return Card(color: panel, margin: const EdgeInsets.only(top: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: purple.withOpacity(.6))),
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: purple, child: Icon(Icons.emoji_events, color: gold)),
              title: Row(children: [Expanded(child: Text('${m['title'] ?? 'Match'}', style: const TextStyle(fontWeight: FontWeight.w900))), if (live) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)), child: const Text('LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)))]),
              subtitle: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: db.collection('matches').doc(d.id).collection('participants').snapshots(), builder: (context, ps) { final realJoined = ps.data?.docs.length ?? joined; final realLeft = totalSlots - realJoined > 0 ? totalSlots - realJoined : 0; return Text('${m['mode'] ?? ''}${(m['format'] ?? '').toString().isNotEmpty ? ' ${m['format']}' : ''} • Prize ₹${m['prize'] ?? 0} • Per Kill ₹${m['perKill'] ?? 0} • Entry ₹${m['entryFee'] ?? 0}\n${m['time'] ?? ''}\nSlots: $realJoined/$totalSlots joined • $realLeft left', style: TextStyle(color: realLeft == 0 ? Colors.red : Colors.white70)); }),
              trailing: ElevatedButton(onPressed: left == 0 ? null : () async { await FeedbackService.tap(); if (context.mounted) askGameNameAndJoin(context, d.id, m); }, style: ElevatedButton.styleFrom(backgroundColor: purple, foregroundColor: Colors.white), child: Text(left == 0 ? 'Full' : 'Join')),
            ));
        }).toList());
      });
  }
}

class MyMatchesScreen extends StatelessWidget {
  const MyMatchesScreen({super.key});
  @override Widget build(BuildContext context) {
    final uid = myUid;
    return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('My Matches')),
      body: _bg(uid == null ? const Center(child: Text('Please login first')) : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('users').doc(uid).collection('myMatches').orderBy('joinedAt', descending: true).snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: gold));
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('You have not played any match yet.\nMatches you join will appear here.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70))));
          return ListView(padding: const EdgeInsets.all(16), children: docs.map((d) {
            final m = d.data();
            return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: db.collection('matches').doc((m['matchId'] ?? d.id).toString()).snapshots(),
              builder: (context, ms) {
                final live = ms.data?.data() ?? m;
                final rid = (live['roomId'] ?? '').toString();
                final rpass = (live['roomPass'] ?? '').toString();
                return Card(color: panel, margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(leading: const CircleAvatar(backgroundColor: purple, child: Icon(Icons.sports_esports_rounded, color: gold)),
                    title: Text('${m['title'] ?? 'Match'}', style: const TextStyle(fontWeight: FontWeight.w900)),
                    subtitle: Text('${m['mode'] ?? ''}${(m['format'] ?? '').toString().isNotEmpty ? ' ${m['format']}' : ''} • Prize ₹${m['prize'] ?? 0} • Per Kill ₹${m['perKill'] ?? 0} • Entry ₹${m['entryFee'] ?? 0}\nStatus: ${live['status'] ?? m['status'] ?? ''}${rid.isNotEmpty ? '\nRoom ID: $rid  Pass: $rpass' : '\nRoom ID will appear here before the match'}')));
              });
          }).toList());
        })));
  }
}

class AdminPanelTile extends StatelessWidget {
  const AdminPanelTile({super.key});
  @override Widget build(BuildContext context) {
    final uid = myUid; if (uid == null) return const SizedBox.shrink();
    const adminEmails = ['adityakumarsahni0@gmail.com'];
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: db.collection('admins').doc(uid).snapshots(),
      builder: (context, snap) {
        final isAdmin = adminEmails.contains(myEmail.toLowerCase()) || (snap.data?.exists ?? false);
        if (!isAdmin) return const SizedBox.shrink();
        return Card(color: const Color(0xFF3D0099), child: ListTile(leading: const Icon(Icons.admin_panel_settings_rounded, color: gold), title: const Text('Admin Panel', style: TextStyle(fontWeight: FontWeight.w900)), subtitle: const Text('Create matches, approve deposits'), trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPanelScreen()))));
      });
  }
}

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});
  @override State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}
class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final title = TextEditingController(); final prize = TextEditingController(); final fee = TextEditingController();
  final perKillPrize = TextEditingController(); final matchDate = TextEditingController(); final codeAmount = TextEditingController(); final bonusOn = TextEditingController(); final bonusGet = TextEditingController(); String generatedCode = ''; String adminTab = 'create'; final time = TextEditingController(); final roomId = TextEditingController(); final roomPass = TextEditingController(); final slots = TextEditingController(text: '50');
  String mode = 'BR CUSTOMS'; String format = 'Solo'; String status = 'upcoming'; bool busy = false;
  List<String> get formats => mode.contains('CS') ? ['1v1','2v2','3v3','4v4'] : (mode.contains('LONE') ? ['Solo 1v1','Duo 2v2'] : ['Solo','Duo','Squad']);
  int get autoSlots => format == '1v1' || format == 'Solo 1v1' ? 2 : (format == '2v2' || format == 'Duo 2v2' ? 4 : (format == '3v3' ? 6 : (format == '4v4' ? 8 : (int.tryParse(slots.text.trim()) ?? 50))));
  @override void dispose() { for (final c in [title, prize, fee, perKillPrize, matchDate, codeAmount, bonusOn, bonusGet, time, roomId, roomPass, slots]) c.dispose(); super.dispose(); }
  InputDecoration dec(String h) => InputDecoration(hintText: h, hintStyle: const TextStyle(color: Colors.white70), filled: true, fillColor: const Color(0x40FFFFFF), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: const BorderSide(color: Colors.white, width: 1.2)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: const BorderSide(color: gold, width: 2)), border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: const BorderSide(color: Colors.white, width: 1.2)));
  Future<void> createMatch() async {
    if (title.text.trim().isEmpty) { showMsg(context, 'Enter the match name'); return; }
    setState(() => busy = true);
    try {
    await db.collection('matches').add({'title': title.text.trim(), 'mode': mode, 'format': format, 'prize': int.tryParse(prize.text.trim()) ?? 0, 'entryFee': int.tryParse(fee.text.trim()) ?? 0, 'perKill': int.tryParse(perKillPrize.text.trim()) ?? 0, 'date': matchDate.text.trim(), 'time': time.text.trim(), 'roomId': roomId.text.trim(), 'roomPass': roomPass.text.trim(), 'status': status, 'slots': autoSlots, 'joinedCount': 0, 'createdAt': FieldValue.serverTimestamp()});
    title.clear(); prize.clear(); fee.clear(); perKillPrize.clear(); matchDate.clear(); time.clear(); roomId.clear(); roomPass.clear();
    if (mounted) showMsg(context, 'Match created. It will appear on Home');
    } catch (e) {
      if (mounted) showMsg(context, 'Match create failed: $e');
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> generateCode() async {
    final amt = int.tryParse(codeAmount.text.trim()) ?? 0;
    if (amt <= 0) { showMsg(context, 'Enter code amount first'); return; }
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    String code;
    do { code = List.generate(5, (_) => chars[r.nextInt(chars.length)]).join(); }
    while ((await db.collection('redeemCodes').doc(code).get()).exists);
    await db.collection('redeemCodes').doc(code).set({'amount': amt, 'used': false, 'createdAt': FieldValue.serverTimestamp()});
    await Clipboard.setData(ClipboardData(text: code));
    setState(() => generatedCode = code);
    if (mounted) showMsg(context, 'Code $code for ₹$amt copied');
  }
  Future<void> approveDeposit(DocumentSnapshot<Map<String, dynamic>> d, bool ok) async {
    final m = d.data() ?? {}; final amount = (m['amount'] as num?)?.toInt() ?? 0; final uid = m['uid'] as String? ?? '';
    try {
      if (ok && uid.isNotEmpty) {
        var bonus = 0;
        final cfg = await db.collection('config').doc('bonus').get();
        final on = (cfg.data()?['depositAmount'] as num?)?.toInt() ?? 0;
        final get = (cfg.data()?['bonusAmount'] as num?)?.toInt() ?? 0;
        if (on > 0 && amount >= on) bonus = get;
        final batch = db.batch();
        batch.set(db.collection('users').doc(uid), {'email': m['email'] ?? '', 'balance': FieldValue.increment(amount + bonus)}, SetOptions(merge: true));
        batch.set(d.reference, {'status': 'approved', 'bonus': bonus}, SetOptions(merge: true));
        await batch.commit();
        if (mounted) showMsg(context, bonus > 0 ? '₹$amount + ₹$bonus bonus added' : '₹$amount added to balance');
      } else { await d.reference.set({'status': 'rejected'}, SetOptions(merge: true)); if (mounted) showMsg(context, 'Request rejected'); }
    } catch (e) { if (mounted) showMsg(context, 'Approve failed: $e'); }
  }
  @override Widget build(BuildContext context) {
    return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Admin Panel')),
      body: _bg(ListView(padding: const EdgeInsets.all(16), children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in [['create','Create Match'],['all','All Matches'],['requests','Requests'],['bonus','Bonus Deposit'],['code','Generate Code'],['users','User Analytics']])
            TapScale(child: ChoiceChip(label: Text(t[1], style: const TextStyle(fontWeight: FontWeight.w900)), selected: adminTab == t[0], selectedColor: gold, backgroundColor: const Color(0x40FFFFFF), side: const BorderSide(color: Colors.white, width: 1.2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)), onSelected: (_) => setState(() => adminTab = t[0]))),
        ]),
        const SizedBox(height: 20),
        if (adminTab == 'create') ...[
        const Text('Create New Match', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: gold)),
        const SizedBox(height: 12),
        TextField(controller: title, decoration: dec('Match name, e.g. Lone Wolf 1v1')),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: DropdownButtonFormField<String>(value: mode, dropdownColor: panel, decoration: dec('Mode'), items: ['BR CUSTOMS','CS CUSTOMS','LONE WOLF CUSTOMS'].map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setState(() { mode = v ?? mode; format = formats.first; }))),
          const SizedBox(width: 10),
          Expanded(child: DropdownButtonFormField<String>(value: status, dropdownColor: panel, decoration: dec('Status'), items: ['upcoming','live','finished'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => status = v ?? status)))]),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: format, dropdownColor: panel, decoration: dec('Match Type'), items: formats.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => format = v ?? format)),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: TextField(controller: prize, keyboardType: TextInputType.number, decoration: dec('Prize ₹'))), const SizedBox(width: 10), Expanded(child: TextField(controller: fee, keyboardType: TextInputType.number, decoration: dec('Entry Fee ₹')))]),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: TextField(controller: perKillPrize, keyboardType: TextInputType.number, decoration: dec('Per Kill ₹'))), const SizedBox(width: 10), Expanded(child: TextField(controller: matchDate, decoration: dec('Date, e.g. 25 Dec'))), const SizedBox(width: 10), Expanded(child: TextField(controller: time, decoration: dec('Time, e.g. Today 8:00 PM'))), const SizedBox(width: 10), SizedBox(width: 110, child: TextField(controller: slots, keyboardType: TextInputType.number, decoration: dec('Total Slots')))]),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: TextField(controller: roomId, decoration: dec('Room ID'))), const SizedBox(width: 10), Expanded(child: TextField(controller: roomPass, decoration: dec('Room Pass')))]),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: busy ? null : createMatch, style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: Text(busy ? 'Creating...' : 'Create Match', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)))),
        ],
        if (adminTab == 'requests') ...[
        const Text('Withdrawal Requests (Pending)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: gold)),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: db.collection('withdrawals').where('status', isEqualTo: 'pending').snapshots(),
          builder: (context, snap) {
            final docs = snap.data?.docs ?? [];
            if (docs.isEmpty) return const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('No pending withdrawals', style: TextStyle(color: Colors.white60)));
            return Column(children: docs.map((d) { final m = d.data();
              return Card(color: panel, child: ListTile(title: Text('₹${m['amount'] ?? 0} • ${m['email'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${m['method'] ?? 'UPI'}: ${m['upiId'] ?? ''}\nSend the money, then tap tick. On reject, balance will be refunded.'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: () async { await d.reference.update({'status': 'approved'}); if (context.mounted) showMsg(context, 'Withdrawal approved'); }),
                  IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: () async { final msg = await rejectWithdrawal(d); if (context.mounted) showMsg(context, msg); }),
                ])));
            }).toList());
          }),
        const SizedBox(height: 26),
        const Text('Deposit Requests (Pending)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: gold)),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: db.collection('deposits').where('status', isEqualTo: 'pending').snapshots(),
          builder: (context, snap) {
            final docs = snap.data?.docs ?? [];
            if (docs.isEmpty) return const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('No pending deposits', style: TextStyle(color: Colors.white60)));
            return Column(children: docs.map((d) { final m = d.data();
              return Card(color: panel, child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('₹${m['amount'] ?? 0} • ${m['email'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)), const Text('Verify payment, then approve', style: TextStyle(color: Colors.white60))])),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  ElevatedButton(onPressed: () { final p = (m['proofImage'] ?? '').toString(); showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: panel, title: const Text('Payment Proof'), content: p.isEmpty ? const Text('No screenshot uploaded') : Image.memory(base64Decode(p), fit: BoxFit.contain), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))])); }, style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black), child: const Text('Payment Proof', style: TextStyle(fontWeight: FontWeight.w900))),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: () => approveDeposit(d, true)),
                    IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: () => approveDeposit(d, false)),
                  ]),
                ]),
              ])));
            }).toList());
          }),
        ],
        if (adminTab == 'all') ...[
        const Text('All Matches', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: gold)),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: db.collection('matches').orderBy('createdAt', descending: true).snapshots(),
          builder: (context, snap) {
            final docs = snap.data?.docs ?? [];
            if (docs.isEmpty) return const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('No matches created yet', style: TextStyle(color: Colors.white60)));
            return Column(children: docs.map((d) { final m = d.data();
              return Card(color: panel, child: ListTile(title: Text('${m['title'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${m['mode'] ?? ''}${(m['format'] ?? '').toString().isNotEmpty ? ' ${m['format']}' : ''} • ${m['status'] ?? ''} • Prize ₹${m['prize'] ?? 0} • Per Kill ₹${m['perKill'] ?? 0} • Entry ₹${m['entryFee'] ?? 0}'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: Icon(m['status'] == 'live' ? Icons.stop_circle : Icons.play_circle, color: gold), tooltip: 'Live on/off', onPressed: () => d.reference.update({'status': m['status'] == 'live' ? 'upcoming' : 'live'})),
                  IconButton(icon: const Icon(Icons.meeting_room_rounded, color: gold), tooltip: 'Room ID / Pass', onPressed: () => editRoom(context, d)),
                  IconButton(icon: const Icon(Icons.emoji_events_rounded, color: gold), tooltip: 'Give Prize', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ParticipantsScreen(matchId: d.id, title: (m['title'] ?? 'Match').toString(), mode: '${m['mode'] ?? ''} ${m['format'] ?? ''}')))),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: panel, title: const Text('Delete this match?'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), TextButton(onPressed: () { d.reference.delete(); Navigator.pop(context); }, child: const Text('Delete', style: TextStyle(color: Colors.red)))]))),
                ])));
            }).toList());
          }),
        ],
        if (adminTab == 'bonus') ...[
          const Text('Bonus Deposit', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: gold)),
          const SizedBox(height: 8),
          const Text('Example: Deposit ₹20 par Bonus ₹5. Ye offer bande ko Wallet aur Notifications me dikhega. Approve karne par bonus apne aap jud jayega.', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(stream: db.collection('config').doc('bonus').snapshots(), builder: (context, snap) {
            final d = snap.data?.data() ?? {};
            return Text('Current: Deposit ₹${d['depositAmount'] ?? 0} par Bonus ₹${d['bonusAmount'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w900, color: gold));
          }),
          const SizedBox(height: 12),
          Row(children: [Expanded(child: TextField(controller: bonusOn, keyboardType: TextInputType.number, decoration: dec('Deposit Amount ₹'))), const SizedBox(width: 10), Expanded(child: TextField(controller: bonusGet, keyboardType: TextInputType.number, decoration: dec('Bonus Amount ₹')))]),
          const SizedBox(height: 14),
          TapScale(child: SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () async { await db.collection('config').doc('bonus').set({'depositAmount': int.tryParse(bonusOn.text.trim()) ?? 0, 'bonusAmount': int.tryParse(bonusGet.text.trim()) ?? 0}); if (mounted) showMsg(context, 'Bonus saved'); }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0x66FFD700), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), side: const BorderSide(color: Colors.white, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))), child: const Text('Save Bonus', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16))))),
        ],
        if (adminTab == 'code') ...[
          const Text('Generate Redeem Code', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: gold)),
          const SizedBox(height: 12),
          Row(children: [Expanded(child: TextField(controller: codeAmount, keyboardType: TextInputType.number, decoration: dec('Code Amount ₹'))), const SizedBox(width: 10),
            TapScale(child: ElevatedButton(onPressed: generateCode, style: ElevatedButton.styleFrom(backgroundColor: const Color(0x66FFD700), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18), side: const BorderSide(color: Colors.white, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))), child: const Text('Generate Code', style: TextStyle(fontWeight: FontWeight.w900))))]),
          if (generatedCode.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0x40FFFFFF), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white, width: 1.5)), child: Text('CODE: $generatedCode  (copied)', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: gold, letterSpacing: 3)))),
        ],
        if (adminTab == 'users') ...[
          const Text('User Analytics', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: gold)),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: db.collection('users').snapshots(), builder: (context, snap) {
            final docs = snap.data?.docs ?? [];
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0x40FFFFFF), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white, width: 1.5)), child: Text('Total Registered Users: ${docs.length}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: gold))),
              const SizedBox(height: 12),
              ...docs.map((d) => Card(color: panel, child: ListTile(leading: const Icon(Icons.person_rounded, color: gold), title: Text('${d.data()['email'] ?? ''}'), subtitle: Text('Balance ₹${d.data()['balance'] ?? 0}')))),
            ]);
          }),
        ],
      ])));
  }
}


Future<void> openUpiApp(BuildContext context, String method, int amount) async {
  final params = 'pa=9816932897@mbk&pn=FF%20EMPIRE%20ESPORTS&am=$amount&cu=INR&tn=FF%20EMPIRE%20Deposit';
  String url;
  if (method == 'Paytm') { url = 'paytmmp://cash_wallet?$params'; }
  else if (method == 'Google Pay') { url = 'tez://upi/pay?$params'; }
  else if (method == 'PhonePe') { url = 'phonepe://pay?$params'; }
  else { url = 'upi://pay?$params'; }
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    final ok2 = await launchUrl(Uri.parse('upi://pay?$params'), mode: LaunchMode.externalApplication);
    if (!ok2 && context.mounted) showMsg(context, 'UPI app did not open. Please scan the QR to pay.');
  }
  if ((ok) && context.mounted) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => DepositQrScreen(amount: amount)));
  }
}

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});
  @override Widget build(BuildContext context) {
    final uid = myUid;
    return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('My Orders')),
      body: _bg(uid == null ? const Center(child: Text('Please login first')) : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('deposits').where('uid', isEqualTo: uid).snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: gold));
          final docs = snap.data?.docs ?? [];
          return ListView(padding: const EdgeInsets.all(16), children: [WinningsList(uid: uid), if (docs.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No wallet reloads yet.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70))), ...docs.map((d) {
            final m = d.data(); final st = (m['status'] ?? 'pending').toString();
            final color = st == 'approved' ? Colors.green : (st == 'rejected' ? Colors.red : Colors.orange);
            return Card(color: panel, margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(leading: const CircleAvatar(backgroundColor: purple, child: Icon(Icons.account_balance_wallet_rounded, color: gold)),
                title: Text('Wallet Reload ₹${m['amount'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w900)),
                subtitle: Text('Status: ${st.toUpperCase()}', style: TextStyle(color: color, fontWeight: FontWeight.bold))));
          })]);
        })));
  }
}


Future<void> editRoom(BuildContext context, QueryDocumentSnapshot<Map<String, dynamic>> d) async {
  final m = d.data();
  final rid = TextEditingController(text: (m['roomId'] ?? '').toString());
  final rpass = TextEditingController(text: (m['roomPass'] ?? '').toString());
  await showDialog(context: context, builder: (_) => AlertDialog(
    backgroundColor: panel,
    title: const Text('Room ID and Password'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: rid, decoration: const InputDecoration(labelText: 'Room ID')),
      TextField(controller: rpass, decoration: const InputDecoration(labelText: 'Room Password')),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      ElevatedButton(onPressed: () async {
        await d.reference.update({'roomId': rid.text.trim(), 'roomPass': rpass.text.trim()});
        if (context.mounted) { Navigator.pop(context); showMsg(context, 'Room ID saved. Players can see it in My Tournaments'); }
      }, child: const Text('Save')),
    ]));
}


class ProfileStats extends StatelessWidget {
  const ProfileStats({super.key});
  @override Widget build(BuildContext context) {
    final uid = myUid;
    if (uid == null) return const Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [Text('0\nTournaments', textAlign: TextAlign.center), Text('0\nPoints', textAlign: TextAlign.center), Text('₹0\nBalance', textAlign: TextAlign.center)]);
    return Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('users').doc(uid).collection('myMatches').snapshots(),
        builder: (context, snap) => Text('${snap.data?.docs.length ?? 0}\nTournaments', textAlign: TextAlign.center)),
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: db.collection('users').doc(uid).snapshots(),
        builder: (context, snap) => Text('${snap.data?.data()?['points'] ?? 0}\nPoints', textAlign: TextAlign.center)),
      const BalanceText(prefix: '₹', suffix: '\nBalance'),
    ]);
  }
}


class SocialFloat extends StatelessWidget {
  final IconData icon; final Color color; final String label; final String link;
  const SocialFloat({super.key, required this.icon, required this.color, required this.label, required this.link});
  @override Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await FeedbackService.tap();
        final ok = await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
        if (!ok && context.mounted) showMsg(context, '$label did not open');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(color: Colors.black.withOpacity(.55), borderRadius: BorderRadius.circular(30), border: Border.all(color: color, width: 1.4), boxShadow: [BoxShadow(color: color.withOpacity(.55), blurRadius: 12)]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(radius: 13, backgroundColor: color, child: Icon(icon, size: 16, color: Colors.white)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
        ]),
      ),
    );
  }
}


class RotatingSocial extends StatefulWidget {
  const RotatingSocial({super.key});
  @override State<RotatingSocial> createState() => _RotatingSocialState();
}
class _RotatingSocialState extends State<RotatingSocial> {
  int i = 0; Timer? timer;
  final items = const [
    ['assets/images/yt.png', 'YouTube', youtubeLink, Color(0xFFFF0000)],
    ['assets/images/insta.png', 'Instagram', instagramLink, Color(0xFFE1306C)],
  ];
  @override void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 2), (_) { if (mounted) setState(() => i = (i + 1) % items.length); });
  }
  @override void dispose() { timer?.cancel(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final item = items[i];
    return GestureDetector(
      onTap: () async {
        await FeedbackService.tap();
        final ok = await launchUrl(Uri.parse(item[2] as String), mode: LaunchMode.externalApplication);
        if (!ok && context.mounted) showMsg(context, '${item[1]} did not open');
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: FadeTransition(opacity: anim, child: child)),
        child: Container(
          key: ValueKey(i),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(color: Colors.black.withOpacity(.55), borderRadius: BorderRadius.circular(30), border: Border.all(color: item[3] as Color, width: 1.4), boxShadow: [BoxShadow(color: (item[3] as Color).withOpacity(.55), blurRadius: 12)]),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset(item[0] as String, width: 28, height: 28, fit: BoxFit.cover, errorBuilder: (_, __, ___) => CircleAvatar(radius: 14, backgroundColor: item[3] as Color, child: const Icon(Icons.play_arrow_rounded, size: 16, color: Colors.white)))),
            const SizedBox(width: 6),
            Text(item[1] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
    );
  }
}

Future<String> requestWithdrawal(int amount, String method, String upiId) async {
  final uid = myUid; if (uid == null) return 'Please login first';
  if (amount < 50) return 'Minimum withdrawal is ₹50';
  if (!upiId.contains('@')) return 'Enter a valid UPI ID, e.g. name@paytm';
  final userRef = db.collection('users').doc(uid);
  try {
    await db.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      final bal = (snap.data()?['balance'] as num?)?.toInt() ?? 0;
      if (bal < amount) throw 'Balance kam hai';
      tx.set(userRef, {'email': myEmail, 'balance': bal - amount}, SetOptions(merge: true));
      tx.set(db.collection('withdrawals').doc(), {'uid': uid, 'email': myEmail, 'amount': amount, 'method': method, 'upiId': upiId, 'status': 'pending', 'createdAt': FieldValue.serverTimestamp()});
    });
    return 'Withdrawal request sent. Check status in Profile > My Withdrawals';
  } catch (e) { return e.toString(); }
}

Future<String> rejectWithdrawal(QueryDocumentSnapshot<Map<String, dynamic>> d) async {
  final m = d.data(); final amount = (m['amount'] as num?)?.toInt() ?? 0; final uid = m['uid'] as String? ?? '';
  try {
    await db.runTransaction((tx) async {
      if (uid.isNotEmpty) {
        final ref = db.collection('users').doc(uid);
        final snap = await tx.get(ref);
        final bal = (snap.data()?['balance'] as num?)?.toInt() ?? 0;
        tx.set(ref, {'balance': bal + amount}, SetOptions(merge: true));
      }
      tx.update(d.reference, {'status': 'rejected'});
    });
    return 'Rejected. ₹$amount refunded to balance';
  } catch (e) { return 'Failed: $e'; }
}


class WinningsList extends StatelessWidget {
  final String uid;
  const WinningsList({super.key, required this.uid});
  @override Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collection('winnings').where('uid', isEqualTo: uid).snapshots(),
      builder: (context, snap) {
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) return const SizedBox.shrink();
        return Column(children: docs.map((d) { final m = d.data();
          return Card(color: panel, margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(leading: const CircleAvatar(backgroundColor: gold, child: Icon(Icons.emoji_events_rounded, color: Colors.black)),
              title: Text('Prize Won ₹${m['amount'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w900, color: gold)),
              subtitle: Text('${m['matchTitle'] ?? ''}${(m['kills'] ?? 0) != 0 ? ' • ${m['kills']} kills' : ''}\nAdded to your wallet', style: const TextStyle(color: Colors.green))));
        }).toList());
      });
  }
}

class ParticipantsScreen extends StatelessWidget {
  final String matchId; final String title; final String mode;
  const ParticipantsScreen({super.key, required this.matchId, required this.title, this.mode = ''});
  @override Widget build(BuildContext context) {
    return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: Text('Prize: $title')),
      body: _bg(StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('matches').doc(matchId).collection('participants').snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: gold));
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('No player has joined yet', style: TextStyle(color: Colors.white70)));
          return ListView(padding: const EdgeInsets.all(16), children: [
            const Text('Tap the button next to a player to send money. You can give winner prize and per kill amount together.', style: TextStyle(color: Colors.white60)),
            const SizedBox(height: 12),
            ...docs.map((d) { final m = d.data(); final paid = (m['paidAmount'] as num?)?.toInt() ?? 0;
              return Card(color: panel, margin: const EdgeInsets.only(bottom: 12), child: ListTile(
                leading: const CircleAvatar(backgroundColor: purple, child: Icon(Icons.person_rounded, color: gold)),
                title: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(stream: db.collection('users').doc(d.id).collection('myMatches').doc(matchId).snapshots(), builder: (context, us) { final gn = (m['gameName'] ?? '').toString().isNotEmpty ? m['gameName'].toString() : (us.data?.data()?['gameName'] ?? '').toString(); return Text(gn.isNotEmpty ? gn : 'Game name not set', style: TextStyle(fontWeight: FontWeight.bold, color: gn.isNotEmpty ? Colors.white : Colors.orange)); }),
                subtitle: Text('${(mode.toUpperCase().contains('CS') || mode.toUpperCase().contains('LONE')) && m['slot'] != null ? ((m['slot'] as num) <= (mode.contains('1v1') ? 1 : (mode.contains('2v2') ? 2 : 4)) ? 'Team A • ' : 'Team B • ') : ''}Slot ${m['slot'] ?? '-'} • ${m['email'] ?? ''}\n${paid > 0 ? 'Paid: ₹$paid${(m['kills'] ?? 0) != 0 ? ' • ${m['kills']} kills' : ''}' : 'Prize not given yet'}', style: TextStyle(color: paid > 0 ? Colors.green : Colors.white60)),
                trailing: ElevatedButton(onPressed: () => givePrize(context, matchId, title, d), style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black), child: const Text('Give ₹', style: TextStyle(fontWeight: FontWeight.w900))),
              ));
            }),
          ]);
        })));
  }
}

Future<void> givePrize(BuildContext context, String matchId, String title, QueryDocumentSnapshot<Map<String, dynamic>> player) async {
  final kills = TextEditingController(text: '0');
  final perKill = TextEditingController(text: '0');
  final winner = TextEditingController(text: '0');
  await showDialog(context: context, builder: (_) => AlertDialog(
    backgroundColor: panel,
    title: Text('Give Prize: ${player.data()['email'] ?? ''}', style: const TextStyle(fontSize: 16)),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: kills, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Number of kills')),
      TextField(controller: perKill, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount per kill ₹')),
      TextField(controller: winner, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Winner prize ₹ (if won)')),
      const SizedBox(height: 8),
      const Text('Total = kills x per kill + winner prize', style: TextStyle(color: Colors.white60, fontSize: 12)),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      ElevatedButton(onPressed: () async {
        final k = int.tryParse(kills.text.trim()) ?? 0;
        final pk = int.tryParse(perKill.text.trim()) ?? 0;
        final w = int.tryParse(winner.text.trim()) ?? 0;
        final total = k * pk + w;
        if (total <= 0) { showMsg(context, 'Amount is 0. Please enter an amount'); return; }
        try {
          final userRef = db.collection('users').doc(player.id);
          await db.runTransaction((tx) async {
            final snap = await tx.get(userRef);
            final bal = (snap.data()?['balance'] as num?)?.toInt() ?? 0;
            final paid = (player.data()['paidAmount'] as num?)?.toInt() ?? 0;
            tx.set(userRef, {'balance': bal + total}, SetOptions(merge: true));
            tx.set(db.collection('winnings').doc(), {'uid': player.id, 'email': player.data()['email'] ?? '', 'matchId': matchId, 'matchTitle': title, 'kills': k, 'perKill': pk, 'winnerPrize': w, 'amount': total, 'createdAt': FieldValue.serverTimestamp()});
            tx.update(player.reference, {'paidAmount': paid + total, 'kills': k});
          });
          if (context.mounted) { Navigator.pop(context); showMsg(context, '₹$total sent to wallet'); }
        } catch (e) { if (context.mounted) showMsg(context, 'Failed: $e'); }
      }, child: const Text('Send')),
    ]));
}


class SupportBanner extends StatelessWidget {
  const SupportBanner({super.key});
  Widget pill(IconData icon, String text) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: const Color(0xFF0B3D91).withOpacity(.85), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF29B6F6))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        CircleAvatar(radius: 9, backgroundColor: const Color(0xFF29B6F6), child: Icon(icon, size: 11, color: Colors.white)),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
  @override Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await FeedbackService.tap();
        final ok = await launchUrl(Uri.parse(instagramLink), mode: LaunchMode.externalApplication);
        if (!ok && context.mounted) showMsg(context, 'Instagram did not open');
      },
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF29B6F6)), boxShadow: [BoxShadow(color: const Color(0xFF29B6F6).withOpacity(.45), blurRadius: 24)]),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          Image.asset('assets/images/support.png', height: 210, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(height: 210, color: const Color(0xFF0A1F44))),
          Positioned(right: 14, top: 16, width: 215, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('BEST CUSTOMER', style: TextStyle(fontSize: 21, height: 1, fontWeight: FontWeight.w900)),
            const Text('SUPPORT', style: TextStyle(fontSize: 34, height: 1, fontWeight: FontWeight.w900, color: Color(0xFF29B6F6))),
            pill(Icons.camera_alt_rounded, 'CONTACT US - @ffempire.esports'),
            pill(Icons.access_time_rounded, 'TIMING - 9 AM - 11 PM'),
          ])),
        ]),
      ),
    );
  }
}


class MyWithdrawalsScreen extends StatelessWidget {
  const MyWithdrawalsScreen({super.key});
  @override Widget build(BuildContext context) {
    final uid = myUid;
    return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('My Withdrawals')),
      body: _bg(uid == null ? const Center(child: Text('Please login first')) : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('withdrawals').where('uid', isEqualTo: uid).snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: gold));
          final docs = [...(snap.data?.docs ?? [])];
          docs.sort((a, b) {
            final ta = (a.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
            final tb = (b.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
            return tb.compareTo(ta);
          });
          if (docs.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('No withdrawals yet.\nYour withdrawal status will appear here.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70))));
          return ListView(padding: const EdgeInsets.all(16), children: docs.map((d) {
            final m = d.data(); final st = (m['status'] ?? 'pending').toString();
            final color = (st == 'approved' || st == 'paid' || st == 'completed') ? Colors.green : (st == 'rejected' ? Colors.red : Colors.orange);
            final label = st == 'pending' ? 'PENDING' : st.toUpperCase();
            return Card(color: panel, margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(leading: const CircleAvatar(backgroundColor: purple, child: Icon(Icons.payments_rounded, color: gold)),
                title: Text('Withdrawal ₹${m['amount'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w900)),
                subtitle: Text('${m['method'] ?? 'UPI'}: ${m['upiId'] ?? ''}\nStatus: $label', style: TextStyle(color: color, fontWeight: FontWeight.bold))));
          }).toList());
        })));
  }
}




class RulesScreen extends StatelessWidget {
  final String matchId; final Map<String, dynamic> m;
  const RulesScreen({super.key, required this.matchId, required this.m});
  @override Widget build(BuildContext context) {
    final mode = (m['mode'] ?? '').toString().toUpperCase();
    final img = (mode.contains('LONE') || mode.contains('CS')) ? 'assets/images/rules_lwcs.png' : 'assets/images/rules_br.png';
    return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Match Rules')),
      body: _bg(ListView(padding: const EdgeInsets.all(16), children: [
        ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(img, width: double.infinity, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Padding(padding: EdgeInsets.all(30), child: Text('No Vehicle, No RGL, No Team Up, No Hack', textAlign: TextAlign.center)))),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: () async { await FeedbackService.tap(); if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => SlotScreen(matchId: matchId, m: m))); },
          style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          child: const Text('I AGREE, CHOOSE SLOT', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)))),
      ])));
  }
}

class SlotScreen extends StatefulWidget {
  final String matchId; final Map<String, dynamic> m;
  const SlotScreen({super.key, required this.matchId, required this.m});
  @override State<SlotScreen> createState() => _SlotScreenState();
}
class _SlotScreenState extends State<SlotScreen> {
  int? selected; final name = TextEditingController(); bool busy = false;
  @override void dispose() { name.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final modeU = (widget.m['mode'] ?? '').toString().toUpperCase();
    final isCS = modeU.contains('CS') || modeU.contains('LONE');
    final total = (widget.m['slots'] as num?)?.toInt() ?? (isCS ? 8 : 50);
    return Scaffold(backgroundColor: bg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Choose Your Slot')),
      body: _bg(StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('matches').doc(widget.matchId).collection('participants').snapshots(),
        builder: (context, snap) {
          final docs = snap.data?.docs ?? [];
          final booked = <int>{};
          for (final d in docs) { final sl = (d.data()['slot'] as num?)?.toInt(); if (sl != null) booked.add(sl); }
          // purane players jina slot nahi liya, unko shuru wale slot booked mano
          var legacy = docs.where((d) => d.data()['slot'] == null).length;
          for (var i = 1; legacy > 0 && i <= total; i++) { if (!booked.contains(i)) { booked.add(i); legacy--; } }
          return ListView(padding: const EdgeInsets.all(16), children: [
            Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0x40FFFFFF), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white, width: 1.5)), child: Text('Prize ₹${widget.m['prize'] ?? 0}  •  Per Kill ₹${widget.m['perKill'] ?? 0}  •  Entry ₹${widget.m['entryFee'] ?? 0}\nDate: ${(widget.m['date'] ?? '').toString().isEmpty ? 'Today' : widget.m['date']}  •  Time: ${widget.m['time'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w900, color: gold, height: 1.5))),
            const SizedBox(height: 14),
            Text('Slots: ${booked.length}/$total booked • ${total - booked.length} left', style: const TextStyle(fontWeight: FontWeight.w900, color: gold)),
            const SizedBox(height: 6),
            const Text('Tick slot is booked. Choose your slot, tick will appear on it.', style: TextStyle(color: Colors.white60)),
            const SizedBox(height: 14),
            Builder(builder: (context) {
              Widget slotBox(int slot) {
                final isBooked = booked.contains(slot); final isMine = selected == slot;
                return GestureDetector(
                  onTap: isBooked ? null : () async { await FeedbackService.tap(); setState(() => selected = slot); },
                  child: Container(decoration: BoxDecoration(color: isMine ? const Color(0x99FFD700) : (isBooked ? Colors.red.withOpacity(.35) : const Color(0x40FFFFFF)), borderRadius: BorderRadius.circular(22), border: Border.all(color: isMine ? gold : Colors.white, width: 1.5)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('$slot', style: TextStyle(fontWeight: FontWeight.w900, color: isMine ? Colors.black : Colors.white)),
                      if (isBooked || isMine) Icon(Icons.check_circle_rounded, size: 18, color: isMine ? Colors.black : Colors.red),
                    ])));
              }
              Widget grid(List<int> slots, int cols) => GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: cols, childAspectRatio: 1.25, mainAxisSpacing: 10, crossAxisSpacing: 10, children: slots.map(slotBox).toList());
              if (!isCS) return grid(List.generate(total, (i) => i + 1), 5);
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('TEAM A', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: gold)),
                const SizedBox(height: 8),
                grid(List.generate(total ~/ 2, (i) => i + 1), 4),
                const SizedBox(height: 18),
                const Text('TEAM B', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: gold)),
                const SizedBox(height: 8),
                grid(List.generate(total ~/ 2, (i) => total ~/ 2 + i + 1), 4),
              ]);
            }),
            const SizedBox(height: 18),
            TextField(controller: name, decoration: InputDecoration(labelText: 'Game Name', hintText: 'e.g. PRIME GAMER', filled: true, fillColor: panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: busy ? null : () async {
                if (selected == null) { showMsg(context, 'Please choose your slot first'); return; }
                if (name.text.trim().isEmpty) { showMsg(context, 'Please enter your game name'); return; }
                setState(() => busy = true);
                final msg = await joinRealMatch(widget.matchId, widget.m, name.text.trim(), selected!);
                if (!context.mounted) return;
                showMsg(context, msg);
                if (msg.startsWith('Joined')) Navigator.popUntil(context, (r) => r.isFirst);
                setState(() => busy = false);
              },
              style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: Text(busy ? 'Please wait...' : 'OK, JOIN MATCH', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)))),
          ]);
        })));
  }
}

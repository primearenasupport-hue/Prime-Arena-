import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const PrimeArenaApp());

const Color bg = Color(0xFF080611);
const Color panel = Color(0xFF171126);
const Color red = Color(0xFFFF3158);
const Color purple = Color(0xFF9B4DFF);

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

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 850))..forward();
    if (AppPrefs.vibration) {
      HapticFeedback.mediumImpact();
    }
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    });
  }

  @override
  void dispose() {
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
            begin: Alignment.topLeft, end: Alignment.bottomRight,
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
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                border: Border.all(color: purple.withOpacity(.65)),
                boxShadow: [BoxShadow(color: purple.withOpacity(.18), blurRadius: 28, offset: const Offset(0, 10))],
              ),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('WELCOME TO', style: TextStyle(color: Colors.white70, letterSpacing: 3, fontSize: 11)),
                SizedBox(height: 5),
                Text('THE ARENA', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                SizedBox(height: 7),
                Text('Your battleground. Your moment.', style: TextStyle(color: Colors.white70)),
              ]),
            ),
            const SizedBox(height: 25),
            const Text('FEATURED GAME', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 2, color: Color(0xFFD8B5FF))),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () async {
                await FeedbackService.tap();
                if (context.mounted) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const TournamentScreen()));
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
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Image.asset('assets/images/free_fire_max.png', width: double.infinity, height: 220, fit: BoxFit.cover),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 15, 16, 17),
                    child: Row(children: [
                      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('FREE FIRE MAX', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                        SizedBox(height: 4),
                        Text('Tap to view tournaments', style: TextStyle(color: Colors.white60, fontSize: 12)),
                      ])),
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [red, purple]),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            const Center(child: Text('PLAY • COMPETE • CONQUER', style: TextStyle(color: Colors.white38, letterSpacing: 2, fontSize: 10))),
          ],
        ),
      ),
    );
  }
}

class TournamentScreen extends StatelessWidget {
  const TournamentScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('FREE FIRE MAX')),
    body: Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: const [
        Icon(Icons.emoji_events_outlined, size: 76, color: purple),
        SizedBox(height: 18),
        Text('NO TOURNAMENT YET', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1)),
        SizedBox(height: 8),
        Text('New tournaments will appear here.', style: TextStyle(color: Colors.white60)),
      ]),
    ),
  );
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('SETTINGS')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _settingTile(
          icon: AppPrefs.sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          title: 'Button Sound',
          subtitle: 'Play the supplied tap sound',
          value: AppPrefs.sound,
          onChanged: (v) async { await FeedbackService.tap(); setState(() => AppPrefs.sound = v); },
        ),
        const SizedBox(height: 12),
        _settingTile(
          icon: Icons.vibration_rounded,
          title: 'Haptic Feedback',
          subtitle: 'Vibrate on taps and actions',
          value: AppPrefs.vibration,
          onChanged: (v) { setState(() => AppPrefs.vibration = v); if (v) HapticFeedback.mediumImpact(); },
        ),
        const SizedBox(height: 20),
        Card(
          color: panel,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: purple.withOpacity(.45))),
          child: ListTile(
            leading: const Icon(Icons.info_outline_rounded, color: purple),
            title: const Text('About'),
            subtitle: const Text('App information and credits'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await FeedbackService.tap();
              if (context.mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
            },
          ),
        ),
      ],
    ),
  );

  Widget _settingTile({required IconData icon, required String title, required String subtitle, required bool value, required ValueChanged<bool> onChanged}) {
    return Container(
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: purple.withOpacity(.35))),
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

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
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
        child: const Column(mainAxisSize: MainAxisSize.min, children: [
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
        ]),
      ),
    ),
  );
}

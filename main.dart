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
    if (AppPrefs.sound) {
      AudioPlayer().play(AssetSource('audio/intro.mp3'));
    }
    if (AppPrefs.vibration) {
      HapticFeedback.lightImpact();
      Timer(const Duration(milliseconds: 850), () {
        if (mounted) HapticFeedback.selectionClick();
      });
      Timer(const Duration(milliseconds: 1750), () {
        if (mounted) HapticFeedback.selectionClick();
      });
      Timer(const Duration(milliseconds: 2650), () {
        if (mounted) HapticFeedback.lightImpact();
      });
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
            tooltip: 'Wallet options (demo)',
            onPressed: () async {
              await FeedbackService.tap();
              if (context.mounted) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen()));
              }
            },
            icon: const Icon(Icons.currency_rupee_rounded, color: Color(0xFFFFD36E)),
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
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 2, color: Color(0xFFD8B5FF)),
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

class CustomModesScreen extends StatelessWidget {
  const CustomModesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final modes = [
      {
        'title': 'CS CUSTOMS',
        'subtitle': 'Clash Squad • Tactical Round Battles',
        'badge': '4v4 / 2v2',
        'image': 'assets/images/free_fire_max.png',
        'accent': red,
      },
      {
        'title': 'LONE WOLF CUSTOMS',
        'subtitle': '1v1 / 2v2 • Iron Cage Duels',
        'badge': 'LONE WOLF',
        'image': 'assets/images/lone_wolf.jpg',
        'accent': const Color(0xFFFFD36E),
      },
      {
        'title': 'BR CUSTOMS',
        'subtitle': 'Battle Royale • Survival & Kills',
        'badge': 'SQUAD / SOLO',
        'image': 'assets/images/free_fire_max.png',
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
                    Image.asset(imagePath, width: double.infinity, height: 175, fit: BoxFit.cover),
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
    final sampleMatches = [
      {'name': '$modeTitle • Match #01', 'entry': '₹20', 'prize': '₹150', 'slots': '18/24'},
      {'name': '$modeTitle • Match #02', 'entry': '₹50', 'prize': '₹400', 'slots': '12/24'},
    ];

    return Scaffold(
      appBar: AppBar(title: Text(modeTitle)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(bannerImage, height: 165, width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 18),
          const Text(
            'UPCOMING CUSTOMS',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 2, color: Color(0xFFD8B5FF)),
          ),
          const SizedBox(height: 12),
          ...sampleMatches.map(
            (m) => Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: purple.withOpacity(.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m['name']!, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text('Entry: ${m['entry']}   •   Prize: ${m['prize']}   •   Slots: ${m['slots']}', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: red, foregroundColor: Colors.white),
                      onPressed: () async {
                        await FeedbackService.tap();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Joined ${m['name']} (demo preview)')),
                          );
                        }
                      },
                      child: const Text('JOIN CUSTOM', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
                border: Border.all(color: const Color(0xFFFFD36E).withOpacity(.6)),
                boxShadow: [BoxShadow(color: purple.withOpacity(.22), blurRadius: 24)],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CUSTOM ADD', style: TextStyle(color: Color(0xFFFFD36E), fontWeight: FontWeight.w900, letterSpacing: 2)),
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
                border: Border.all(color: const Color(0xFFFFD36E).withOpacity(.6)),
                boxShadow: [BoxShadow(color: purple.withOpacity(.22), blurRadius: 24)],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CUSTOM ADD', style: TextStyle(color: Color(0xFFFFD36E), fontWeight: FontWeight.w900, letterSpacing: 2)),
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
                prefixIcon: const Icon(Icons.currency_rupee_rounded, color: Color(0xFFFFD36E)),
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
            const Text('QUICK AMOUNTS', style: TextStyle(color: Color(0xFFD8B5FF), fontWeight: FontWeight.w800, letterSpacing: 2)),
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
                      border: Border.all(color: active ? const Color(0xFFFFD36E) : purple.withOpacity(.45)),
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
                  decoration: BoxDecoration(color: Colors.white.withOpacity(.06), borderRadius: BorderRadius.circular(14)),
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
              onChanged: (v) async {
                await FeedbackService.tap();
                setState(() => AppPrefs.sound = v);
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

      Widget _settingTile({
        required IconData icon,
        required String title,
        required String subtitle,
        required bool value,
        required ValueChanged<bool> onChanged,
      }) {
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
                

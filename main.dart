
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const PrimeArenaApp());

const Color bg = Color(0xFF080611);
const Color panel = Color(0xFF171126);
const Color red = Color(0xFFFF3158);
const Color purple = Color(0xFF9B4DFF);
const Color gold = Color(0xFFFFD36E);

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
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
      } catch (_) {}
    }
  }
}

// SPLASH SCREEN

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();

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
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );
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
            colors: [
              Color(0xFF48156A),
              Color(0xFF1B0D32),
              bg,
            ],
          ),
        ),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOut,
          ),
          child: ScaleTransition(
            scale: Tween<double>(begin: .82, end: 1).animate(
              CurvedAnimation(
                parent: _controller,
                curve: Curves.easeOutBack,
              ),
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
                      boxShadow: [
                        BoxShadow(
                          color: purple.withOpacity(.45),
                          blurRadius: 36,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      'assets/images/prime_arena_icon.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'PRIME ARENA',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'ENTER THE ARENA',
                    style: TextStyle(
                      color: Color(0xFFC58BFF),
                      letterSpacing: 4,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// HOME SCREEN

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        title: const Text(
          'PRIME ARENA',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Wallet',
            onPressed: () async {
              await FeedbackService.tap();
              if (context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WalletScreen(),
                  ),
                );
              }
            },
            icon: const Icon(
              Icons.currency_rupee_rounded,
              color: gold,
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () async {
              await FeedbackService.tap();
              if (context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SettingsScreen(),
                  ),
                );
              }
            },
            icon: const Icon(
              Icons.settings_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1D0D31),
              bg,
              Color(0xFF180A20),
            ],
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
                  colors: [
                    Color(0xFF55205E),
                    Color(0xFF251342),
                    Color(0xFF171020),
                  ],
                ),
                border: Border.all(
                  color: purple.withOpacity(.65),
                ),
                boxShadow: [
                  BoxShadow(
                    color: purple.withOpacity(.18),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WELCOME TO',
                    style: TextStyle(
                      color: Colors.white70,
                      letterSpacing: 3,
                      fontSize: 11,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'THE ARENA',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'Your battleground. Your moment.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'FEATURED GAME',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                color: Color(0xFFD8B5FF),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () async {
                await FeedbackService.tap();
                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TournamentScreen(),
                    ),
                  );
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: red.withOpacity(.65),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: red.withOpacity(.14),
                      blurRadius: 22,
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      'assets/images/free_fire_max.png',
                      width: double.infinity,
                      height: 220,
                      fit: BoxFit.cover,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16, 15, 16, 17,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'FREE FIRE MAX',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 18,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Tap to view tournaments',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [red, purple],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                            ),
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
              child: Text(
                'PLAY • COMPETE • CONQUER',
                style: TextStyle(
                  color: Colors.white38,
                  letterSpacing: 2,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// TOURNAMENT CATEGORIES

class TournamentScreen extends StatelessWidget {
  const TournamentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FREE FIRE MAX'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF211034), bg],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'CHOOSE YOUR BATTLE',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: gold,
              ),
            ),
            const SizedBox(height: 20),
            _category(
              context,
              'BR MAPS',
              'Survival • Headshot • Squad • Duo • Solo',
              Icons.public,
              [
                ['BR Survival Map', 'br_survival.jpg'],
                ['BR Headshot Map', 'br_headshot.jpg'],
                ['BR Squad Map', 'br_squad.jpg'],
                ['BR Duo Map', 'br_duo.jpg'],
                ['BR Solo Map', 'br_solo.jpg'],
              ],
            ),
            _category(
              context,
              'CS MAPS',
              '1v1 • 2v2 • 3v3 • 4v4',
              Icons.groups,
              [
                ['CS 1v1 Headshot', 'cs_1v1.jpg'],
                ['Custom 2v2 Headshot', 'cs_2v2.jpg'],
                ['CS 3v3 Headshot', 'cs_3v3.jpg'],
                ['CS 4v4 Headshot', 'cs_4v4.jpg'],
              ],
            ),
            _category(
              context,
              'LONE WOLF MATCHES',
              'Solo and Duo Headshot Battles',
              Icons.bolt,
              [
                ['Lone Wolf 1v1 Headshot', 'lone_1v1.jpg'],
                ['Lone Wolf 2v2 Headshot', 'lone_2v2.jpg'],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _category(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    List<List<String>> maps,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () async {
          await FeedbackService.tap();
          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MapListScreen(
                  title: title,
                  maps: maps,
                ),
              ),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF54206C),
                Color(0xFF211238),
                Color(0xFF100B1B),
              ],
            ),
            border: Border.all(color: purple, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: purple.withOpacity(.18),
                blurRadius: 18,
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, size: 45, color: gold),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: gold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MAP LIST SCREEN

class MapListScreen extends StatelessWidget {
  final String title;
  final List<List<String>> maps;

  const MapListScreen({
    super.key,
    required this.title,
    required this.maps,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: bg,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF211034), bg],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: maps.length,
          itemBuilder: (context, index) {
            final map = maps[index];

            return Container(
              margin: const EdgeInsets.only(bottom: 17),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: purple.withOpacity(.65),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/maps/${map[1]}',
                    width: double.infinity,
                    height: 165,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        height: 165,
                        width: double.infinity,
                        color: const Color(0xFF28163C),
                        child: const Center(
                          child: Icon(
                            Icons.image,
                            size: 55,
                            color: purple,
                          ),
                        ),
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          map[0],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'HEADSHOT ONLY',
                          style: TextStyle(
                            color: Color(0xFFFFD36E),
                               fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                '50 SLOTS LEFT',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Match joining is not connected yet.',
                                    ),
                                  ),
                                );
                              },
                              child: const Text(
                                'JOIN',
                                style: TextStyle(
                                  color: Color(0xFFFFD36E),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ================= WALLET SCREEN =================

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final TextEditingController customAmountController =
      TextEditingController();

  int? selectedAmount;

  final List<int> amounts = [20, 50, 60, 80, 100, 150];

  @override
  void dispose() {
    customAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: Colors.white,
        title: const Text('WALLET'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: gold),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DEMO BALANCE',
                    style: TextStyle(color: Colors.white70),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '₹0',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'CUSTOM ADD',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: customAmountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Enter demo amount',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixText: '₹ ',
                prefixStyle: const TextStyle(color: Colors.white),
                filled: true,
                fillColor: panel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'SELECT AMOUNT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: amounts.map((amount) {
                final isSelected = selectedAmount == amount;

                return ChoiceChip(
                  label: Text('₹$amount'),
                  selected: isSelected,
                  selectedColor: red,
                  backgroundColor: panel,
                  labelStyle: const TextStyle(color: Colors.white),
                  onSelected: (_) {
                    setState(() {
                      selectedAmount = amount;
                      customAmountController.clear();
                    });
                  },
                );
              }).toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Demo wallet only. No real payment is available.',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'CONTINUE',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= SETTINGS SCREEN =================

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool soundEnabled = true;
  bool vibrationEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: Colors.white,
        title: const Text('SETTINGS'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            value: soundEnabled,
            activeThumbColor: red,
            title: const Text(
              'Sound',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Enable or disable app sounds',
              style: TextStyle(color: Colors.white54),
            ),
            onChanged: (value) {
              setState(() {
                soundEnabled = value;
              });
            },
          ),
          const Divider(color: Colors.white24),
          SwitchListTile(
            value: vibrationEnabled,
            activeThumbColor: red,
            title: const Text(
              'Vibration',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Enable or disable vibration feedback',
              style: TextStyle(color: Colors.white54),
            ),
            onChanged: (value) {
              setState(() {
                vibrationEnabled = value;
              });
            },
          ),
          const Divider(color: Colors.white24),
          ListTile(
            leading: const Icon(
              Icons.info_outline,
              color: gold,
            ),
            title: const Text(
              'About Prime Arena',
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'PRIME ARENA',
                applicationVersion: '1.0.0',
                applicationLegalese: 'Gaming Tournament App',
              );
            },
          ),
        ],
      ),
    );
  }
}

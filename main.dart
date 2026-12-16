import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const PrimeArenaApp());

const red = Color(0xFFFF3158);
const purple = Color(0xFF9B4DFF);
const bg = Color(0xFF090711);

class PrimeArenaApp extends StatelessWidget {
  const PrimeArenaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PRIME ARENA',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const IntroScreen(),
    );
  }
}

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.1,
          colors: [Color(0xFF321044), bg],
        ),
      ),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: const [
          Icon(Icons.emoji_events_rounded, size: 76, color: red),
          SizedBox(height: 16),
          Text('PRIME ARENA', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 2)),
          SizedBox(height: 8),
          Text('ENTER THE ARENA', style: TextStyle(color: purple, letterSpacing: 4, fontSize: 11)),
        ]),
      ),
    ),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool soundOn = true;
  bool vibrationOn = true;

  void tap() {
    if (vibrationOn) HapticFeedback.selectionClick();
    // Sound playback will be connected in the next setup step.
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('PRIME ARENA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4)),
      actions: [
        IconButton(onPressed: () { tap(); setState(() => soundOn = !soundOn); },
          icon: Icon(soundOn ? Icons.volume_up : Icons.volume_off)),
        IconButton(onPressed: () { tap(); setState(() => vibrationOn = !vibrationOn); },
          icon: Icon(vibrationOn ? Icons.vibration : Icons.mobile_off)),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(colors: [Color(0xFF5A174F), Color(0xFF25134F), Color(0xFF171020)]),
            border: Border.all(color: purple.withOpacity(.6)),
            boxShadow: [BoxShadow(color: red.withOpacity(.14), blurRadius: 25)],
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('WELCOME TO', style: TextStyle(color: Colors.white70, letterSpacing: 2)),
            SizedBox(height: 8),
            Text('THE ARENA', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            SizedBox(height: 8),
            Text('Compete • Play • Climb the leaderboard', style: TextStyle(color: Colors.white70)),
          ]),
        ),
        const SizedBox(height: 22),
        const Text('TOURNAMENTS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        for (final mode in ['Solo', 'Duo', 'Squad'])
          Card(
            color: const Color(0xFF171321),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: purple.withOpacity(.35))),
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFF351B48), child: Icon(Icons.emoji_events, color: red)),
              title: Text('$mode Tournament', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Tournament details coming soon'),
              trailing: const Icon(Icons.chevron_right, color: purple),
              onTap: () { tap(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tournament registration will be enabled after Firebase setup.'))); },
            ),
          ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () { tap(); Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminInfoScreen())); },
          icon: const Icon(Icons.admin_panel_settings),
          label: const Text('ADMIN AREA'),
          style: OutlinedButton.styleFrom(foregroundColor: purple, side: const BorderSide(color: purple), padding: const EdgeInsets.all(16)),
        ),
        const SizedBox(height: 10),
        const Text('Starter preview: account login, live data and admin permissions are added after Firebase configuration.', style: TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    ),
  );
}

class AdminInfoScreen extends StatelessWidget {
  const AdminInfoScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ADMIN AREA')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Secure admin sign-in will be connected with Firebase. Admin access must be assigned by the app owner.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
      ),
    ),
  );
}

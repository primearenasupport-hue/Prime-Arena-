import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(const PrimeArenaApp());

const kBg = Color(0xFF12002B);
const kCard = Color(0xFF240046);
const kPurple = Color(0xFF7B2FFF);
const kGold = Color(0xFFFFC107);

class PrimeArenaApp extends StatelessWidget {
  const PrimeArenaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Prime Arena',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: kBg,
        colorScheme: const ColorScheme.dark(primary: kPurple, secondary: kGold),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;
  int balance = 250;
  void addMoney(int v) => setState(() => balance += v);
  bool joinMatch(int fee) {
    if (balance < fee) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Balance kam hai, pehle Deposit karo')));
      setState(() => tab = 3);
      return false;
    }
    setState(() => balance -= fee);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Joined! Room ID match time par milega')));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(balance: balance, onJoin: joinMatch, goWallet: () => setState(() => tab = 3)),
      TournamentsPage(onJoin: joinMatch),
      const LeaderboardPage(),
      WalletPage(balance: balance, onDeposit: addMoney),
      ProfilePage(balance: balance),
    ];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2A005E), kBg, Color(0xFF0A0018)])),
        child: SafeArea(child: pages[tab]),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab, onTap: (i) => setState(() => tab = i),
        backgroundColor: const Color(0xFF1A0033), selectedItemColor: kGold, unselectedItemColor: Colors.white60, type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: 'Tournaments'),
          BottomNavigationBarItem(icon: Icon(Icons.leaderboard), label: 'Leaderboard'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Wallet'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

Widget goldBtn(String t, VoidCallback f) => ElevatedButton(
  onPressed: f, style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12)),
  child: Text(t, style: const TextStyle(fontWeight: FontWeight.w900)));

Widget purpleBtn(String t, VoidCallback f) => SizedBox(width: double.infinity, child: ElevatedButton(
  onPressed: f, style: ElevatedButton.styleFrom(backgroundColor: kPurple, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), padding: const EdgeInsets.symmetric(vertical: 16)),
  child: Text(t, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))));

class Countdown extends StatefulWidget {
  final int seconds; const Countdown({super.key, this.seconds = 765});
  @override State<Countdown> createState() => _CountdownState();
}
class _CountdownState extends State<Countdown> {
  late int s; Timer? timer;
  @override void initState() { super.initState(); s = widget.seconds; timer = Timer.periodic(const Duration(seconds: 1), (_) { if (s > 0) setState(() => s--); }); }
  @override void dispose() { timer?.cancel(); super.dispose(); }
  @override Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    return Text('${two(s ~/ 3600)} : ${two((s % 3600) ~/ 60)} : ${two(s % 60)}', style: const TextStyle(color: kGold, fontSize: 34, fontWeight: FontWeight.w900));
  }
}

class Tournament {
  final String name, prize, mode, image; final int fee; final bool live;
  const Tournament(this.name, this.prize, this.fee, this.mode, this.image, {this.live = false});
}
const tournaments = [
  Tournament('Battle Royale Cup', '₹50,000', 49, 'Solo • Bermuda', 'free_fire_max.png', live: true),
  Tournament('Clash Squad Cup', '₹25,000', 30, '4v4 • CS Customs', 'cs_customs.png'),
  Tournament('BR Customs', '₹10,000', 20, 'Squad • Bermuda', 'br_customs.png'),
  Tournament('Lone Wolf 1v1', '₹5,000', 25, '1v1 • Lone Wolf', 'lone_wolf.jpg'),
];

class HomePage extends StatelessWidget {
  final int balance; final bool Function(int) onJoin; final VoidCallback goWallet;
  const HomePage({super.key, required this.balance, required this.onJoin, required this.goWallet});
  @override Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('👑 PRIME ARENA', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kGold)),
        Row(children: [
          GestureDetector(onTap: goWallet, child: Chip(backgroundColor: kCard, label: Text('🪙 ₹$balance', style: const TextStyle(fontWeight: FontWeight.bold)))),
          const SizedBox(width: 8), const Icon(Icons.notifications),
        ]),
      ]),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: const LinearGradient(colors: [Color(0xFF5A00C8), Color(0xFFB400FF)]), boxShadow: [BoxShadow(color: kPurple.withOpacity(.6), blurRadius: 24)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('FREE FIRE TOURNAMENT', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold)),
          const Text('GRAND\nTOURNAMENT', style: TextStyle(fontSize: 36, height: 1, fontWeight: FontWeight.w900)),
          const Text('WIN UPTO ₹1,00,000', style: TextStyle(color: kGold, fontSize: 22, fontWeight: FontWeight.w900)),
          const Text('PLAY • COMPETE • WIN'),
          const SizedBox(height: 14), goldBtn('JOIN NOW', () => onJoin(49)),
        ])),
      const SizedBox(height: 20),
      const Text('Live Tournaments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      ...tournaments.map((t) => TournamentCard(t: t, onJoin: onJoin)),
    ]);
  }
}

class TournamentCard extends StatelessWidget {
  final Tournament t; final bool Function(int) onJoin;
  const TournamentCard({super.key, required this.t, required this.onJoin});
  @override Widget build(BuildContext context) {
    return Card(color: kCard, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: kPurple.withOpacity(.5))), margin: const EdgeInsets.only(top: 12),
      child: ListTile(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsPage(t: t, onJoin: onJoin))),
        leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(t.image, width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 56, height: 56, color: kPurple, child: const Icon(Icons.emoji_events, color: kGold)))),
        title: Row(children: [Expanded(child: Text(t.name, style: const TextStyle(fontWeight: FontWeight.w900))), if (t.live) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)), child: const Text('LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)))]),
        subtitle: Text('${t.prize} Prize Pool\n${t.mode} • Entry ₹${t.fee}'),
        trailing: ElevatedButton(onPressed: () => onJoin(t.fee), style: ElevatedButton.styleFrom(backgroundColor: kPurple, foregroundColor: Colors.white), child: const Text('Join')),
      ));
  }
}

class TournamentsPage extends StatelessWidget {
  final bool Function(int) onJoin; const TournamentsPage({super.key, required this.onJoin});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Tournaments', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    ...tournaments.map((t) => TournamentCard(t: t, onJoin: onJoin)),
  ]);
}

class DetailsPage extends StatelessWidget {
  final Tournament t; final bool Function(int) onJoin;
  const DetailsPage({super.key, required this.t, required this.onJoin});
  @override Widget build(BuildContext context) {
    return Scaffold(backgroundColor: kBg, appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Live Tournament')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: const LinearGradient(colors: [Color(0xFF3D0099), Color(0xFF9000FF)])),
          child: Column(children: [const Text('🏆', style: TextStyle(fontSize: 54)), Text(t.name.toUpperCase(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)), Text('${t.prize} PRIZE POOL', style: const TextStyle(color: kGold, fontSize: 22, fontWeight: FontWeight.w900))])),
        const SizedBox(height: 18),
        const Center(child: Text('Tournament Ends In')), const Center(child: Countdown()),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [Text('Entry Fee\n₹${t.fee}', textAlign: TextAlign.center), const Text('Players\n10,000+', textAlign: TextAlign.center), const Text('Your Rank\n#125', textAlign: TextAlign.center), const Text('Your Score\n2450', textAlign: TextAlign.center)]),
        const SizedBox(height: 20),
        const Text('Tournament Rules', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const Text('• Solo Mode\n• Map: Bermuda\n• No Emulators\n• No Hacks / Team-up\n• Room ID match se 10 min pehle milega'),
        const SizedBox(height: 24),
        purpleBtn('Join Match  •  ₹${t.fee}', () { if (onJoin(t.fee)) Navigator.pop(context); }),
      ]));
  }
}

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});
  @override Widget build(BuildContext context) {
    final rows = [('ProPlayerFF','125,000'),('GamingKing','98,500'),('FreeFirePro','87,250'),('IT_Rahul','76,900'),('LegendGamer','72,410'),('DarkKing','68,800')];
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Leaderboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, crossAxisAlignment: CrossAxisAlignment.end, children: [
        _podium('🥈','GamingKing','98,500',90), _podium('👑','ProPlayerFF','125,000',130), _podium('🥉','FreeFirePro','87,250',75),
      ]),
      ...List.generate(rows.length, (i) => Card(color: kCard, child: ListTile(leading: CircleAvatar(backgroundColor: kPurple, child: Text('${i+1}')), title: Text(rows[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)), trailing: Text(rows[i].$2, style: const TextStyle(color: kGold, fontWeight: FontWeight.w900))))),
    ]);
  }
  Widget _podium(String e, String n, String s, double h) => Column(children: [Text(e, style: const TextStyle(fontSize: 34)), Text(n, style: const TextStyle(fontWeight: FontWeight.bold)), Text(s, style: const TextStyle(color: kGold)), Container(width: 86, height: h, margin: const EdgeInsets.only(top: 8), decoration: BoxDecoration(color: kCard, borderRadius: const BorderRadius.vertical(top: Radius.circular(16)), border: Border.all(color: kGold)))]);
}

class WalletPage extends StatefulWidget {
  final int balance; final void Function(int) onDeposit;
  const WalletPage({super.key, required this.balance, required this.onDeposit});
  @override State<WalletPage> createState() => _WalletPageState();
}
class _WalletPageState extends State<WalletPage> {
  int amount = 250; bool deposit = true;
  @override Widget build(BuildContext context) {
    final methods = deposit ? ['UPI','Paytm','Google Pay','PhonePe'] : ['UPI','Paytm','Bank Transfer'];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(deposit ? 'Deposit' : 'Withdrawal', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF5A00C8), Color(0xFF2A005E)])),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(deposit ? 'Your Balance' : 'Available Balance'), Text('₹${widget.balance}', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900))]), const Text('🪙', style: TextStyle(fontSize: 42))])),
      const SizedBox(height: 14),
      Row(children: [Expanded(child: ElevatedButton(onPressed: () => setState(() => deposit = true), style: ElevatedButton.styleFrom(backgroundColor: deposit ? kPurple : kCard, foregroundColor: Colors.white), child: const Text('Deposit'))), const SizedBox(width: 10), Expanded(child: ElevatedButton(onPressed: () => setState(() => deposit = false), style: ElevatedButton.styleFrom(backgroundColor: !deposit ? kPurple : kCard, foregroundColor: Colors.white), child: const Text('Withdrawal')))]),
      if (deposit) ...[
        const SizedBox(height: 16), const Text('Select Amount', style: TextStyle(fontWeight: FontWeight.w900)),
        Wrap(spacing: 10, children: [50,100,250,500,1000].map((a) => ChoiceChip(label: Text('₹$a'), selected: amount == a, selectedColor: kGold, onSelected: (_) => setState(() => amount = a))).toList()),
        Container(margin: const EdgeInsets.only(top: 14), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF3D0099), borderRadius: BorderRadius.circular(16)), child: const Text('🎁 Get 100% Bonus on your first deposit!')),
      ],
      const SizedBox(height: 16), Text(deposit ? 'Select Payment Method' : 'Select Withdrawal Method', style: const TextStyle(fontWeight: FontWeight.w900)),
      ...methods.map((m) => Card(color: kCard, child: ListTile(leading: const Icon(Icons.payment, color: kGold), title: Text(m), subtitle: Text(deposit ? 'Instant Deposit' : 'Instant Withdrawal'), trailing: const Icon(Icons.chevron_right)))),
      const SizedBox(height: 18),
      // TODO: Yahan apna purana UPI / Razorpay / payment code lagao
      deposit ? goldBtn('Deposit Now  ₹$amount →', () { widget.onDeposit(amount); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('₹$amount add ho gaya'))); })
              : purpleBtn('Request Withdrawal →', () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Withdrawal request bhej di gayi')))),
    ]);
  }
}

class ProfilePage extends StatelessWidget {
  final int balance; const ProfilePage({super.key, required this.balance});
  @override Widget build(BuildContext context) {
    final menu = ['My Profile','My Matches','My Rewards','Invite Friends','Help & Support'];
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      const Center(child: CircleAvatar(radius: 46, backgroundColor: kPurple, child: Text('🎮', style: TextStyle(fontSize: 42)))),
      const Center(child: Text('FF_Gamer123', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
      const Center(child: Text('ID: 4752345', style: TextStyle(color: Colors.white60))),
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [const Text('25\nTournaments', textAlign: TextAlign.center), const Text('12.5K\nPoints', textAlign: TextAlign.center), Text('₹$balance\nBalance', textAlign: TextAlign.center)]),
      const SizedBox(height: 16),
      ...menu.map((m) => Card(color: kCard, child: ListTile(title: Text(m), trailing: const Icon(Icons.chevron_right)))),
    ]);
  }
}
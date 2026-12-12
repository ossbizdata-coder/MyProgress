import 'package:flutter/material.dart';

void main() => runApp(const MyProgressApp());

class MyProgressApp extends StatelessWidget {
  const MyProgressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyProgress',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6658D3)),
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
      ),
      home: const MyProgressHome(),
    );
  }
}

class MyProgressHome extends StatefulWidget {
  const MyProgressHome({super.key});

  @override
  State<MyProgressHome> createState() => _MyProgressHomeState();
}

class _MyProgressHomeState extends State<MyProgressHome> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) => setState(() => selectedTab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Progress'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Subjects'),
          NavigationDestination(icon: Icon(Icons.add), label: 'Exams'),
        ],
      ),
      body: SafeArea(
        child: selectedTab == 0
            ? const ProgressDashboard()
            : EmptySection(selectedTab: selectedTab),
      ),
    );
  }
}

class ProgressDashboard extends StatelessWidget {
  const ProgressDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MyProgress', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF252438))),
                SizedBox(height: 4),
                Text("Welcome! Let's celebrate your learning.", style: TextStyle(color: Color(0xFF77758A))),
              ],
            ),
            CircleAvatar(radius: 24, backgroundColor: Color(0xFFFFD166), child: Text('⭐', style: TextStyle(fontSize: 23))),
          ],
        ),
        const SizedBox(height: 18),
        const Row(
          children: [
            Expanded(child: SummaryCard(title: 'Subjects', value: '0', caption: 'Ready to add', color: Color(0xFF6658D3))),
            SizedBox(width: 12),
            Expanded(child: SummaryCard(title: 'Average', value: '—', caption: 'No results yet', color: Color(0xFF26A69A))),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          shape: RoundedBorder(),
          child: const Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Latest results', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 18),
                Icon(Icons.auto_awesome, color: Color(0xFFFFB84D), size: 42),
                SizedBox(height: 8),
                Text('Your first achievement is waiting', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('Add subjects and examinations to begin your progress journey.', style: TextStyle(color: Color(0xFF77758A))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          color: const Color(0xFFFFF4DB),
          shape: RoundedBorder(),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Text('🌱', style: TextStyle(fontSize: 30)),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('A bright start', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Every little improvement matters.', style: TextStyle(color: Color(0xFF80692F))),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class RoundedBorder extends RoundedRectangleBorder {
  const RoundedBorder() : super(borderRadius: const BorderRadius.all(Radius.circular(18)));
}

class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String caption;
  final Color color;

  const SummaryCard({super.key, required this.title, required this.value, required this.caption, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedBorder(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Color(0xFF77758A), fontSize: 13)),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(color: color, fontSize: 32, fontWeight: FontWeight.bold)),
            Text(caption, style: const TextStyle(color: Color(0xFF77758A), fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class EmptySection extends StatelessWidget {
  final int selectedTab;
  const EmptySection({super.key, required this.selectedTab});

  @override
  Widget build(BuildContext context) {
    final label = selectedTab == 1 ? 'Subjects' : 'Examinations';
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, color: Color(0xFFFFB84D), size: 48),
          const SizedBox(height: 12),
          Text('$label setup', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Text('Coming in the next milestone', style: TextStyle(color: Color(0xFF77758A))),
        ],
      ),
    );
  }
}

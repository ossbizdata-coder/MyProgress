import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  int _selectedTab = 0;
  List<String> _subjects = [];
  List<Map<String, dynamic>> _exams = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final preferences = await SharedPreferences.getInstance();
    final examJson = preferences.getStringList('exams') ?? [];
    setState(() {
      _subjects = preferences.getStringList('subjects') ?? [];
      _exams = examJson.map((item) => jsonDecode(item) as Map<String, dynamic>).toList();
    });
  }

  Future<void> _saveData() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList('subjects', _subjects);
    await preferences.setStringList(
      'exams',
      _exams.map((exam) => jsonEncode(exam)).toList(),
    );
  }

  Future<void> _addSubject() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add subject'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'For example: Mathematics'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Add')),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    final trimmed = name.trim();
    if (_subjects.any((subject) => subject.toLowerCase() == trimmed.toLowerCase())) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('That subject already exists')));
      }
      return;
    }
    setState(() => _subjects.add(trimmed));
    await _saveData();
  }

  Future<void> _deleteSubject(String name) async {
    setState(() {
      _subjects.remove(name);
      _exams.removeWhere((exam) => exam['subject'] == name);
    });
    await _saveData();
  }

  Future<void> _addExam() async {
    if (_subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a subject first')),
      );
      setState(() => _selectedTab = 1);
      return;
    }

    String subject = _subjects.first;
    final titleController = TextEditingController();
    final markController = TextEditingController();
    final maxController = TextEditingController(text: '100');

    final exam = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add examination'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: subject,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  items: _subjects.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => subject = value);
                  },
                ),
                TextField(
                  controller: titleController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Exam name'),
                ),
                TextField(
                  controller: markController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Marks obtained'),
                ),
                TextField(
                  controller: maxController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Maximum marks'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                final mark = double.tryParse(markController.text.trim());
                final max = double.tryParse(maxController.text.trim());
                if (title.isEmpty || mark == null || max == null || max <= 0 || mark < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a name and valid marks')),
                  );
                  return;
                }
                Navigator.pop(context, {
                  'id': DateTime.now().millisecondsSinceEpoch.toString(),
                  'subject': subject,
                  'title': title,
                  'mark': mark,
                  'max': max,
                });
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (exam == null) return;
    setState(() => _exams.insert(0, exam));
    await _saveData();
  }

  Future<void> _deleteExam(Map<String, dynamic> exam) async {
    setState(() => _exams.removeWhere((item) => item['id'] == exam['id']));
    await _saveData();
  }

  double get _average {
    if (_exams.isEmpty) return 0;
    final percentages = _exams.map((exam) => (exam['mark'] as num) / (exam['max'] as num) * 100);
    return percentages.reduce((a, b) => a + b) / percentages.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: _selectedTab == 1
          ? FloatingActionButton.extended(onPressed: _addSubject, icon: const Icon(Icons.add), label: const Text('Subject'))
          : _selectedTab == 2
              ? FloatingActionButton.extended(onPressed: _addExam, icon: const Icon(Icons.add), label: const Text('Exam'))
              : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Progress'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Subjects'),
          NavigationDestination(icon: Icon(Icons.assignment), label: 'Exams'),
        ],
      ),
      body: SafeArea(
        child: _selectedTab == 0
            ? ProgressDashboard(subjectCount: _subjects.length, average: _average, exams: _exams)
            : _selectedTab == 1
                ? SubjectsPage(subjects: _subjects, exams: _exams, onDelete: _deleteSubject)
                : ExamsPage(exams: _exams, onDelete: _deleteExam),
      ),
    );
  }
}

class ProgressDashboard extends StatelessWidget {
  final int subjectCount;
  final double average;
  final List<Map<String, dynamic>> exams;

  const ProgressDashboard({super.key, required this.subjectCount, required this.average, required this.exams});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                "Welcome! Let's celebrate your learning.",
                style: TextStyle(fontSize: 16, color: Color(0xFF77758A)),
              ),
            ),
            CircleAvatar(
              radius: 24,
              backgroundColor: Color(0xFFFFD166),
              child: Text('⭐', style: TextStyle(fontSize: 23)),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: SummaryCard(title: 'Subjects', value: '$subjectCount', caption: subjectCount == 0 ? 'Ready to add' : 'Added', color: const Color(0xFF6658D3))),
          const SizedBox(width: 12),
          Expanded(child: SummaryCard(title: 'Average', value: exams.isEmpty ? '—' : '${average.toStringAsFixed(1)}%', caption: exams.isEmpty ? 'No results yet' : '${exams.length} result${exams.length == 1 ? '' : 's'}', color: const Color(0xFF26A69A))),
        ]),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Latest results', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 18),
              if (exams.isEmpty) ...[
                const Icon(Icons.auto_awesome, color: Color(0xFFFFB84D), size: 42),
                const SizedBox(height: 8),
                const Text('Your first achievement is waiting', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Add subjects and examinations to begin your progress journey.', style: TextStyle(color: Color(0xFF77758A))),
              ] else
                for (final exam in exams.take(5))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(exam['title'].toString()),
                    subtitle: Text(exam['subject'].toString()),
                    trailing: Text('${exam['mark']} / ${exam['max']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Card(color: const Color(0xFFFFF4DB), child: const Padding(padding: EdgeInsets.all(16), child: Row(children: [
          Text('🌱', style: TextStyle(fontSize: 30)),
          SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('A bright start', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Every little improvement matters.', style: TextStyle(color: Color(0xFF80692F))),
          ]),
        ]))),
      ],
    );
  }
}

class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String caption;
  final Color color;

  const SummaryCard({super.key, required this.title, required this.value, required this.caption, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: Color(0xFF77758A), fontSize: 13)),
      const SizedBox(height: 8),
      Text(value, style: TextStyle(color: color, fontSize: 32, fontWeight: FontWeight.bold)),
      Text(caption, style: const TextStyle(color: Color(0xFF77758A), fontSize: 12)),
    ])));
  }
}

class SubjectsPage extends StatelessWidget {
  final List<String> subjects;
  final List<Map<String, dynamic>> exams;
  final ValueChanged<String> onDelete;

  const SubjectsPage({super.key, required this.subjects, required this.exams, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    if (subjects.isEmpty) {
      return const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.menu_book, size: 48, color: Color(0xFFFFB84D)),
        SizedBox(height: 12),
        Text('No subjects yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text('Use the Subject button to add one.', style: TextStyle(color: Color(0xFF77758A))),
      ]));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 90),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        final count = exams.where((exam) => exam['subject'] == subject).length;
        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Text(subject.substring(0, 1).toUpperCase())),
            title: Text(subject),
            subtitle: Text('$count examination${count == 1 ? '' : 's'}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete subject',
              onPressed: () => onDelete(subject),
            ),
          ),
        );
      },
    );
  }
}

class ExamsPage extends StatelessWidget {
  final List<Map<String, dynamic>> exams;
  final ValueChanged<Map<String, dynamic>> onDelete;

  const ExamsPage({super.key, required this.exams, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    if (exams.isEmpty) {
      return const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.assignment, size: 48, color: Color(0xFFFFB84D)),
        SizedBox(height: 12),
        Text('No examinations yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text('Use the Exam button to add one.', style: TextStyle(color: Color(0xFF77758A))),
      ]));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 90),
      itemCount: exams.length,
      itemBuilder: (context, index) {
        final exam = exams[index];
        return Card(
          child: ListTile(
            title: Text(exam['title'].toString()),
            subtitle: Text(exam['subject'].toString()),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('${exam['mark']} / ${exam['max']}', style: const TextStyle(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete exam',
                onPressed: () => onDelete(exam),
              ),
            ]),
          ),
        );
      },
    );
  }
}

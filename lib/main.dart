import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MyProgressApp());

class MyProgressApp extends StatefulWidget {
  const MyProgressApp({super.key});

  @override
  State<MyProgressApp> createState() => _MyProgressAppState();
}

class _MyProgressAppState extends State<MyProgressApp> {
  String _studentName = '';
  String _studentGender = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _studentName = preferences.getString('student_name') ?? '';
      _studentGender = preferences.getString('student_gender') ?? '';
    });
  }

  void _handleProfileChanged(String name, String gender) {
    if (!mounted) return;
    setState(() {
      _studentName = name;
      _studentGender = gender;
    });
  }

  bool get _isFemaleTheme => _studentGender.toLowerCase() == 'female';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyProgress',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _isFemaleTheme ? const Color(0xFFD66CB0) : const Color(0xFF6658D3),
        ),
        scaffoldBackgroundColor: _isFemaleTheme ? const Color(0xFFFFF2FA) : const Color(0xFFFFFBF2),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shadowColor: _isFemaleTheme ? const Color(0x22D66CB0) : const Color(0x226658D3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
        textTheme: ThemeData.light().textTheme.apply(fontFamily: 'sans-serif'),
        navigationBarTheme: NavigationBarThemeData(
          height: 78,
          backgroundColor: Colors.white,
          indicatorColor: _isFemaleTheme ? const Color(0xFFFFD7EC) : const Color(0xFFFFE0A3),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return TextStyle(
              fontSize: 13,
              fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
              color: states.contains(WidgetState.selected)
                  ? (_isFemaleTheme ? const Color(0xFFB0468F) : const Color(0xFF5B43C8))
                  : const Color(0xFF77758A),
            );
          }),
        ),
      ),
      home: MyProgressHome(
        initialStudentName: _studentName,
        initialStudentGender: _studentGender,
        onProfileChanged: _handleProfileChanged,
      ),
    );
  }
}

class MyProgressHome extends StatefulWidget {
  final String initialStudentName;
  final String initialStudentGender;
  final void Function(String name, String gender) onProfileChanged;

  const MyProgressHome({
    super.key,
    required this.initialStudentName,
    required this.initialStudentGender,
    required this.onProfileChanged,
  });

  @override
  State<MyProgressHome> createState() => _MyProgressHomeState();
}

class _MyProgressHomeState extends State<MyProgressHome> {
  int _selectedTab = 0;
  String _studentName = '';
  String _studentGender = '';
  List<String> _subjects = [];
  List<Map<String, dynamic>> _examDefinitions = [];
  List<Map<String, dynamic>> _exams = [];
  String _selectedYear = '';
  String _selectedTerm = '';

  static const List<String> _terms = ['Term 1', 'Term 2', 'Term 3'];

  @override
  void initState() {
    super.initState();
    _studentName = widget.initialStudentName;
    _studentGender = widget.initialStudentGender;
    _loadData();
  }

  Future<void> _loadData() async {
    final preferences = await SharedPreferences.getInstance();
    final examJson = preferences.getStringList('exams') ?? [];
    final definitionJson = preferences.getStringList('exam_definitions') ?? [];
    setState(() {
      _studentName = preferences.getString('student_name') ?? _studentName;
      _studentGender = preferences.getString('student_gender') ?? _studentGender;
      _subjects = preferences.getStringList('subjects') ?? [];
      _examDefinitions = definitionJson.map((item) => jsonDecode(item) as Map<String, dynamic>).toList();
      _exams = examJson.map((item) {
        final exam = jsonDecode(item) as Map<String, dynamic>;
        exam['year'] ??= _currentYear;
        exam['year'] = exam['year'].toString().split('/').first;
        exam['term'] ??= 'Term 1';
        exam['max'] ??= 100;
        exam['title'] ??= exam['subject'] ?? 'Result';
        return exam;
      }).toList();
      for (final definition in _examDefinitions) {
        definition['year'] = definition['year'].toString().split('/').first;
      }
      if (_examDefinitions.isEmpty) {
        final seen = <String>{};
        for (final exam in _exams) {
          final key = '${exam['subject']}|${exam['year']}|${exam['term']}|${exam['title']}';
          if (seen.add(key)) {
            _examDefinitions.add({
              'id': 'migrated-$key',
              'subject': exam['subject'],
              'year': exam['year'],
              'term': exam['term'],
              'title': exam['title'],
            });
          }
        }
      }
      if (_exams.isNotEmpty) {
        _selectedYear = _exams.first['year'].toString();
        _selectedTerm = _exams.first['term'].toString();
      } else if (_examDefinitions.isNotEmpty) {
        _selectedYear = _examDefinitions.first['year'].toString();
        _selectedTerm = _examDefinitions.first['term'].toString();
      } else {
        _selectedYear = _currentYear;
        _selectedTerm = 'Term 1';
      }
    });
    await _ensureStudentProfile();
  }

  Future<void> _ensureStudentProfile() async {
    if (_studentName.trim().isNotEmpty &&
        (_studentGender == 'male' || _studentGender == 'female')) {
      return;
    }

    final controller = TextEditingController(text: _studentName);
    String selectedGender = _studentGender;

    final profile = await showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Welcome, little champion!'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Tell us about your child so we can personalize the app.',
                  style: TextStyle(color: Color(0xFF77758A)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Student name',
                    hintText: 'For example: Emma',
                  ),
                  onSubmitted: (_) {},
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Girl 🌸'),
                        selected: selectedGender == 'female',
                        onSelected: (_) => setDialogState(() => selectedGender = 'female'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Boy 🚀'),
                        selected: selectedGender == 'male',
                        onSelected: (_) => setDialogState(() => selectedGender = 'male'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty || (selectedGender != 'male' && selectedGender != 'female')) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter name and choose Girl or Boy')),
                  );
                  return;
                }
                Navigator.pop(context, {'name': name, 'gender': selectedGender});
              },
              child: const Text('Start'),
            ),
          ],
        ),
      ),
    );

    if (profile == null) return;
    final preferences = await SharedPreferences.getInstance();
    final name = profile['name']!;
    final gender = profile['gender']!;
    await preferences.setString('student_name', name);
    await preferences.setString('student_gender', gender);
    if (!mounted) return;
    setState(() {
      _studentName = name;
      _studentGender = gender;
    });
    widget.onProfileChanged(name, gender);
  }

  String get _currentYear => DateTime.now().year.toString();

  List<String> get _yearOptions {
    final firstYear = 2020;
    final lastYear = DateTime.now().year + 1;
    final years = <String>{};
    for (var year = lastYear; year >= firstYear; year--) {
      years.add(year.toString());
    }
    for (final exam in <Map<String, dynamic>>[..._exams, ..._examDefinitions]) {
      final year = exam['year'].toString().split('/').first;
      final value = int.tryParse(year);
      if (value != null && value >= firstYear) years.add(value.toString());
    }
    return years.toList()..sort((a, b) => b.compareTo(a));
  }

  List<String> get _termsForSelectedYear {
    final source = _examDefinitions.isNotEmpty ? _examDefinitions : _exams;
    final terms = source
        .where((exam) => exam['year'].toString() == _selectedYear)
        .map((exam) => exam['term'].toString())
        .toSet()
        .toList();
    terms.sort((a, b) {
      final aNumber = int.tryParse(a.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      final bNumber = int.tryParse(b.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      return bNumber.compareTo(aNumber);
    });
    if (terms.isEmpty) return _terms;
    return terms;
  }

  List<Map<String, dynamic>> get _filteredExams {
    return _exams.where((exam) {
      return exam['year'].toString() == _selectedYear && exam['term'].toString() == _selectedTerm;
    }).toList();
  }

  Future<void> _saveData() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList('subjects', _subjects);
    await preferences.setStringList(
      'exam_definitions',
      _examDefinitions.map((exam) => jsonEncode(exam)).toList(),
    );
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
      _examDefinitions.removeWhere((exam) => exam['subject'] == name);
    });
    await _saveData();
  }

  Future<void> _addExam() async {
    if (_subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a subject first')));
      setState(() => _selectedTab = 1);
      return;
    }

    String subject = _subjects.first;
    String year = _selectedYear.isNotEmpty ? _selectedYear : _currentYear;
    String term = _selectedTerm.isNotEmpty ? _selectedTerm : 'Term 1';
    final titleController = TextEditingController();

    final definition = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add exam'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: subject,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: _subjects.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: (value) { if (value != null) setDialogState(() => subject = value); },
            ),
            DropdownButtonFormField<String>(
              initialValue: year,
              decoration: const InputDecoration(labelText: 'Year'),
              items: _yearOptions.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: (value) { if (value != null) setDialogState(() => year = value); },
            ),
            DropdownButtonFormField<String>(
              initialValue: term,
              decoration: const InputDecoration(labelText: 'Term'),
              items: const ['Term 1', 'Term 2', 'Term 3'].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: (value) { if (value != null) setDialogState(() => term = value); },
            ),
            TextField(controller: titleController, autofocus: true, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Exam name', hintText: 'For example: Mid Term')),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () {
              final title = titleController.text.trim();
              if (title.isEmpty) return;
              Navigator.pop(context, {'id': DateTime.now().millisecondsSinceEpoch.toString(), 'subject': subject, 'year': year, 'term': term, 'title': title});
            }, child: const Text('Add exam')),
          ],
        ),
      ),
    );

    if (definition == null) return;
    setState(() {
      _examDefinitions.insert(0, definition);
      _selectedYear = definition['year'].toString();
      _selectedTerm = definition['term'].toString();
    });
    await _saveData();
  }

  Future<void> _addResult() async {
    if (_subjects.isEmpty) {
      final controller = TextEditingController();
      final subjectName = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Add your first subject'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Subject name', hintText: 'For example: Mathematics'),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Add subject')),
          ],
        ),
      );
      final trimmed = subjectName?.trim() ?? '';
      if (trimmed.isEmpty) return;
      if (_subjects.any((subject) => subject.toLowerCase() == trimmed.toLowerCase())) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('That subject already exists')));
        return;
      }
      setState(() => _subjects.add(trimmed));
      await _saveData();
    }

    String year = _selectedYear.isNotEmpty ? _selectedYear : _currentYear;
    String term = _selectedTerm.isNotEmpty ? _selectedTerm : 'Term 1';
    String subject = _subjects.first;
    final markController = TextEditingController();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Add result'),
            content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                initialValue: year,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Year'),
                items: _yearOptions.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                onChanged: (value) {
                  if (value != null) setDialogState(() => year = value);
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: term,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Term'),
                items: _terms.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                onChanged: (value) {
                  if (value != null) setDialogState(() => term = value);
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: subject,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Subject'),
                items: _subjects.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                onChanged: (value) {
                  if (value != null) setDialogState(() => subject = value);
                },
              ),
              TextField(
                controller: markController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Marks obtained (out of 100)'),
              ),
            ])),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              FilledButton(onPressed: () {
                final mark = double.tryParse(markController.text.trim());
                if (mark == null || mark < 0 || mark > 100) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter marks between 0 and 100')),
                  );
                  return;
                }

                Navigator.pop(context, {
                  'id': DateTime.now().millisecondsSinceEpoch.toString(),
                  'subject': subject,
                  'year': year,
                  'term': term,
                  'title': subject,
                  'mark': mark,
                  'max': 100,
                });
              }, child: const Text('Save result')),
            ],
          );
        },
      ),
    );

    if (result == null) return;
    setState(() {
      _exams.insert(0, result);
      _selectedYear = result['year'].toString();
      _selectedTerm = result['term'].toString();
    });
    await _saveData();
  }

  Future<void> _deleteExam(Map<String, dynamic> exam) async {
    setState(() => _exams.removeWhere((item) => item['id'] == exam['id']));
    await _saveData();
  }

  double get _average {
    final filtered = _filteredExams;
    if (filtered.isEmpty) return 0;
    final percentages = filtered.map((exam) => (exam['mark'] as num) / (exam['max'] as num) * 100);
    return percentages.reduce((a, b) => a + b) / percentages.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: _selectedTab == 1
          ? FloatingActionButton.extended(onPressed: _addSubject, heroTag: 'addSubject', icon: const Icon(Icons.add_rounded), label: const Text('Add subject'))
          : _selectedTab == 2
              ? FloatingActionButton.extended(onPressed: _addResult, heroTag: 'addResult', icon: const Icon(Icons.celebration_rounded), label: const Text('Add result'))
              : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.rocket_launch_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_rounded), label: 'Subjects'),
          NavigationDestination(icon: Icon(Icons.celebration_rounded), label: 'Results'),
        ],
      ),
      body: SafeArea(
        child: _selectedTab == 0
            ? ProgressDashboard(
                average: _average,
                exams: _filteredExams,
                studentName: _studentName,
                studentGender: _studentGender,
                selectedYear: _selectedYear,
                selectedTerm: _selectedTerm,
                yearOptions: _yearOptions,
                termOptions: _termsForSelectedYear,
                onYearChanged: (year) => setState(() {
                  _selectedYear = year;
                  final availableTerms = _termsForSelectedYear;
                  if (availableTerms.isNotEmpty) _selectedTerm = availableTerms.first;
                }),
                onTermChanged: (term) => setState(() => _selectedTerm = term),
                onAddSubject: _addSubject,
                onAddResult: _addResult,
              )
            : _selectedTab == 1
                ? SubjectsPage(subjects: _subjects, exams: _exams, onDelete: _deleteSubject)
                : ExamsPage(exams: _filteredExams, onDelete: _deleteExam),
      ),
    );
  }
}

class ProgressDashboard extends StatelessWidget {
  final double average;
  final List<Map<String, dynamic>> exams;
  final String studentName;
  final String studentGender;
  final String selectedYear;
  final String selectedTerm;
  final List<String> yearOptions;
  final List<String> termOptions;
  final ValueChanged<String> onYearChanged;
  final ValueChanged<String> onTermChanged;
  final VoidCallback onAddSubject;
  final VoidCallback onAddResult;

  const ProgressDashboard({
    super.key,
    required this.average,
    required this.exams,
    required this.studentName,
    required this.studentGender,
    required this.selectedYear,
    required this.selectedTerm,
    required this.yearOptions,
    required this.termOptions,
    required this.onYearChanged,
    required this.onTermChanged,
    required this.onAddSubject,
    required this.onAddResult,
  });

  @override
  Widget build(BuildContext context) {
    final isFemaleTheme = studentGender.toLowerCase() == 'female';
    final avatarAsset = isFemaleTheme ? 'assets/welcome-girl.svg' : 'assets/welcome-boy.svg';
    final bannerStart = isFemaleTheme ? const Color(0xFFD66CB0) : const Color(0xFF6658D3);
    final bannerEnd = isFemaleTheme ? const Color(0xFFE78AC8) : const Color(0xFF8A7BE8);
    final topBg = isFemaleTheme ? const Color(0xFFFFECF8) : const Color(0xFFEAF7FF);
    final bottomBg = isFemaleTheme ? const Color(0xFFFFF3FA) : const Color(0xFFFFF4C7);
    final displayName = studentName.trim().isEmpty ? 'Superstar' : studentName.trim();
    final message = average >= 80
        ? 'Wow! You are shining!'
        : 'You are growing every day!';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topBg, bottomBg],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [bannerStart, bannerEnd]),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: isFemaleTheme ? const Color(0x22D66CB0) : const Color(0x286658D3),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Hi, $displayName! 👋', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1)),
                    const SizedBox(height: 8),
                    Text(
                      isFemaleTheme ? 'Let’s shine, learn and bloom!' : 'Let’s learn, play and grow!',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFF2EEFF)),
                    ),
                  ]),
                ),
                Container(
                  width: 86,
                  height: 86,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  padding: const EdgeInsets.all(4),
                  child: SvgPicture.asset(avatarAsset),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE8E3F5)),
            ),
            child: Row(children: [
              Expanded(child: DropdownButtonFormField<String>(
                initialValue: selectedYear.isNotEmpty
                    ? selectedYear
                    : (yearOptions.isNotEmpty ? yearOptions.first : null),
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Year', prefixIcon: Icon(Icons.calendar_month_rounded), border: InputBorder.none),
                items: yearOptions.map((year) => DropdownMenuItem(value: year, child: Text(year))).toList(),
                onChanged: (year) {
                  if (year != null) onYearChanged(year);
                },
              )),
              const SizedBox(width: 8),
              Expanded(child: DropdownButtonFormField<String>(
                initialValue: selectedTerm.isNotEmpty
                    ? selectedTerm
                    : (termOptions.isNotEmpty ? termOptions.first : null),
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Term', prefixIcon: Icon(Icons.school_rounded), border: InputBorder.none),
                items: termOptions.map((term) => DropdownMenuItem(value: term, child: Text(term))).toList(),
                onChanged: (term) {
                  if (term != null) onTermChanged(term);
                },
              )),
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _QuickActionCard(emoji: isFemaleTheme ? '🧸' : '📚', title: 'Add Subject', color: isFemaleTheme ? const Color(0xFFB0468F) : const Color(0xFF6658D3), background: isFemaleTheme ? const Color(0xFFFFE6F4) : const Color(0xFFF1EEFF), onTap: onAddSubject)),
            const SizedBox(width: 12),
            Expanded(child: _QuickActionCard(emoji: isFemaleTheme ? '🎀' : '🏆', title: 'Add Result', color: const Color(0xFFFF8A65), background: const Color(0xFFFFF0EC), onTap: onAddResult)),
          ]),
          const SizedBox(height: 16),
          SummaryCard(title: 'My Score', value: exams.isEmpty ? '—' : '${average.toStringAsFixed(0)}%', caption: exams.isEmpty ? 'No results for this selection' : 'Average across ${exams.length} result${exams.length == 1 ? '' : 's'}', emoji: '⭐', color: const Color(0xFFFF8A65), background: const Color(0xFFFFF0EC)),
          if (exams.isNotEmpty) ...[
          const SizedBox(height: 16),
          Builder(builder: (context) {
            final scores = <String, List<double>>{};
            for (final exam in exams) {
              final subject = exam['subject'].toString();
              final mark = (exam['mark'] as num).toDouble();
              final max = (exam['max'] as num).toDouble();
              if (max > 0) scores.putIfAbsent(subject, () => []).add(mark / max * 100);
            }
            final subjectScores = scores.entries.map((entry) {
              final value = entry.value.reduce((a, b) => a + b) / entry.value.length;
              return MapEntry(entry.key, value);
            }).toList()
              ..sort((a, b) => b.value.compareTo(a.value));

            return Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(side: const BorderSide(color: Color(0xFFE9E5F8)), borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Row(children: [
                    Text('📊', style: TextStyle(fontSize: 24)),
                    SizedBox(width: 8),
                    Text('Subject Score Chart', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF252438))),
                  ]),
                  const SizedBox(height: 16),
                  for (final item in subjectScores)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Expanded(child: Text(item.key, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800))),
                          Text('${item.value.toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF6658D3))),
                        ]),
                        const SizedBox(height: 7),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            minHeight: 12,
                            value: (item.value.clamp(0, 100)) / 100,
                            backgroundColor: const Color(0xFFF0EDF8),
                            valueColor: AlwaysStoppedAnimation<Color>(item.value >= 80 ? const Color(0xFF26A69A) : item.value >= 60 ? const Color(0xFFFFB84D) : const Color(0xFFFF7A7A)),
                          ),
                        ),
                      ]),
                    ),
                ]),
              ),
            );
          }),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4C7),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFFFDB77), width: 2),
            ),
            child: Row(children: [
              Container(width: 58, height: 58, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Center(child: Text(exams.isEmpty ? '🌱' : '🏆', style: const TextStyle(fontSize: 30)))),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(message, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF5C4A24))),
                const SizedBox(height: 4),
                const Text('Keep trying. Every step makes you stronger!', style: TextStyle(fontSize: 13, color: Color(0xFF80692F))),
              ])),
            ]),
          ),
          ],
          if (exams.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(side: const BorderSide(color: Color(0xFFE9E5F8)), borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Text('🎉', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 8),
                  Text('My Latest Fun Results', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: Color(0xFF252438))),
                ]),
                const SizedBox(height: 12),
                for (final exam in exams.take(5))
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(color: const Color(0xFFF8F7FC), borderRadius: BorderRadius.circular(16)),
                      child: Row(children: [
                        const Text('✨', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(exam['title'].toString(), style: const TextStyle(fontWeight: FontWeight.w800)), Text(exam['subject'].toString(), style: const TextStyle(fontSize: 12, color: Color(0xFF77758A)))])),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFE4F7E8), borderRadius: BorderRadius.circular(12)), child: Text('${exam['mark']}/${exam['max']}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF328B45)))),
                      ]),
                    ),
              ]),
            ),
          ),
          ],
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String emoji;
  final String title;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  const _QuickActionCard({required this.emoji, required this.title, required this.color, required this.background, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          height: 112,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: color.withValues(alpha: 0.18), width: 2)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(emoji, style: const TextStyle(fontSize: 34)),
            const SizedBox(height: 7),
            Text(title, textAlign: TextAlign.center, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 14)),
          ]),
        ),
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String caption;
  final String emoji;
  final Color color;
  final Color background;

  const SummaryCard({super.key, required this.title, required this.value, required this.caption, required this.emoji, required this.color, required this.background});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(24), border: Border.all(color: color.withValues(alpha: 0.18), width: 2)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text(title, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w900))), Text(emoji, style: const TextStyle(fontSize: 22))]),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(color: color, fontSize: 34, height: 1, fontWeight: FontWeight.w900)),
        const SizedBox(height: 7),
        Text(caption, style: const TextStyle(color: Color(0xFF77758A), fontSize: 11, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class SubjectsPage extends StatelessWidget {
  final List<String> subjects;
  final List<Map<String, dynamic>> exams;
  final ValueChanged<String> onDelete;

  const SubjectsPage({super.key, required this.subjects, required this.exams, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    const colors = [
      (Color(0xFF6658D3), Color(0xFFF1EEFF), '📚'),
      (Color(0xFF26A69A), Color(0xFFE7F7F4), '🌈'),
      (Color(0xFFFF8A65), Color(0xFFFFF0EC), '⭐'),
      (Color(0xFF4F86F7), Color(0xFFEAF2FF), '🚀'),
    ];

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFEAF7FF), Color(0xFFFFFBF2)]),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFB84D), Color(0xFFFFCF70)]), borderRadius: BorderRadius.circular(26)),
            child: const Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('My Learning World', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF5C4A24))),
                SizedBox(height: 5),
                Text('Add all your favourite subjects!', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF80692F))),
              ])),
              Text('🌟', style: TextStyle(fontSize: 42)),
            ]),
          ),
          const SizedBox(height: 16),
          if (subjects.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 18),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), border: Border.all(color: const Color(0xFFE8E3F5))),
              child: const Column(children: [
                Text('📚', style: TextStyle(fontSize: 58)),
                SizedBox(height: 12),
                Text('No subjects yet', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                SizedBox(height: 6),
                Text('Tap “Add subject” to begin!', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF77758A))),
              ]),
            )
          else
            for (var index = 0; index < subjects.length; index++)
              Builder(builder: (context) {
                final subject = subjects[index];
                final count = exams.where((exam) => exam['subject'] == subject).length;
                final style = colors[index % colors.length];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                  decoration: BoxDecoration(color: style.$2, borderRadius: BorderRadius.circular(22), border: Border.all(color: style.$1.withValues(alpha: 0.18), width: 2)),
                  child: Row(children: [
                    Container(width: 58, height: 58, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Center(child: Text(style.$3, style: const TextStyle(fontSize: 30)))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(subject, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: style.$1)),
                      Text('$count result${count == 1 ? '' : 's'}', style: const TextStyle(fontSize: 12, color: Color(0xFF77758A), fontWeight: FontWeight.w600)),
                    ])),
                    IconButton(icon: const Icon(Icons.delete_outline_rounded), tooltip: 'Delete subject', onPressed: () => onDelete(subject)),
                  ]),
                );
              }),
        ],
      ),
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
        Text('No results yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text('Use Add result to begin.', style: TextStyle(color: Color(0xFF77758A))),
      ]));
    }

    final entries = <Widget>[];
    if (exams.isNotEmpty) {
      entries.add(const Padding(padding: EdgeInsets.fromLTRB(0, 16, 0, 8), child: Text('Saved marks', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))));
      for (final exam in exams) {
        entries.add(Card(child: ListTile(
          title: Text(exam['subject'].toString()),
          subtitle: Text('${exam['subject']} • ${exam['year']} • ${exam['term']}'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('${exam['mark']}%', style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Delete marks', onPressed: () => onDelete(exam)),
          ]),
        )));
      }
    }

    return ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 110), children: entries);
  }
}

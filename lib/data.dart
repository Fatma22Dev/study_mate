import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Topic {
  final String name;
  bool done;
  Topic(this.name, {this.done = false});
}

class Subject {
  final String name;
  final IconData icon;
  final Color color;
  final List<Topic> topics;

  Subject(this.name, this.icon, this.color, this.topics);

  int get doneCount => topics.where((t) => t.done).length;
  double get progress => topics.isEmpty ? 0 : doneCount / topics.length;
}

class TaskItem {
  final String title;
  final Subject subject;
  final String type;
  final DateTime date;
  bool done;

  TaskItem(this.title, this.subject, this.type, this.date, {this.done = false});
}

const taskTypes = ['Homework', 'Exam', 'Study'];

IconData iconForType(String type) {
  switch (type) {
    case 'Exam':
      return Icons.quiz;
    case 'Study':
      return Icons.menu_book;
    default:
      return Icons.edit_note;
  }
}

String formatDate(DateTime d) => '${d.day}/${d.month}';

class AppState extends ChangeNotifier {
  String userName = '';
  bool onboardingDone = false;

  final List<Subject> subjects = [
    Subject('Deep Learning', Icons.psychology, const Color(0xFF6C4CF1), [
      Topic('Neural Networks Basics', done: true),
      Topic('CNN', done: true),
      Topic('RNN & LSTM'),
      Topic('Transformers'),
      Topic('Optimization'),
    ]),
    Subject('Genetic Algorithms', Icons.biotech, const Color(0xFF2EAD6D), [
      Topic('Selection', done: true),
      Topic('Crossover'),
      Topic('Mutation'),
      Topic('Fitness Functions'),
      Topic('Applications'),
    ]),
    Subject(
      'Parallel & Distributed Computing',
      Icons.hub,
      const Color(0xFF2F80ED),
      [
        Topic('Threads & Processes', done: true),
        Topic('MPI'),
        Topic('MapReduce'),
        Topic('Synchronization'),
      ],
    ),
    Subject('Computational Vision', Icons.visibility, const Color(0xFFF2994A), [
      Topic('Image Filtering'),
      Topic('Edge Detection'),
      Topic('Feature Extraction'),
      Topic('Object Detection'),
    ]),
    Subject(
      'Software for Mobile Applications',
      Icons.phone_android,
      const Color(0xFFE5489A),
      [
        Topic('Widgets', done: true),
        Topic('State Management', done: true),
        Topic('Navigation'),
        Topic('Networking'),
        Topic('Local Storage'),
      ],
    ),
    Subject('Data Analysis', Icons.bar_chart, const Color(0xFF14A8A0), [
      Topic('Data Cleaning', done: true),
      Topic('Visualization', done: true),
      Topic('Statistics', done: true),
      Topic('Regression'),
      Topic('Clustering'),
    ]),
  ];

  late List<TaskItem> tasks = [
    TaskItem(
      'Deep Learning assignment 2',
      subjects[0],
      'Homework',
      DateTime.now().add(const Duration(days: 2)),
    ),
    TaskItem(
      'Review crossover methods',
      subjects[1],
      'Study',
      DateTime.now().add(const Duration(days: 1)),
    ),
    TaskItem(
      'Computer Vision midterm',
      subjects[3],
      'Exam',
      DateTime.now().add(const Duration(days: 7)),
    ),
    TaskItem(
      'Flutter project demo',
      subjects[4],
      'Homework',
      DateTime.now().add(const Duration(days: 4)),
    ),
  ];

  // ساعات المذاكرة من الاثنين للأحد
  final List<double> weeklyHours = [1.5, 2.0, 0.5, 3.0, 2.5, 1.0, 0.0];

  double get totalHours => weeklyHours.fold(0.0, (a, b) => a + b);

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    userName = prefs.getString('userName') ?? '';
    onboardingDone = prefs.getBool('onboardingDone') ?? false;
    _loadTopics(prefs);
    _loadTasks(prefs);
  }

  Future<void> completeOnboarding(String name) async {
    userName = name;
    onboardingDone = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
    await prefs.setBool('onboardingDone', true);
    notifyListeners();
  }

  void _loadTopics(SharedPreferences prefs) {
    final saved = prefs.getStringList('doneTopics');
    if (saved == null) return;
    for (final subject in subjects) {
      for (final topic in subject.topics) {
        topic.done = saved.contains('${subject.name}|${topic.name}');
      }
    }
  }

  void _loadTasks(SharedPreferences prefs) {
    final saved = prefs.getString('tasks');
    if (saved == null) return;
    final list = jsonDecode(saved) as List<dynamic>;
    tasks = [
      for (final item in list)
        TaskItem(
          item['title'] as String,
          subjects[item['subject'] as int],
          item['type'] as String,
          DateTime.parse(item['date'] as String),
          done: item['done'] as bool,
        ),
    ];
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final doneTopics = [
      for (final subject in subjects)
        for (final topic in subject.topics)
          if (topic.done) '${subject.name}|${topic.name}',
    ];
    final taskList = [
      for (final task in tasks)
        {
          'title': task.title,
          'subject': subjects.indexOf(task.subject),
          'type': task.type,
          'date': task.date.toIso8601String(),
          'done': task.done,
        },
    ];
    await prefs.setStringList('doneTopics', doneTopics);
    await prefs.setString('tasks', jsonEncode(taskList));
  }

  void toggleTopic(Topic t) {
    t.done = !t.done;
    _save();
    notifyListeners();
  }

  void toggleTask(TaskItem t) {
    t.done = !t.done;
    _save();
    notifyListeners();
  }

  void addTask(TaskItem t) {
    tasks.insert(0, t);
    _save();
    notifyListeners();
  }

  void removeTask(TaskItem t) {
    tasks.remove(t);
    _save();
    notifyListeners();
  }

  void addStudyHours(double hours) {
    weeklyHours[DateTime.now().weekday - 1] += hours;
    notifyListeners();
  }
}

// نسخة واحدة من البيانات بتشاركها كل الصفحات
final appState = AppState();

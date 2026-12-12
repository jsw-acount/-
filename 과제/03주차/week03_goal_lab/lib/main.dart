import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(home: StudyGoalPage()));
}

class StudyGoal {
  final String title;
  bool _isDone;
  StudyGoal(this.title, {bool isDone = false}) : _isDone = isDone;
  bool get isDone => _isDone;
  void toggle() => _isDone = !_isDone;
}

class StudyGoalPage extends StatefulWidget {
  const StudyGoalPage({super.key});
  @override
  State<StudyGoalPage> createState() => _StudyGoalPageState();
}

class _StudyGoalPageState extends State<StudyGoalPage> {
  final List<StudyGoal> _goals = [StudyGoal('Flutter 3주차 복습')];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Week 03 Goal Lab')),
      body: ListView.builder(
        itemCount: _goals.length,
        itemBuilder: (context, i) => CheckboxListTile(
          title: Text(_goals[i].title),
          value: _goals[i].isDone,
          onChanged: (_) => setState(() => _goals[i].toggle()),
        ),
      ),
    );
  }
}

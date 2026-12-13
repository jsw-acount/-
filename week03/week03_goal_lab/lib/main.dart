import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: StudyGoalPage(),
  ));
}

class StudyGoal {
  final String title;
  bool _isDone;

  StudyGoal(this.title, {bool isDone = false}) : _isDone = isDone;

  bool get isDone => _isDone;

  void toggle() {
    _isDone = !_isDone;
  }
}

class StudyGoalPage extends StatefulWidget {
  const StudyGoalPage({super.key});

  @override
  State<StudyGoalPage> createState() => _StudyGoalPageState();
}

class _StudyGoalPageState extends State<StudyGoalPage> {
  final TextEditingController _controller = TextEditingController();
  final List<StudyGoal> _goals = [
    StudyGoal('Flutter 3주차 객체지향 설계 복습'),
  ];
  String? _errorMessage;

  void _addGoal() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _errorMessage = '목표를 입력하세요';
      });
      return;
    }
    setState(() {
      _goals.add(StudyGoal(trimmed));
      _controller.clear();
      _errorMessage = null;
    });
  }

  void _toggleGoal(int index) {
    setState(() {
      _goals[index].toggle();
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
      appBar: AppBar(title: const Text('오늘의 학습 목표 (Week 03)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      labelText: '학습 목표 입력',
                      errorText: _errorMessage,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addGoal,
                  child: const Text('추가'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _goals.length,
                itemBuilder: (context, index) {
                  final goal = _goals[index];
                  return CheckboxListTile(
                    title: Text(
                      goal.title,
                      style: TextStyle(
                        decoration:
                            goal.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    value: goal.isDone,
                    onChanged: (_) => _toggleGoal(index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

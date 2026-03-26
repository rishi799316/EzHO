import 'package:flutter/material.dart';
import 'mockup_summary_screen.dart';

class MockupActiveScreen extends StatefulWidget {
  const MockupActiveScreen({super.key});

  @override
  State<MockupActiveScreen> createState() => _MockupActiveScreenState();
}

class _MockupActiveScreenState extends State<MockupActiveScreen> {
  int _timeLeft = 300; // 5 minutes mock
  int _currentQ = 0;

  final List<Map<String, dynamic>> _mockQuestions = [
    {
      'question': 'What is the powerhouse of the cell?',
      'options': ['Nucleus', 'Mitochondria', 'Ribosome', 'Golgi'],
      'answer': 1,
      'chosen': -1,
    },
    {
      'question': 'Who wrote Romeo and Juliet?',
      'options': ['Charles Dickens', 'William Shakespeare', 'Jane Austen', 'Ernest Hemingway'],
      'answer': 1,
      'chosen': -1,
    }
  ];

  void _submitAnswer(int index) {
    setState(() {
      _mockQuestions[_currentQ]['chosen'] = index;
    });
  }

  void _next() {
    if (_currentQ < _mockQuestions.length - 1) {
      setState(() => _currentQ++);
    } else {
      _finishTest();
    }
  }

  void _finishTest() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => MockupSummaryScreen(questions: _mockQuestions)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _mockQuestions[_currentQ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mockup Exam'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                '${(_timeLeft ~/ 60)}:${(_timeLeft % 60).toString().padLeft(2, '0')}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.redAccent),
              ),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Question ${_currentQ + 1} of ${_mockQuestions.length}', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 32),
            Text(
              q['question'],
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 48),
            ...List.generate(
              q['options'].length,
              (index) {
                final isSelected = q['chosen'] == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: ElevatedButton(
                    onPressed: () => _submitAnswer(index),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSelected ? Theme.of(context).primaryColor : Colors.white,
                      foregroundColor: isSelected ? Colors.white : Colors.black87,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.all(20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: isSelected ? Theme.of(context).primaryColor : Colors.grey[300]!),
                      ),
                    ),
                    child: Text(q['options'][index], style: const TextStyle(fontSize: 18)),
                  ),
                );
              },
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: q['chosen'] != -1 ? _next : null,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              child: Text(_currentQ == _mockQuestions.length - 1 ? 'Finish Exam' : 'Next Question'),
            )
          ],
        ),
      ),
    );
  }
}

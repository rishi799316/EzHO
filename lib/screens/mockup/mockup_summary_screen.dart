import 'package:flutter/material.dart';

class MockupSummaryScreen extends StatelessWidget {
  final List<Map<String, dynamic>> questions;
  
  const MockupSummaryScreen({super.key, required this.questions});

  @override
  Widget build(BuildContext context) {
    int correct = questions.where((q) => q['chosen'] == q['answer']).length;
    final incorrectQuestions = questions.where((q) => q['chosen'] != q['answer']).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Exam Result'), automaticallyImplyLeading: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
             Icon(correct == questions.length ? Icons.emoji_events : Icons.check_circle_outline, size: 80, color: Colors.amber),
            const SizedBox(height: 24),
            Text(
              'You scored $correct / ${questions.length}',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            if (incorrectQuestions.isNotEmpty)
               Text('AI Tutor Review', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24)),
            const SizedBox(height: 16),
            ...incorrectQuestions.map((q) => _buildAiReviewCard(context, q)).toList(),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              child: const Text('Back to Dashboard'),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildAiReviewCard(BuildContext context, Map<String, dynamic> q) {
    String userAnswer = q['chosen'] == -1 ? 'Skipped' : q['options'][q['chosen']];
    String correctAnswer = q['options'][q['answer']];
    
    return Card(
      color: Colors.red[50], // Soft red for incorrect
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Question: ${q['question']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text('Your Answer: $userAnswer', style: const TextStyle(color: Colors.red)),
            Text('Correct Answer: $correctAnswer', style: const TextStyle(color: Colors.green)),
            const Divider(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.smart_toy, color: Colors.purple),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'AI Explanation:\nThe correct answer is $correctAnswer because... (Mocked prompt output). You should revise this topic before attempting the next exam.',
                    style: TextStyle(color: Colors.purple[800], fontStyle: FontStyle.italic),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}

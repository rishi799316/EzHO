import 'package:flutter/material.dart';
import 'mockup_active_screen.dart';

class MockupSetupScreen extends StatelessWidget {
  const MockupSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.timer, size: 100, color: Colors.redAccent),
          const SizedBox(height: 24),
          Text(
            'Ready for a Challenge?',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 26),
          ),
          const SizedBox(height: 16),
          Text(
            'Take a full-length timed mockup test and let our AI tutor explain your mistakes.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const MockupActiveScreen()));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16)),
            child: const Text('Start Mockup', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }
}

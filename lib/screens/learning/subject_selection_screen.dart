import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_models.dart';
import '../../providers/app_state.dart';
import '../../widgets/glass_card.dart';
import 'learning_path_map_screen.dart';

class SubjectSelectionScreen extends StatelessWidget {
  const SubjectSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final subjects = context.watch<AppState>().subjects;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF070B18), Color(0xFF0B1220), Color(0xFF1A1230)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Pick a subject',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              'Subject-specific paths unlock progressively like a polished level map.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: subjects.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.88,
              ),
              itemBuilder: (context, index) {
                final subject = subjects[index];
                return _SubjectCard(subject: subject);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final SubjectProgress subject;

  const _SubjectCard({required this.subject});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<AppState>().selectSubject(subject.id);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => LearningPathMapScreen(subject: subject)),
        );
      },
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 54,
              width: 54,
              decoration: BoxDecoration(
                color: subject.color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(subject.icon, color: subject.color),
            ),
            const SizedBox(height: 14),
            Text(subject.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(subject.subtitle, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            const Spacer(),
            LinearProgressIndicator(
              value: subject.progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(999),
              color: subject.color,
              backgroundColor: subject.color.withOpacity(0.12),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.rocket_launch_rounded, size: 16, color: Color(0xFF64748B)),
                const SizedBox(width: 6),
                Text('${(subject.progress * 100).round()}% done', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

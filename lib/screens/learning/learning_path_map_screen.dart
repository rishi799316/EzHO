import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_models.dart';
import '../../providers/app_state.dart';
import '../../widgets/glass_card.dart';
import 'active_learning_quiz_screen.dart';

class LearningPathMapScreen extends StatelessWidget {
  final SubjectProgress subject;

  const LearningPathMapScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final levels = context.watch<AppState>().currentLevels(subject.id).take(5).toList().reversed.toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF070B18),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          subject.title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF070B18), Color(0xFF0B1220), Color(0xFF1A1230)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              GlassCard(
                gradient: LinearGradient(
                  colors: [const Color(0xFF111827).withOpacity(0.96), subject.color.withOpacity(0.84)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                child: Row(
                  children: [
                    Container(
                      height: 56,
                      width: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(subject.icon, color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Transform.translate(
                        offset: const Offset(0, -2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subject.subtitle,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFFEAF2FF)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('Level path', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 6),
              Text('Tap an unlocked level to start a quiz set. Progress unlocks the next node.', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 22),
              ...List.generate(levels.length, (index) {
                final level = levels[index];
                final offset = index.isEven ? -42.0 : 42.0;
                return Column(
                  children: [
                    _TrailNode(
                      subject: subject,
                      level: level,
                      offsetX: offset,
                    ),
                    if (index != levels.length - 1) const _GlowDotSeparator(),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrailNode extends StatelessWidget {
  final SubjectProgress subject;
  final QuizLevel level;
  final double offsetX;

  const _TrailNode({required this.subject, required this.level, required this.offsetX});

  @override
  Widget build(BuildContext context) {
    final baseColor = level.unlocked ? subject.color : const Color(0xFF64748B);
    final color = level.completed ? baseColor.withOpacity(0.95) : baseColor;
    final iconColor = level.unlocked ? Colors.white : const Color(0xFFCBD5F5);
    final icon = level.completed
        ? Icons.verified_rounded
        : level.unlocked
            ? Icons.play_arrow_rounded
            : Icons.lock_rounded;

    return Transform.translate(
      offset: Offset(offsetX, 0),
      child: GestureDetector(
        onTap: level.unlocked
            ? () {
                context.read<AppState>().selectLevel(level.id);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ActiveLearningQuizScreen(subject: subject, level: level)),
                );
              }
            : null,
        child: Container(
          height: 86,
          width: 86,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.22),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: color.withOpacity(0.7), width: 2),
          ),
          child: Icon(icon, color: iconColor, size: 36),
        ),
      ),
    );
  }
}

class _GlowDotSeparator extends StatelessWidget {
  const _GlowDotSeparator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Container(
        height: 12,
        width: 12,
        decoration: BoxDecoration(
          color: const Color(0xFF7CFF5B),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7CFF5B).withOpacity(0.65),
              blurRadius: 14,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}


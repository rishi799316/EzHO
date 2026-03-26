import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/section_header.dart';

class ProgressDashboardScreen extends StatelessWidget {
  const ProgressDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;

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
            GlassCard(
              gradient: const LinearGradient(
                colors: [Color(0xFF111827), Color(0xFF7C3AED)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Row(
                children: [
                  Container(
                    height: 62,
                    width: 62,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.insights_rounded, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Progress Dashboard',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'See where you are strong, where you need work, and how much XP is left to level up.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.84)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _statCard(context, 'XP', '${user?.xp ?? 0}', Icons.star_rounded, const Color(0xFFF59E0B))),
                const SizedBox(width: 12),
                Expanded(child: _statCard(context, 'Streak', '${user?.streak ?? 0} days', Icons.local_fire_department_rounded, const Color(0xFFF97316))),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _statCard(context, 'Level', '${user?.level ?? 1}', Icons.trending_up_rounded, const Color(0xFF4F46E5))),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    context,
                    'Badges',
                    '${state.badges.length}/${state.badgeCatalog.length}',
                    Icons.verified_rounded,
                    const Color(0xFF10B981),
                    onTap: () => _showBadgeCatalog(context, state),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Weekly momentum', subtitle: 'Daily XP trend from the last 7 sessions'),
                  const SizedBox(height: 12),
                  SizedBox(height: 140, child: _MomentumChart(points: _buildWeeklySeries(state))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Weak subject focus', subtitle: 'Lower accuracy needs the most attention'),
                  const SizedBox(height: 12),
                  ..._weakSubjectBars(context, state),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Subject mastery', subtitle: 'Accuracy and completion by subject'),
                  const SizedBox(height: 12),
                  ...state.subjects.map(
                    (subject) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _subjectRow(
                        context,
                        subject.title,
                        subject.progress,
                        subject.color,
                        '${subject.completedLevels}/${subject.totalLevels} levels',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Weak topics', subtitle: 'These should appear more often in your adaptive practice'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: (user?.weakTopics ?? const <String>[])
                        .map(
                          (topic) => Chip(
                            label: Text(topic),
                            labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                            avatar: const Icon(Icons.track_changes_rounded, size: 18, color: Color(0xFF22D3EE)),
                            backgroundColor: const Color(0xFF111827),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Earned badges', subtitle: 'Milestones that reward consistent practice'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: state.badges.map((badge) => _badgeTile(context, badge.title, badge.description, badge.icon, badge.color)).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => context.read<AppState>().resetProgressForTesting(),
                child: const Text('Reset progress'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    final content = GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: content);
  }

  Widget _subjectRow(BuildContext context, String subject, double accuracy, Color color, String trail) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(subject, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text('${(accuracy * 100).round()}%', style: TextStyle(color: color, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: accuracy,
          minHeight: 9,
          borderRadius: BorderRadius.circular(999),
          color: color,
          backgroundColor: color.withOpacity(0.16),
        ),
        const SizedBox(height: 6),
        Text(trail, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _badgeTile(BuildContext context, String title, String description, IconData icon, Color color) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827).withOpacity(0.88),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 10),
          Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          Text(description, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: const Color(0xFFE2E8F0))),
        ],
      ),
    );
  }

  List<double> _buildWeeklySeries(AppState state) {
    final history = state.recentSessionAccuracy;
    if (history.isEmpty) {
      return [0.2, 0.25, 0.4, 0.35, 0.55, 0.6, 0.75];
    }

    // Use the last up-to-7 quiz sessions to plot momentum.
    final points = history.length <= 7
        ? history
        : history.sublist(history.length - 7);

    // Pad to 7 entries so the chart layout stays consistent.
    if (points.length < 7) {
      final first = points.first;
      return List<double>.generate(7, (i) {
        final idx = i - (7 - points.length);
        if (idx < 0) return first;
        return points[idx];
      });
    }

    return points;
  }

  List<Widget> _weakSubjectBars(BuildContext context, AppState state) {
    final subjects = [...state.subjects];
    subjects.sort((a, b) => a.accuracy.compareTo(b.accuracy));
    final focus = subjects.take(4).toList();

    return focus
        .map(
          (subject) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 90,
                  child: Text(subject.title, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: subject.accuracy,
                      minHeight: 10,
                      color: subject.color,
                      backgroundColor: subject.color.withOpacity(0.14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${(subject.accuracy * 100).round()}%', style: TextStyle(color: subject.color, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        )
        .toList();
  }

  void _showBadgeCatalog(BuildContext context, AppState state) {
    final earned = state.badges.map((badge) => badge.title).toSet();
    final total = state.badgeCatalog.length;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0B1220),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Badges', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.white)),
                    const Spacer(),
                    Text('${earned.length}/$total earned', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFFB9C2EE))),
                  ],
                ),
                const SizedBox(height: 16),
                ...state.badgeCatalog.map(
                  (badge) {
                    final isEarned = earned.contains(badge.title);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              height: 46,
                              width: 46,
                              decoration: BoxDecoration(
                                color: badge.color.withOpacity(0.16),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(badge.icon, color: badge.color),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(badge.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: Colors.white)),
                                  const SizedBox(height: 4),
                                  Text(badge.description, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: const Color(0xFFE2E8F0))),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: isEarned ? const Color(0xFF10B981).withOpacity(0.16) : const Color(0xFF334155).withOpacity(0.4),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                isEarned ? 'Earned' : 'Locked',
                                style: TextStyle(
                                  color: isEarned ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MomentumChart extends StatelessWidget {
  final List<double> points;

  const _MomentumChart({required this.points});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MomentumChartPainter(points: points),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0xFF0B1220).withOpacity(0.35),
        ),
      ),
    );
  }
}

class _MomentumChartPainter extends CustomPainter {
  final List<double> points;

  const _MomentumChartPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    const padX = 12.0;
    const padY = 12.0;
    final width = size.width - padX * 2;
    final height = size.height - padY * 2;

    final paintLine = Paint()
      ..color = const Color(0xFF22D3EE)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final paintFill = Paint()
      ..color = const Color(0xFF22D3EE).withOpacity(0.18)
      ..style = PaintingStyle.fill;

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = padX + (i / (points.length - 1)) * width;
      final y = padY + (1 - points[i]) * height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(padX + width, padY + height)
      ..lineTo(padX, padY + height)
      ..close();

    canvas.drawPath(fillPath, paintFill);
    canvas.drawPath(path, paintLine);

    final dotPaint = Paint()..color = Colors.white;
    for (var i = 0; i < points.length; i++) {
      final x = padX + (i / (points.length - 1)) * width;
      final y = padY + (1 - points[i]) * height;
      canvas.drawCircle(Offset(x, y), 3.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

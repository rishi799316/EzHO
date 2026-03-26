import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_models.dart';
import '../../providers/app_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/check_in_calendar.dart';
import '../clan/clan_hub_screen.dart';
import '../learning/learning_path_map_screen.dart';
import '../learning/subject_selection_screen.dart';
import '../progress/progress_dashboard_screen.dart';

class MainDashboardScreen extends StatefulWidget {
  const MainDashboardScreen({super.key});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isTeacher = state.isTeacher;

    final studentPages = [
      const _StudentHome(),
      const SubjectSelectionScreen(),
      const ProgressDashboardScreen(),
      const ClanHubScreen(),
    ];

    final teacherPages = [
      const _TeacherHome(),
      const ClanHubScreen(),
    ];

    final pages = isTeacher ? teacherPages : studentPages;

    int displayIndex = _currentIndex;
    if (isTeacher && _currentIndex >= 2) {
      displayIndex = 1;
    }

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: const Text('EASY HO'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async => context.read<AppState>().signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: IndexedStack(index: displayIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: displayIndex,
        onDestinationSelected: (index) => setState(() {
          if (isTeacher) {
            _currentIndex = index == 1 ? 3 : 0;
          } else {
            _currentIndex = index;
          }
        }),
        destinations: isTeacher
            ? const [
                NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events_rounded), label: 'Arena'),
              ]
            : const [
                NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map_rounded), label: 'Path'),
                NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights_rounded), label: 'Progress'),
                NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events_rounded), label: 'Arena'),
              ],
      ),
    );
  }
}

class _StudentHome extends StatelessWidget {
  const _StudentHome();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;
    final isTeacher = state.isTeacher;
    final recommendedSubject = _recommendedSubject(state, user);
    final nextLevel = recommendedSubject == null ? null : _nextLevel(state, recommendedSubject.id);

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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            GlassCard(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF111827).withOpacity(0.96),
                  const Color(0xFF1F2937).withOpacity(0.88),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white.withOpacity(0.18),
                        child: Text(
                          user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'G',
                          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${user?.name ?? 'User'}',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isTeacher ? 'Teacher' : '${user?.studentClass.label ?? 'SEE'} learner',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.88)),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF97316).withOpacity(0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.local_fire_department_rounded, color: const Color(0xFFF97316), size: 18),
                            const SizedBox(width: 6),
                            Text('${user?.streak ?? 0} day streak', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Your next win is close. Keep the momentum alive.',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Adaptive practice focuses on your weak topics and moves you forward level by level.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.88)),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _miniStat('XP', '${user?.xp ?? 0}', Icons.star_rounded, const Color(0xFFF59E0B)),
                      const SizedBox(width: 10),
                      _miniStat('Level', '${user?.level ?? 1}', Icons.trending_up_rounded, const Color(0xFF4F46E5)),
                      const SizedBox(width: 10),
                      _miniStat('Badges', '${user?.badges.length ?? 0}', Icons.verified_rounded, const Color(0xFF10B981)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (recommendedSubject != null)
              GlassCard(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF111827).withOpacity(0.96),
                    const Color(0xFF1F2937).withOpacity(0.88),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: 'Continue learning',
                      subtitle: 'A recommended path based on your current weak topics',
                    ),
                    const SizedBox(height: 16),
                    recommendedSubject != null
                        ? _recommendedCard(context, recommendedSubject!, nextLevel)
                        : Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: 56,
                                  width: 56,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const Icon(Icons.verified_rounded, color: Color(0xFF10B981), size: 28),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('All caught up! 🎉', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.white)),
                                      SizedBox(height: 4),
                                      Text('You\'ve completed 50%+ on all subjects', style: TextStyle(fontSize: 14, color: Colors.white70)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            GlassCard(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF111827).withOpacity(0.96),
                  const Color(0xFF1F2937).withOpacity(0.88),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Today\'s challenge', subtitle: 'Small missions keep the streak alive'),
                  const SizedBox(height: 8),
                  ...state.challenges.take(3).map(
                    (challenge) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _challengeTile(context, challenge),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF111827).withOpacity(0.96),
                  const Color(0xFF1F2937).withOpacity(0.88),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CheckInCalendar(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeacherHome extends StatelessWidget {
  const _TeacherHome();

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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            // Greeting Card
            GlassCard(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF111827).withOpacity(0.96),
                  const Color(0xFF1F2937).withOpacity(0.88),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white.withOpacity(0.18),
                        child: Text(
                          user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'T',
                          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${user?.name ?? 'Teacher'}',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Instructor Dashboard',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.88)),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C3AED).withOpacity(0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.school_rounded, color: const Color(0xFF7C3AED), size: 18),
                            const SizedBox(width: 6),
                            Text('Educator', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Manage your classes and track student progress.',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Create clans, set assignments, and monitor your students\' learning journey in one place.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.88)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Quick Actions
            GlassCard(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF111827).withOpacity(0.96),
                  const Color(0xFF1F2937).withOpacity(0.88),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Quick Actions',
                    subtitle: 'Manage your teaching dashboard',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _actionButton(
                          context,
                          icon: Icons.group_add_rounded,
                          label: 'Create Clan',
                          color: const Color(0xFF7C3AED),
                          onTap: () {
                            // Navigate to Arena to create clan
                            if (context.mounted) {
                              final mainState = context.findAncestorStateOfType<_MainDashboardScreenState>();
                              mainState?.setState(() => mainState._currentIndex = 3);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _actionButton(
                          context,
                          icon: Icons.analytics_rounded,
                          label: 'View Analytics',
                          color: const Color(0xFF10B981),
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Go to Arena → Select Clan → View Analytics')),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: _actionButton(
                      context,
                      icon: Icons.assignment_rounded,
                      label: 'Manage Assignments',
                      color: const Color(0xFFF97316),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Assignment management coming soon')),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Quick Info
            GlassCard(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF111827).withOpacity(0.96),
                  const Color(0xFF1F2937).withOpacity(0.88),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Getting Started',
                    subtitle: 'Tips for teachers',
                  ),
                  const SizedBox(height: 16),
                  _infoTile(
                    context,
                    icon: Icons.info_rounded,
                    title: 'Create a Clan',
                    subtitle: 'Start by creating a clan in the Arena tab to add your students',
                    color: const Color(0xFF4F46E5),
                  ),
                  const SizedBox(height: 12),
                  _infoTile(
                    context,
                    icon: Icons.people_rounded,
                    title: 'Share Code',
                    subtitle: 'Share your clan code with students so they can join',
                    color: const Color(0xFF22D3EE),
                  ),
                  const SizedBox(height: 12),
                  _infoTile(
                    context,
                    icon: Icons.trending_up_rounded,
                    title: 'Track Progress',
                    subtitle: 'Monitor student performance with detailed analytics',
                    color: const Color(0xFF10B981),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(BuildContext context, {required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(BuildContext context, {required IconData icon, required String title, required String subtitle, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827).withOpacity(0.88),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

SubjectProgress? _recommendedSubject(AppState state, AppUser? user) {
    if (user == null || state.subjects.isEmpty) return null;
    
    // Filter subjects with progress below 50%
    final incompletedSubjects = state.subjects
        .where((subject) => subject.progress < 0.5)
        .toList();
    
    if (incompletedSubjects.isEmpty) return null;
    
    // Prioritize weak subjects (low accuracy) that need learning
    // If tied on weak topics, pick the one with lowest progress
    SubjectProgress? bestMatch;
    for (final subject in incompletedSubjects) {
      if (subject.focusTopics.any(user.weakTopics.contains)) {
        // Prefer subjects with weak topics
        if (bestMatch == null || 
            subject.accuracy < bestMatch.accuracy ||
            (subject.accuracy == bestMatch.accuracy && subject.progress < bestMatch.progress)) {
          bestMatch = subject;
        }
      }
    }
    
    // If no weak topics found in incomplete subjects, recommend the weakest incomplete subject
    if (bestMatch == null) {
      bestMatch = incompletedSubjects.reduce((a, b) => 
        a.accuracy < b.accuracy ? a : b
      );
    }
    
    return bestMatch;
  }

QuizLevel? _nextLevel(AppState state, String subjectId) {
    final levels = state.currentLevels(subjectId);
    for (final level in levels) {
      if (level.unlocked && !level.completed) return level;
    }
    return levels.isNotEmpty ? levels.first : null;
  }

Widget _miniStat(String label, String value, IconData icon, Color? iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF111827).withOpacity(0.88),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Container(
              height: 32,
              width: 32,
              decoration: BoxDecoration(
                color: (iconColor ?? Colors.white).withOpacity(0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor ?? Colors.white, size: 18),
            ),
          ],
        ),
      ),
    );
  }

Widget _recommendedCard(BuildContext context, SubjectProgress subject, QuizLevel? level) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827).withOpacity(0.88),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: subject.color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(subject.icon, color: subject.color, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(level != null ? '${level.title}  •  ${level.topic}' : subject.subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AppState>().selectSubject(subject.id);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => LearningPathMapScreen(subject: subject)),
              );
            },
            child: const Text('Play'),
          ),
        ],
      ),
    );
  }

Widget _challengeTile(BuildContext context, ChallengeCard challenge) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827).withOpacity(0.88),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: challenge.color.withOpacity(0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(challenge.icon, color: challenge.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(challenge.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 4),
                Text(challenge.description, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.75))),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: challenge.progress,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(999),
                  backgroundColor: Colors.white.withOpacity(0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(challenge.color),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('+${challenge.rewardXp} XP', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: challenge.color)),
              const SizedBox(height: 4),
              Text('${(challenge.progress * 100).round()}%', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

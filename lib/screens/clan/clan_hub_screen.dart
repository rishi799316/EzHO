import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/app_models.dart';
import '../../providers/app_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/section_header.dart';
import 'clan_challenge_summary_screen.dart';
import 'class_insights_screen.dart';

class ClanHubScreen extends StatefulWidget {
  const ClanHubScreen({super.key});

  @override
  State<ClanHubScreen> createState() => _ClanHubScreenState();
}

class _ClanHubScreenState extends State<ClanHubScreen> {
  String? _selectedClanId;

  @override
  void initState() {
    super.initState();
    // Don't initialize here, let the build method handle it
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isTeacher = state.isTeacher;
    final clansStream = state.clansForUser();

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
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          children: [
            GlassCard(
              gradient: const LinearGradient(
                colors: [Color(0xFF111827), Color(0xFF4F46E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 64,
                        width: 64,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTeacher ? 'Clan HQ' : 'Community Arena',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Colors.white, 
                                fontWeight: FontWeight.w800,
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isTeacher
                                  ? 'Manage challenges and track student progress'
                                  : 'Compete with your classmates in challenges',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withOpacity(0.72),
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  StreamBuilder<List<ClanInfo>>(
                    stream: clansStream,
                    builder: (context, clanSnapshot) {
                      final clans = clanSnapshot.data ?? <ClanInfo>[];
                      if (clans.isEmpty) {
                        return Row(
                          children: [
                            _heroStat(context, 'Your Rank', '--', Icons.leaderboard_rounded),
                            const SizedBox(width: 14),
                            _heroStat(context, 'Total Trophies', '0', Icons.emoji_events_rounded),
                          ],
                        );
                      }

                      final selectedClan = clans.any((c) => c.id == _selectedClanId)
                          ? clans.firstWhere((c) => c.id == _selectedClanId)
                          : clans.first;

                      return StreamBuilder<Map<String, int>>(
                        stream: state.currentUserLeaderboardStatsForClan(selectedClan.id),
                        builder: (context, statsSnapshot) {
                          final stats = statsSnapshot.data ?? const {'rank': 0, 'trophies': 0};
                          final rank = stats['rank'] ?? 0;
                          final trophies = stats['trophies'] ?? 0;

                          return Row(
                            children: [
                              _heroStat(context, 'Your Rank', rank > 0 ? '#$rank' : '--', Icons.leaderboard_rounded),
                              const SizedBox(width: 14),
                              _heroStat(context, 'Total Trophies', '$trophies', Icons.emoji_events_rounded),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Your clans',
                    subtitle: isTeacher
                        ? 'Create a clan for each class and share the code with students.'
                        : 'Ask your teacher for a clan code, then join here.',
                  ),
                  const SizedBox(height: 12),
                  if (isTeacher)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _createClan(context),
                        icon: const Icon(Icons.group_add_rounded),
                        label: const Text('Create clan'),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _joinClan(context),
                        icon: const Icon(Icons.vpn_key_rounded),
                        label: const Text('Join clan with code'),
                      ),
                    ),
                  const SizedBox(height: 12),
                  StreamBuilder<List<ClanInfo>>(
                    stream: clansStream,
                    builder: (context, snapshot) {
                      final clans = snapshot.data ?? [];
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()));
                      }
                      if (clans.isEmpty) {
                        return Text(
                          isTeacher
                              ? 'No clans yet. Create one for your class and share the invite code.'
                              : 'You are not in a clan yet. Join using the code your teacher gives you.',
                        );
                      }
                      return Column(
                        children: clans.map((clan) => _clanCard(context, clan, state)).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<ClanInfo>>(
              stream: clansStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  // Show loading state for leaderboard section too
                  return GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        SectionHeader(
                          title: 'Weekly leaderboard',
                          subtitle: 'Challenge winners 🏆',
                        ),
                        SizedBox(height: 12),
                        Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final clans = snapshot.data ?? [];
                if (clans.isEmpty) {
                  return const SizedBox.shrink();
                }
                
                // Ensure we have a valid selected clan
                if (_selectedClanId == null || !clans.any((c) => c.id == _selectedClanId)) {
                  _selectedClanId = clans.first.id;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {
                        _selectedClanId = clans.first.id;
                      });
                    }
                  });
                }
                
                final selectedClan = clans.firstWhere((c) => c.id == _selectedClanId, orElse: () => clans.first);

                return GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: const SectionHeader(
                              title: 'Top Players',
                              subtitle: 'Trophy rankings this week 🏆',
                            ),
                          ),
                          if (clans.length > 1)
                            SizedBox(
                              width: 160,
                              child: DropdownButton<String>(
                                value: _selectedClanId ?? clans.first.id,
                                isExpanded: true,
                                dropdownColor: const Color(0xFF0B1220),
                                underline: Container(),
                                items: clans
                                    .map((clan) => DropdownMenuItem(
                                          value: clan.id,
                                          child: Text(
                                            clan.name,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedClanId = value;
                                  });
                                },
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      StreamBuilder<List<LeaderboardEntry>>(
                        stream: state.leaderboardForClan(selectedClan.id),
                        builder: (context, lbSnapshot) {
                          if (lbSnapshot.hasError) {
                            return Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Error loading leaderboard',
                                    style: TextStyle(color: Colors.red[400]),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${lbSnapshot.error}'.length > 100 
                                      ? '${lbSnapshot.error}'.substring(0, 100) + '...'
                                      : '${lbSnapshot.error}',
                                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                                  ),
                                ],
                              ),
                            );
                          }
                          
                          if (lbSnapshot.connectionState == ConnectionState.waiting) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(12),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          
                          final entries = lbSnapshot.data ?? [];
                          if (entries.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.all(12),
                              child: Text(
                                'No leaderboard data yet. Win challenges to earn trophies!',
                              ),
                            );
                          }
                          
                          return SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ...entries.take(10).map((entry) {
                                  final rank = entries.indexOf(entry) + 1;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: GlassCard(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                        child: Row(
                                          children: [
                                            Container(
                                              height: 56,
                                              width: 56,
                                              decoration: BoxDecoration(
                                                color: entry.color.withOpacity(0.12),
                                                borderRadius: BorderRadius.circular(16),
                                                border: Border.all(color: entry.color.withOpacity(0.3), width: 1.5),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  '#$rank',
                                                  style: TextStyle(
                                                    color: entry.color,
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 18,
                                                    letterSpacing: -0.5,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    entry.name,
                                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                      fontWeight: FontWeight.w700,
                                                      fontSize: 16,
                                                      letterSpacing: -0.3,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    entry.school,
                                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                      fontSize: 13,
                                                      color: Colors.white.withOpacity(0.6),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Row(
                                                  children: [
                                                    const Icon(Icons.emoji_events_rounded, size: 22, color: Color(0xFFFDB022)),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      '${entry.trophies}',
                                                      style: const TextStyle(
                                                        color: Color(0xFFFDB022),
                                                        fontWeight: FontWeight.w800,
                                                        fontSize: 16,
                                                        letterSpacing: -0.3,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Daily Streak',
                    subtitle: 'Keep practicing for bonus rewards',
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Continue your learning streak to unlock multipliers and exclusive rewards. Every day counts!',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.7),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: 0.72,
                      minHeight: 12,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        const Color(0xFF8B5CF6).withOpacity(0.8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '5 of 7 days',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF8B5CF6).withOpacity(0.4),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'Bonus rewards',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: Color(0xFFC4B5FD),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _clanCard(BuildContext context, ClanInfo clan, AppState state) {
    final isTeacher = clan.teacherIds.contains(state.user?.uid);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    clan.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                if (isTeacher)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0EA5E9).withOpacity(0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Code: ${clan.code}',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF38BDF8)),
                    ),
                  ),
                if (!isTeacher)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Student',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${clan.memberIds.length} members • ${clan.classLabel}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            if (isTeacher)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ClassInsightsScreen(clan: clan),
                    ),
                  ),
                  icon: const Icon(Icons.analytics_rounded, size: 18),
                  label: const Text('View Analytics'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED).withOpacity(0.2),
                    foregroundColor: const Color(0xFFC4B5FD),
                    side: BorderSide(
                      color: const Color(0xFF7C3AED).withOpacity(0.4),
                      width: 1,
                    ),
                  ),
                ),
              ),
            StreamBuilder<List<ClanResource>>(
              stream: state.resourcesForClan(clan.id),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    'Could not load question banks: ${snapshot.error}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.redAccent),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: LinearProgressIndicator(minHeight: 4),
                  );
                }
                final resources = snapshot.data ?? [];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Question banks', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                        if (isTeacher)
                          TextButton.icon(
                            onPressed: () => _addResource(context, clan),
                            icon: const Icon(Icons.upload_file_rounded, size: 18),
                            label: const Text('Upload', style: TextStyle(fontSize: 13)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (resources.isEmpty)
                      Text(
                        isTeacher
                            ? 'No question banks yet. Upload past papers or practice sets for your clan.'
                            : 'Your teacher hasn\'t shared any question banks yet.',
                        style: Theme.of(context).textTheme.bodySmall,
                      )
                    else
                      SizedBox(
                        height: 88,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: resources.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final res = resources[index];
                            return GestureDetector(
                              onTap: () => _openResourceImage(context, res),
                              child: Container(
                                width: 150,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.all(8),
                                child: Row(
                                  children: [
                                    Container(
                                      height: 56,
                                      width: 56,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        color: Colors.white.withOpacity(0.10),
                                      ),
                                      child: res.isPdf
                                          ? const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFF97316))
                                          : res.imageUrl.isEmpty
                                              ? const Icon(Icons.insert_drive_file_rounded, color: Colors.white70)
                                              : ClipRRect(
                                                  borderRadius: BorderRadius.circular(14),
                                                  child: Image.network(res.imageUrl, fit: BoxFit.cover),
                                                ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            res.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${res.subjectLabel} • ${res.isPdf ? 'PDF' : 'Image'}',
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  color: const Color(0xFF94A3B8),
                                                  fontSize: 11,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
            StreamBuilder<List<ClanChallenge>>(
              stream: state.challengesForClan(clan.id),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    'Could not load challenges: ${snapshot.error}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.redAccent),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: LinearProgressIndicator(minHeight: 6),
                  );
                }
                final challenges = snapshot.data ?? [];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Active challenges', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                        if (isTeacher)
                          OutlinedButton.icon(
                            onPressed: () => _createChallenge(context, clan),
                            icon: const Icon(Icons.add_task_rounded, size: 18),
                            label: const Text('New challenge', style: TextStyle(fontSize: 13)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (challenges.isEmpty)
                      const Text('No challenges yet. Teachers can create MCQ battles for this clan.')
                    else
                      ...challenges
                          .take(3)
                          .map((challenge) => _challengeTile(context, clan, challenge, isTeacher))
                          .toList(),
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
            if (isTeacher)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _discardClan(context, clan),
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                  label: const Text('Discard clan', style: TextStyle(color: Colors.redAccent)),
                ),
              )
            else
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _leaveClan(context, clan),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Leave clan'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _challengeTile(BuildContext context, ClanInfo clan, ClanChallenge challenge, bool isTeacher) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.flash_on_rounded, color: Color(0xFFFACC15)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(challenge.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                Text('${challenge.subjectId} • ${challenge.levelId} • ${challenge.questionCount} questions', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ClanChallengeSummaryScreen(clanId: clan.id, challenge: challenge, isTeacher: isTeacher),
                ),
              );
            },
            child: Text(isTeacher ? 'View summary' : 'View results'),
          ),
        ],
      ),
    );
  }

  Future<void> _createClan(BuildContext context) async {
    final nameController = TextEditingController();
    final classController = TextEditingController(text: StudentClass.class12.label);
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create clan', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Clan name'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter a clan name' : null,
                ),
                TextFormField(
                  controller: classController,
                  decoration: const InputDecoration(labelText: 'Class label (SEE/Class 11/Class 12)'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter class label' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          ElevatedButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF22D3EE),
              foregroundColor: Colors.white,
            ),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (result != true) return;
    await context.read<AppState>().createClan(
          name: nameController.text.trim(),
          classLabel: classController.text.trim(),
        );
  }

  Future<void> _joinClan(BuildContext context) async {
    final codeController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Join clan', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: TextFormField(
              controller: codeController,
              decoration: const InputDecoration(labelText: 'Invite code'),
              validator: (value) => value == null || value.trim().isEmpty ? 'Enter a code' : null,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          ElevatedButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF22D3EE),
              foregroundColor: Colors.white,
            ),
            child: const Text('Join'),
          ),
        ],
      ),
    );
    if (result != true) return;
    try {
      await context.read<AppState>().joinClanWithCode(codeController.text.trim());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Joined clan successfully!',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFF059669),
            duration: const Duration(seconds: 3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            margin: const EdgeInsets.all(16),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceFirst('Exception: ', ''),
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFFDC2626),
            duration: const Duration(seconds: 4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            margin: const EdgeInsets.all(16),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _addResource(BuildContext context, ClanInfo clan) async {
    final state = context.read<AppState>();
    final subjects = state.subjects;
    final titleController = TextEditingController();
    final categoryController = TextEditingController(text: subjects.isNotEmpty ? subjects.first.title : 'General');
    final formKey = GlobalKey<FormState>();
    Uint8List? selectedBytes;
    String? selectedFileName;
    String? selectedExtension;
    String selectedSubjectId = subjects.isNotEmpty ? subjects.first.id : 'custom';
    String selectedSubjectLabel = subjects.isNotEmpty ? subjects.first.title : 'General';

    Future<void> pickFile(StateSetter setDialogState) async {
      try {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Opening file picker...',
                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              backgroundColor: const Color(0xFF2563EB),
              duration: const Duration(seconds: 2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              margin: const EdgeInsets.all(16),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        final pickerResult = await FilePicker.platform.pickFiles(
          withData: true,
          type: FileType.custom,
          allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp', 'gif'],
          dialogTitle: 'Select an image (PNG, JPG, GIF, WebP)',
          lockParentWindow: true,
        );
        if (pickerResult == null || pickerResult.files.isEmpty) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'No file selected.',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                ),
                backgroundColor: const Color(0xFF8B5CF6),
                duration: const Duration(seconds: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                margin: const EdgeInsets.all(16),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }
        final file = pickerResult.files.single;
        if (file.bytes == null) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'Could not read file. Try a different image.',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                ),
                backgroundColor: const Color(0xFFF59E0B),
                duration: const Duration(seconds: 3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                margin: const EdgeInsets.all(16),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }
        setDialogState(() {
          selectedBytes = file.bytes;
          selectedFileName = file.name;
          selectedExtension = file.extension ?? file.name.split('.').last;
        });
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'File picker failed: $error',
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              backgroundColor: const Color(0xFFDC2626),
              duration: const Duration(seconds: 4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              margin: const EdgeInsets.all(16),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Upload question bank'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedSubjectId,
                    decoration: const InputDecoration(labelText: 'Category / Subject'),
                    items: [
                      ...subjects.map(
                        (subject) => DropdownMenuItem<String>(
                          value: subject.id,
                          child: Text(subject.title),
                        ),
                      ),
                      const DropdownMenuItem<String>(
                        value: 'custom',
                        child: Text('Custom category'),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        selectedSubjectId = value ?? 'custom';
                        if (selectedSubjectId == 'custom') {
                          selectedSubjectLabel = categoryController.text.trim().isEmpty ? 'General' : categoryController.text.trim();
                        } else {
                          final subject = subjects.firstWhere((item) => item.id == selectedSubjectId);
                          selectedSubjectLabel = subject.title;
                          categoryController.text = subject.title;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  if (selectedSubjectId == 'custom' || subjects.isEmpty)
                    TextFormField(
                      controller: categoryController,
                      decoration: const InputDecoration(labelText: 'Custom category name'),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Enter a category' : null,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedSubjectLabel = value.trim().isEmpty ? 'General' : value.trim();
                        });
                      },
                    ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Bank title (e.g. Maths 2022)'),
                    validator: (value) => value == null || value.trim().isEmpty ? 'Enter a title' : null,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async => pickFile(setDialogState),
                      icon: const Icon(Icons.upload_file_rounded),
                      label: Text(selectedFileName == null ? 'Choose image or PDF' : 'Selected: $selectedFileName'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    selectedFileName == null ? 'No file selected yet.' : selectedFileName!,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (selectedBytes == null) {
                  await pickFile(setDialogState);
                  return;
                }
                if (!(formKey.currentState?.validate() ?? false)) return;
                Navigator.pop(dialogContext, true);
              },
              child: Text(selectedBytes == null ? 'Choose file' : 'Upload'),
            ),
          ],
        ),
      ),
    );
    if (result != true) return;

    if (selectedBytes == null || selectedFileName == null || selectedExtension == null) return;

    print('[UPLOAD_SCREEN] Dialog closed, starting upload...');
    print('[UPLOAD_SCREEN] File: $selectedFileName, Size: ${selectedBytes!.length} bytes');

    // Show loading dialog while uploading
    if (!context.mounted) return;
    
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (loadingContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Uploading...'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('Uploading $selectedFileName'),
              const SizedBox(height: 8),
              Text(
                'to $selectedSubjectLabel',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Text(
                'This may take a moment...',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[400],
                    ),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      print('[UPLOAD_SCREEN] Calling uploadClanResourceFile...');
      
      await context.read<AppState>().uploadClanResourceFile(
            clanId: clan.id,
            title: titleController.text.trim(),
            subjectId: selectedSubjectId,
            subjectLabel: selectedSubjectLabel,
            bytes: selectedBytes!,
            fileName: selectedFileName!,
            extension: selectedExtension!,
          );

      print('[UPLOAD_SCREEN] Upload completed successfully');

      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        print('[UPLOAD_SCREEN] Loading dialog closed');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Uploaded "$selectedFileName" to $selectedSubjectLabel',
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFF059669),
            duration: const Duration(seconds: 4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            margin: const EdgeInsets.all(16),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error) {
      print('[UPLOAD_SCREEN] Upload failed with error: $error');
      print('[UPLOAD_SCREEN] Error type: ${error.runtimeType}');
      
      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        print('[UPLOAD_SCREEN] Loading dialog closed due to error');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $error'),
            backgroundColor: Colors.red[700],
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Dismiss',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    }
  }

  Future<void> _openResourceImage(BuildContext context, ClanResource resource) async {
    if (resource.isPdf) {
      final uri = Uri.parse(resource.imageUrl);
      await launchUrl(uri, mode: LaunchMode.platformDefault);
      return;
    }

    if (resource.imageUrl.isEmpty) return;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.black,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      resource.title,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SmallBadge(label: resource.subjectLabel, color: const Color(0xFF22D3EE)),
                    _SmallBadge(label: resource.isPdf ? 'PDF' : 'Image', color: const Color(0xFFF97316)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            AspectRatio(
              aspectRatio: 3 / 4,
              child: InteractiveViewer(
                child: Image.network(resource.imageUrl, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createChallenge(BuildContext context, ClanInfo clan) async {
    final titleController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final state = context.read<AppState>();
    final subjects = state.subjects;
    SubjectProgress? selectedSubject = subjects.isNotEmpty ? subjects.first : null;
    QuizLevel? selectedLevel = selectedSubject == null ? null : state.levelsFor(selectedSubject.id).first;
    int questionCount = 5;
    int? timeLimitMinutes = 60;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New challenge', style: TextStyle(color: Colors.white)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Challenge title'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter a title' : null,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<SubjectProgress>(
                  value: selectedSubject,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  items: subjects
                      .map((subject) => DropdownMenuItem(value: subject, child: Text(subject.title)))
                      .toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedSubject = value;
                      final levels = value == null ? <QuizLevel>[] : state.levelsFor(value.id);
                      selectedLevel = levels.isNotEmpty ? levels.first : null;
                    });
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<QuizLevel>(
                  value: selectedLevel,
                  decoration: const InputDecoration(labelText: 'Level'),
                  items: (selectedSubject == null ? <QuizLevel>[] : state.levelsFor(selectedSubject!.id))
                      .map((level) => DropdownMenuItem(value: level, child: Text('${level.title} • ${level.topic}')))
                      .toList(),
                  onChanged: (value) => setDialogState(() => selectedLevel = value),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: questionCount,
                  decoration: const InputDecoration(labelText: 'Question count'),
                  items: const [5, 8, 10, 12]
                      .map((count) => DropdownMenuItem(value: count, child: Text('$count questions')))
                      .toList(),
                  onChanged: (value) => setDialogState(() => questionCount = value ?? 5),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int?>(
                  value: timeLimitMinutes,
                  decoration: const InputDecoration(labelText: 'Time limit'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('No time limit')),
                    DropdownMenuItem(value: 5, child: Text('5 minutes')),
                    DropdownMenuItem(value: 10, child: Text('10 minutes')),
                    DropdownMenuItem(value: 15, child: Text('15 minutes')),
                    DropdownMenuItem(value: 20, child: Text('20 minutes')),
                    DropdownMenuItem(value: 30, child: Text('30 minutes')),
                    DropdownMenuItem(value: 45, child: Text('45 minutes')),
                    DropdownMenuItem(value: 60, child: Text('60 minutes')),
                  ],
                  onChanged: (value) => setDialogState(() => timeLimitMinutes = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: Colors.white)),
            ),
            ElevatedButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                if (selectedSubject == null || selectedLevel == null) return;
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22D3EE),
                foregroundColor: Colors.white,
              ),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (result != true || selectedSubject == null || selectedLevel == null) return;
    
    try {
      await state.createChallenge(
        clanId: clan.id,
        title: titleController.text.trim(),
        subjectId: selectedSubject!.id,
        topicId: selectedLevel!.topic,
        levelId: selectedLevel!.id,
        questionCount: questionCount,
        timeLimitMinutes: timeLimitMinutes,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Challenge created!'), duration: Duration(seconds: 2)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), duration: const Duration(seconds: 3)),
        );
      }
    }
  }

  Future<void> _leaveClan(BuildContext context, ClanInfo clan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave clan?'),
        content: Text('Are you sure you want to leave "${clan.name}"? You can rejoin later with a new invite code.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Leave clan'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await context.read<AppState>().leaveClan(clan.id);
  }

  Future<void> _discardClan(BuildContext context, ClanInfo clan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard clan?'),
        content: Text('This will permanently remove "${clan.name}" and all its challenges and results for everyone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await context.read<AppState>().discardClan(clan.id);
  }

  Widget _heroStat(BuildContext context, String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white.withOpacity(0.9), size: 24),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label, 
                  style: const TextStyle(
                    color: Color(0xFFB9C2EE),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  )
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  )
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}

class _SmallBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _SmallBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

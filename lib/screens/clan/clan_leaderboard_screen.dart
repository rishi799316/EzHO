import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_models.dart';
import '../../providers/app_state.dart';
import '../../widgets/glass_card.dart';

class ClanLeaderboardScreen extends StatelessWidget {
  final String clanId;
  final String clanName;

  const ClanLeaderboardScreen({super.key, required this.clanId, required this.clanName});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Leaderboard · $clanName'),
        backgroundColor: const Color(0xFF070B18),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF070B18), Color(0xFF0B1220), Color(0xFF1A1230)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            StreamBuilder<List<LeaderboardEntry>>(
              stream: state.leaderboardForClan(clanId),
              builder: (context, snapshot) {
                final players = snapshot.data ?? [];
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
                }
                if (players.isEmpty) {
                  return GlassCard(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF111827), Color(0xFF4F46E5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Clan leaderboard', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text('No members with XP yet. Once students play quizzes, they will appear here.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.84))),
                      ],
                    ),
                  );
                }

                return Column(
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
                          Text('Clan leaderboard', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text('Ranked by XP for $clanName.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.84))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...players.asMap().entries.map((entry) {
                      final index = entry.key;
                      final player = entry.value;
                      final me = state.user;
                      final isMe = me != null && player.name == me.name;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _LeaderboardTile(rank: index + 1, player: player, isMe: isMe),
                      );
                    }),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  final int rank;
  final LeaderboardEntry player;
  final bool isMe;

  const _LeaderboardTile({required this.rank, required this.player, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: player.color.withOpacity(0.16),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(color: player.color, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(player.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(player.school, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: 140,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (player.trophies > 0) ...[
                      const Icon(Icons.emoji_events_rounded, size: 20, color: Color(0xFFFDB022)),
                      const SizedBox(width: 4),
                      Text('${player.trophies}', style: const TextStyle(color: Color(0xFFFDB022), fontWeight: FontWeight.w800, fontSize: 12)),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text('${player.xp} XP', style: TextStyle(color: player.color, fontWeight: FontWeight.w800, fontSize: 12), textAlign: TextAlign.end),
                    ),
                  ],
                ),
              ),
              if (isMe)
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text('You', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w700)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

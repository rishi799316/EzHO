import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_models.dart';
import '../../providers/app_state.dart';
import '../../widgets/glass_card.dart';

class ClanChallengeSummaryScreen extends StatelessWidget {
  final String clanId;
  final ClanChallenge challenge;
  final bool isTeacher;

  const ClanChallengeSummaryScreen({
    super.key,
    required this.clanId,
    required this.challenge,
    required this.isTeacher,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return StreamBuilder<ClanChallenge?>(
      stream: state.challengeForClan(clanId: clanId, challengeId: challenge.id),
      builder: (context, challengeSnapshot) {
        final liveChallenge = challengeSnapshot.data ?? challenge;
        final participantIds = liveChallenge.participantIds;
        final participantCount = liveChallenge.participantCount;
        final currentUserId = state.user?.uid;
        final hasJoined = currentUserId != null && participantIds.contains(currentUserId);
        final canPlay = hasJoined && liveChallenge.status == 'active';

        return Scaffold(
          appBar: AppBar(title: const Text('Challenge summary'), backgroundColor: const Color(0xFF070B18)),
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
                GlassCard(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF111827), Color(0xFF4F46E5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        liveChallenge.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${liveChallenge.subjectId} • ${liveChallenge.levelId} • ${liveChallenge.questionCount} questions',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.84)),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _StatusChip(label: 'ACTIVE', color: const Color(0xFF10B981)),
                          _StatusChip(label: '$participantCount ${participantCount == 1 ? 'player' : 'players'}', color: const Color(0xFF22D3EE)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (!isTeacher) ...[
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Challenge', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text(
                          hasJoined
                              ? 'You can play now!'
                              : 'Join this challenge to participate and compete with your clan.',
                        ),
                        const SizedBox(height: 12),
                        if (!hasJoined)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                try {
                                  await state.joinChallenge(clanId: clanId, challengeId: liveChallenge.id);
                                } catch (error) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.sports_esports_rounded),
                              label: const Text('Join challenge'),
                            ),
                          ),
                        if (canPlay)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                // Navigate to challenge quiz
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => _ChallengeBattleQuizScreen(
                                      clanId: clanId,
                                      challenge: liveChallenge,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.play_circle_rounded),
                              label: const Text('Play now'),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(
                  isTeacher ? 'Student leaderboard' : 'Leaderboard',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                StreamBuilder<List<ChallengeAttempt>>(
                  stream: state.attemptsForChallenge(clanId: clanId, challengeId: liveChallenge.id),
                  builder: (context, snapshot) {
                    final attempts = snapshot.data ?? [];
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (attempts.isEmpty) {
                      return Text(
                        isTeacher
                            ? 'No attempts yet. Students will appear here once they finish the challenge.'
                            : 'No attempts yet. Be the first to take the challenge!',
                      );
                    }
                    return Column(
                      children: attempts.asMap().entries.map((entry) {
                        final index = entry.key;
                        final attempt = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            child: Row(
                              children: [
                                Container(
                                  height: 44,
                                  width: 44,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF4338CA).withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '#${index + 1}',
                                      style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF4338CA)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(attempt.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 4),
                                      Text('Score ${attempt.score}/${attempt.total}', style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                if (attempt.completedAt != null)
                                  Text(
                                    _formatTime(attempt.completedAt!),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  

  String _formatTime(DateTime value) {
    final hours = value.hour.toString().padLeft(2, '0');
    final minutes = value.minute.toString().padLeft(2, '0');
    return '$hours:$minutes';
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12),
      ),
    );
  }
}

class _ChallengeBattleQuizScreen extends StatefulWidget {
  final String clanId;
  final ClanChallenge challenge;

  const _ChallengeBattleQuizScreen({
    required this.clanId,
    required this.challenge,
  });

  @override
  State<_ChallengeBattleQuizScreen> createState() => _ChallengeBattleQuizScreenState();
}

class _ChallengeBattleQuizScreenState extends State<_ChallengeBattleQuizScreen> {
  late List<QuestionItem> questions = [];
  int currentQuestionIndex = 0;
  late Map<int, int> answers;
  bool isLoading = true;
  String? errorMessage;
  Timer? _timer;
  int _secondsRemaining = 0;
  bool _timeExpired = false;

  @override
  void initState() {
    super.initState();
    answers = {};
    _loadQuestions();
    _startTimer();
  }

  void _startTimer() {
    final timeLimit = widget.challenge.timeLimitMinutes;
    if (timeLimit != null && timeLimit > 0) {
      _secondsRemaining = timeLimit * 60;
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          if (_secondsRemaining > 0) {
            _secondsRemaining--;
          } else {
            _timeExpired = true;
            _timer?.cancel();
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    try {
      final state = context.read<AppState>();
      print('[CHALLENGE_QUIZ] Loading questions: ${widget.challenge.selectedQuestionIds}');
      
      // Fetch all questions from the subject/level/topic
      final allQuestions = await state.getRepository().questionsFor(
        subjectId: widget.challenge.subjectId,
        levelId: widget.challenge.levelId,
        topicId: widget.challenge.topicId,
      );

      // Filter to only selected question IDs
      final selectedIds = widget.challenge.selectedQuestionIds ?? [];
      final selected = allQuestions
          .where((q) => selectedIds.contains(q.id))
          .toList();

      // If selectedQuestionIds is empty or not set, just use the first N questions
      final finalQuestions = selected.isNotEmpty
          ? selected
          : allQuestions.take(widget.challenge.questionCount).toList();

      setState(() {
        questions = finalQuestions;
        isLoading = false;
      });

      print('[CHALLENGE_QUIZ] Loaded ${questions.length} questions');
    } catch (e) {
      print('[CHALLENGE_QUIZ] Error loading questions: $e');
      setState(() {
        errorMessage = 'Failed to load questions: $e';
        isLoading = false;
      });
    }
  }

  void _selectAnswer(int optionIndex) {
    setState(() {
      answers[currentQuestionIndex] = optionIndex;
    });
  }

  void _nextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
      });
    }
  }

  void _previousQuestion() {
    if (currentQuestionIndex > 0) {
      setState(() {
        currentQuestionIndex--;
      });
    }
  }

  Future<void> _submitQuiz() async {
    if (_timeExpired) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Time expired! Quiz submission not allowed.'),
          backgroundColor: Colors.red[700],
        ),
      );
      return;
    }

    try {
      final state = context.read<AppState>();
      int correctCount = 0;

      for (int i = 0; i < questions.length; i++) {
        if (answers[i] == questions[i].answerIndex) {
          correctCount++;
        }
      }

      print('[CHALLENGE_QUIZ] Submitting: $correctCount/${questions.length} correct');

      await state.submitChallengeAttempt(
        clanId: widget.clanId,
        challengeId: widget.challenge.id,
        score: correctCount,
        total: questions.length,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Quiz complete! Score: $correctCount/${questions.length}'),
            backgroundColor: Colors.green[700],
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting quiz: $e'),
            backgroundColor: Colors.red[700],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Challenge battle'), backgroundColor: const Color(0xFF070B18)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null || questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Challenge battle'), backgroundColor: const Color(0xFF070B18)),
        body: Center(
          child: Text(errorMessage ?? 'No questions available'),
        ),
      );
    }

    final currentQuestion = questions[currentQuestionIndex];
    final isAnswered = answers.containsKey(currentQuestionIndex);
    final selectedAnswer = answers[currentQuestionIndex];
    final isLastQuestion = currentQuestionIndex == questions.length - 1;

    String _formatTime(int seconds) {
      final minutes = seconds ~/ 60;
      final secs = seconds % 60;
      return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }

    Color _getTimerColor() {
      if (_timeExpired) return Colors.red;
      if (_secondsRemaining < 60) return Colors.orange;
      return Colors.white;
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${widget.challenge.title} - Q${currentQuestionIndex + 1}/${questions.length}'),
            if (widget.challenge.timeLimitMinutes != null && widget.challenge.timeLimitMinutes! > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: _getTimerColor().withOpacity(0.2),
                  border: Border.all(color: _getTimerColor()),
                ),
                child: Row(
                  children: [
                    Icon(Icons.timer, size: 18, color: _getTimerColor()),
                    const SizedBox(width: 6),
                    Text(
                      _formatTime(_secondsRemaining),
                      style: TextStyle(
                        color: _getTimerColor(),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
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
            LinearProgressIndicator(
              value: (currentQuestionIndex + 1) / questions.length,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.14),
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
            ),
            const SizedBox(height: 20),
            // Question
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white.withOpacity(0.06),
              ),
              child: Text(
                currentQuestion.prompt,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(height: 24),
            // Options
            ...currentQuestion.options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              final isSelected = selectedAnswer == index;
              final isCorrect = index == currentQuestion.answerIndex;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => _selectAnswer(index),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: isSelected
                          ? (isCorrect ? Colors.green[400]?.withOpacity(0.2) : Colors.red[400]?.withOpacity(0.2))
                          : Colors.white.withOpacity(0.06),
                      border: Border.all(
                        color: isSelected
                            ? (isCorrect ? Colors.green[400]! : Colors.red[400]!)
                            : Colors.white.withOpacity(0.1),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withOpacity(0.5)),
                          ),
                          child: isSelected
                              ? Center(
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isCorrect ? Colors.green[400] : Colors.red[400],
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            option,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.white.withOpacity(0.7),
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 24),
            // Navigation buttons
            Row(
              children: [
                if (currentQuestionIndex > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _previousQuestion,
                      child: const Text('Previous'),
                    ),
                  ),
                if (currentQuestionIndex > 0) const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLastQuestion && isAnswered ? _submitQuiz : (isLastQuestion ? null : _nextQuestion),
                    child: Text(isLastQuestion ? 'Submit quiz' : 'Next'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

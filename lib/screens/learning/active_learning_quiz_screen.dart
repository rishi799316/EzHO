import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_models.dart';
import '../../providers/app_state.dart';
import '../../services/ai_feedback_service.dart';
import '../../widgets/glass_card.dart';

class ActiveLearningQuizScreen extends StatefulWidget {
  final SubjectProgress subject;
  final QuizLevel level;

  const ActiveLearningQuizScreen({super.key, required this.subject, required this.level});

  @override
  State<ActiveLearningQuizScreen> createState() => _ActiveLearningQuizScreenState();
}

class _ActiveLearningQuizScreenState extends State<ActiveLearningQuizScreen> {
  int _currentQuestionIndex = 0;
  int? _selectedIndex;
  bool _showFeedback = false;
  bool _isCorrect = false;
  bool _isGeneratingFeedback = false;
  int _correctAnswers = 0;
  List<QuestionItem> _questions = [];
  String? _dynamicFeedback;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final questions = await context.read<AppState>().questionsFor(
            subjectId: widget.subject.id,
            levelId: widget.level.id,
            topicId: widget.level.topic,
          );
      if (!mounted) return;
      setState(() => _questions = questions);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _selectAnswer(int index) async {
    if (_showFeedback) return;
    final question = _questions[_currentQuestionIndex];
    final isCorrect = index == question.answerIndex;

    setState(() {
      _selectedIndex = index;
      _showFeedback = true;
      _isCorrect = isCorrect;
      _dynamicFeedback = null;
      _isGeneratingFeedback = true;
      if (_isCorrect) {
        _correctAnswers += 1;
      }
    });

    print('[QUIZ] Requesting AI feedback for: "${question.prompt}"');
    print('[QUIZ] Selected answer: "${question.options[index]}"');
    print('[QUIZ] Correct answer: "${question.options[question.answerIndex]}"');

    final feedback = await AiFeedbackService.generateMcqFeedback(
      questionId: question.id,
      question: question.prompt,
      options: question.options,
      selectedIndex: index,
      correctIndex: question.answerIndex,
      isCorrect: isCorrect,
      topic: question.topic,
    );

    if (!mounted) return;
    print('[QUIZ] Received feedback: ${feedback?.substring(0, 100)}...');
    setState(() {
      _dynamicFeedback = feedback;
      _isGeneratingFeedback = false;
    });
  }

  Future<void> _nextStep() async {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedIndex = null;
        _showFeedback = false;
        _dynamicFeedback = null;
        _isGeneratingFeedback = false;
      });
      return;
    }

    final selectedQuestion = _questions[_currentQuestionIndex];
    final result = context.read<AppState>().completeQuiz(
          subjectId: widget.subject.id,
          levelId: widget.level.id,
          correctAnswers: _correctAnswers,
          totalQuestions: _questions.length,
        );

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Level complete'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_rounded, size: 48, color: Color(0xFF10B981)),
            const SizedBox(height: 12),
            Text(
              'You earned ${result.xpEarned} XP',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              _summaryText(result.accuracy),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Focus topic: ${selectedQuestion.topic}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  String _summaryText(double accuracy) {
    if (accuracy >= AppState.passAccuracy) {
      return 'Great work. You unlocked the next node.';
    }
    return 'You need 90%+ to unlock the next node. Try again to improve your score.';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadError != null) {
      return Scaffold(
        body: Center(child: Text(_loadError!)),
      );
    }
    if (_questions.isEmpty) {
      return const Scaffold(body: Center(child: Text('No questions available for this level yet.')));
    }

    final question = _questions[_currentQuestionIndex];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF070B18), Color(0xFF0B1120), Color(0xFF020617)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              GlassCard(
                gradient: LinearGradient(
                  colors: [widget.subject.color.withOpacity(0.95), widget.subject.color.withOpacity(0.75)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                child: Row(
                  children: [
                    Container(
                      height: 54,
                      width: 54,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(widget.subject.icon, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.subject.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text('${widget.level.title} > ${widget.level.topic}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.88))),
                        ],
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Question ${_currentQuestionIndex + 1} of ${_questions.length}', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                        Text('+${widget.level.xpReward} XP', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: widget.subject.color)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: (_currentQuestionIndex + 1) / _questions.length,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(999),
                      color: widget.subject.color,
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10172A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF23304D)),
                      ),
                      child: Text(
                        question.prompt,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ...List.generate(question.options.length, (index) {
                      final isSelected = _selectedIndex == index;
                      final isAnswer = question.answerIndex == index;
                      final showState = _showFeedback && (isSelected || isAnswer);
                      final borderColor = showState
                          ? (isAnswer ? const Color(0xFF10B981) : const Color(0xFFEF4444))
                          : const Color(0xFF1E293B);
                      final fillColor = showState
                          ? (isAnswer ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2))
                          : const Color(0xFF020617);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _selectAnswer(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: fillColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: borderColor, width: 1.2),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: 32,
                                  width: 32,
                                  decoration: BoxDecoration(
                                    color: isSelected ? widget.subject.color : const Color(0xFF1E293B),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : const Color(0xFFE2E8F0),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    question.options[index],
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: showState
                                              ? (isAnswer ? const Color(0xFF15803D) : const Color(0xFF7F1D1D))
                                              : const Color(0xFFE5E7EB),
                                        ),
                                  ),
                                ),
                                if (showState)
                                  Icon(
                                    isAnswer ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                    color: isAnswer ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _showFeedback
                          ? Container(
                              key: const ValueKey('feedback'),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _isCorrect ? const Color(0xFF14532D) : const Color(0xFF7F1D1D),
                                  width: 1.2,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        height: 34,
                                        width: 34,
                                        decoration: BoxDecoration(
                                          color: _isCorrect ? const Color(0xFF14532D) : const Color(0xFF7F1D1D),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Icon(
                                          _isCorrect ? Icons.auto_awesome_rounded : Icons.psychology_alt_rounded,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'AI Tutor Feedback',
                                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                color: Colors.white,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: _isCorrect
                                            ? const Color(0xFF14532D).withOpacity(0.35)
                                            : const Color(0xFF7F1D1D).withOpacity(0.35),
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: _isCorrect ? const Color(0xFF22C55E) : const Color(0xFFF87171),
                                        ),
                                      ),
                                      child: Text(
                                        _isCorrect ? 'Correct' : 'Needs review',
                                        style: TextStyle(
                                          color: _isCorrect ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5),
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  if (_isGeneratingFeedback)
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF111827),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: Colors.white.withOpacity(0.08)),
                                      ),
                                      child: Row(
                                        children: [
                                          const SizedBox(
                                            height: 16,
                                            width: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF60A5FA)),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              'Generating personalized explanation...',
                                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                    color: const Color(0xFFE5E7EB),
                                                  ),
                                              softWrap: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF111827),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: Colors.white.withOpacity(0.08)),
                                      ),
                                      child: Text(
                                        _dynamicFeedback ?? question.explanation,
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              color: const Color(0xFFE5E7EB),
                                              height: 1.45,
                                            ),
                                      ),
                                    ),
                                  if (!AiFeedbackService.isConfigured)
                                    const SizedBox.shrink(),
                                  const SizedBox(height: 8),
                                  Text(
                                    _isCorrect
                                        ? 'Nice work. Keep this pattern in mind for similar questions.'
                                        : 'Try focusing on keywords in the question stem before selecting an option.',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: const Color(0xFF94A3B8),
                                        ),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _showFeedback ? _nextStep : null,
                        child: Text(_currentQuestionIndex == _questions.length - 1 ? 'Finish level' : 'Next question'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

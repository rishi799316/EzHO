import '../models/app_models.dart';

abstract class LearningRepository {
  List<SubjectProgress> subjectsFor(StudentClass studentClass);
  List<QuizLevel> levelsFor(String subjectId);
  Future<List<QuestionItem>> questionsFor({required String subjectId, required String levelId, required String topicId});
  List<BadgeItem> badgesFor(AppUser user);
  List<LeaderboardEntry> leaderboard();
  List<ChallengeCard> challenges();
}

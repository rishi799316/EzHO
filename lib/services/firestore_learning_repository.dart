import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_models.dart';
import 'learning_repository.dart';

class FirestoreLearningRepository implements LearningRepository {
  FirestoreLearningRepository({
    required LearningRepository fallback,
    FirebaseFirestore? db,
  })  : _fallback = fallback,
        _db = db ?? FirebaseFirestore.instance;

  final LearningRepository _fallback;
  final FirebaseFirestore _db;

  @override
  List<SubjectProgress> subjectsFor(StudentClass studentClass) {
    return _fallback.subjectsFor(studentClass);
  }

  @override
  List<QuizLevel> levelsFor(String subjectId) {
    return _fallback.levelsFor(subjectId);
  }

  @override
  Future<List<QuestionItem>> questionsFor({required String subjectId, required String levelId, required String topicId}) async {
    try {
      print('[FIRESTORE_REPO] Querying questions: subjectId=$subjectId, levelId=$levelId, topicId=$topicId');
      
      final snapshot = await _db
          .collection('subjects')
          .doc(subjectId)
          .collection('topics')
          .doc(topicId)
          .collection('levels')
          .doc(levelId)
          .collection('questions')
          .orderBy('difficulty')
          .get();

      print('[FIRESTORE_REPO] Found ${snapshot.docs.length} questions in Firestore');
      
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) => _mapQuestion(doc, subjectId, levelId)).toList();
      }

      // Fallback to mock data if Firestore is empty
      print('[FIRESTORE_REPO] No Firestore questions found, using fallback mock data');
      return _fallback.questionsFor(subjectId: subjectId, levelId: levelId, topicId: topicId);
    } catch (e) {
      print('[FIRESTORE_REPO] Error querying Firestore: $e, falling back to mock data');
      return _fallback.questionsFor(subjectId: subjectId, levelId: levelId, topicId: topicId);
    }
  }

  @override
  List<BadgeItem> badgesFor(AppUser user) {
    return _fallback.badgesFor(user);
  }

  @override
  List<LeaderboardEntry> leaderboard() {
    return _fallback.leaderboard();
  }

  @override
  List<ChallengeCard> challenges() {
    return _fallback.challenges();
  }

  QuestionItem _mapQuestion(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    String subjectId,
    String levelId,
  ) {
    final data = doc.data();
    final options = (data['options'] as List?)?.map((item) => item.toString()).toList() ?? <String>[];
    return QuestionItem(
      id: doc.id,
      subjectId: subjectId,
      levelId: levelId,
      topic: (data['topic'] as String?) ?? 'Topic',
      difficulty: (data['difficulty'] as num?)?.toInt() ?? 1,
      prompt: (data['prompt'] as String?) ?? '',
      options: options,
      answerIndex: (data['answerIndex'] as num?)?.toInt() ?? 0,
      explanation: (data['explanation'] as String?) ?? '',
    );
  }
}

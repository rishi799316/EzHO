import 'package:flutter/material.dart';

enum StudentClass { see, class11, class12 }

extension StudentClassX on StudentClass {
  String get label {
    switch (this) {
      case StudentClass.see:
        return 'Class 8';
      case StudentClass.class11:
        return 'Class 11';
      case StudentClass.class12:
        return 'Class 12';
    }
  }

  String get shortLabel {
    switch (this) {
      case StudentClass.see:
        return '8';
      case StudentClass.class11:
        return '11';
      case StudentClass.class12:
        return '12';
    }
  }
}

class AppUser {
  final String uid;
  final String name;
  final StudentClass studentClass;
  final List<String> subjects;
  final int xp;
  final int streak;
  final int level;
  final List<String> weakTopics;
  final List<String> badges;
  final String provider;

  const AppUser({
    required this.uid,
    required this.name,
    required this.studentClass,
    required this.subjects,
    required this.xp,
    required this.streak,
    required this.level,
    required this.weakTopics,
    required this.badges,
    required this.provider,
  });

  AppUser copyWith({
    String? uid,
    String? name,
    StudentClass? studentClass,
    List<String>? subjects,
    int? xp,
    int? streak,
    int? level,
    List<String>? weakTopics,
    List<String>? badges,
    String? provider,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      studentClass: studentClass ?? this.studentClass,
      subjects: subjects ?? this.subjects,
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
      level: level ?? this.level,
      weakTopics: weakTopics ?? this.weakTopics,
      badges: badges ?? this.badges,
      provider: provider ?? this.provider,
    );
  }

  double get xpProgress => (xp % 1000) / 1000.0;
}

class SubjectProgress {
  final String id;
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final double accuracy;
  final int completedLevels;
  final int totalLevels;
  final List<String> focusTopics;

  const SubjectProgress({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.accuracy,
    required this.completedLevels,
    required this.totalLevels,
    required this.focusTopics,
  });

  double get progress => completedLevels / totalLevels;
}

class QuizLevel {
  final String id;
  final String title;
  final String topic;
  final int difficulty;
  final int xpReward;
  final bool unlocked;
  final bool completed;

  const QuizLevel({
    required this.id,
    required this.title,
    required this.topic,
    required this.difficulty,
    required this.xpReward,
    required this.unlocked,
    required this.completed,
  });

  QuizLevel copyWith({
    String? id,
    String? title,
    String? topic,
    int? difficulty,
    int? xpReward,
    bool? unlocked,
    bool? completed,
  }) {
    return QuizLevel(
      id: id ?? this.id,
      title: title ?? this.title,
      topic: topic ?? this.topic,
      difficulty: difficulty ?? this.difficulty,
      xpReward: xpReward ?? this.xpReward,
      unlocked: unlocked ?? this.unlocked,
      completed: completed ?? this.completed,
    );
  }
}

class QuestionItem {
  final String id;
  final String subjectId;
  final String levelId;
  final String topic;
  final int difficulty;
  final String prompt;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  const QuestionItem({
    required this.id,
    required this.subjectId,
    required this.levelId,
    required this.topic,
    required this.difficulty,
    required this.prompt,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });
}

class BadgeItem {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const BadgeItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class LeaderboardEntry {
  final String name;
  final String school;
  final int xp;
  final int trophies;
  final String rankLabel;
  final Color color;

  const LeaderboardEntry({
    required this.name,
    required this.school,
    required this.xp,
    required this.trophies,
    required this.rankLabel,
    required this.color,
  });
}

class ChallengeCard {
  final String title;
  final String description;
  final int rewardXp;
  final double progress;
  final IconData icon;
  final Color color;

  const ChallengeCard({
    required this.title,
    required this.description,
    required this.rewardXp,
    required this.progress,
    required this.icon,
    required this.color,
  });
}

class QuizResult {
  final int correctAnswers;
  final int totalQuestions;
  final int xpEarned;
  final String weakTopic;
  final String strongTopic;

  const QuizResult({
    required this.correctAnswers,
    required this.totalQuestions,
    required this.xpEarned,
    required this.weakTopic,
    required this.strongTopic,
  });

  double get accuracy => totalQuestions == 0 ? 0 : correctAnswers / totalQuestions;
}

class ClanInfo {
  final String id;
  final String name;
  final String code;
  final String classLabel;
  final String createdBy;
  final List<String> teacherIds;
  final List<String> memberIds;

  const ClanInfo({
    required this.id,
    required this.name,
    required this.code,
    required this.classLabel,
    required this.createdBy,
    required this.teacherIds,
    required this.memberIds,
  });
}

class ClanChallenge {
  final String id;
  final String clanId;
  final String title;
  final String subjectId;
  final String topicId;
  final String levelId;
  final int questionCount;
  final String createdBy;
  final String status;
  final int requiredPlayers;
  final int? timeLimitMinutes;
  final List<String> participantIds;
  final List<String>? selectedQuestionIds;
  final DateTime? createdAt;

  const ClanChallenge({
    required this.id,
    required this.clanId,
    required this.title,
    required this.subjectId,
    required this.topicId,
    required this.levelId,
    required this.questionCount,
    required this.createdBy,
    required this.status,
    required this.requiredPlayers,
    this.timeLimitMinutes,
    required this.participantIds,
    this.selectedQuestionIds,
    required this.createdAt,
  });

  int get participantCount => participantIds.length;
}

class ClanResource {
  final String id;
  final String clanId;
  final String title;
  final String subjectId;
  final String subjectLabel;
  final String imageUrl;
  final String fileName;
  final String resourceType;
  final String storagePath;
  final int createdAtMs;
  final String uploadedBy;
  final DateTime? createdAt;

  const ClanResource({
    required this.id,
    required this.clanId,
    required this.title,
    required this.subjectId,
    required this.subjectLabel,
    required this.imageUrl,
    required this.fileName,
    required this.resourceType,
    required this.storagePath,
    required this.createdAtMs,
    required this.uploadedBy,
    required this.createdAt,
  });

  bool get isPdf => resourceType == 'pdf';
  bool get isImage => resourceType == 'image';
}

class ChallengeAttempt {
  final String userId;
  final String name;
  final int score;
  final int total;
  final DateTime? completedAt;

  const ChallengeAttempt({
    required this.userId,
    required this.name,
    required this.score,
    required this.total,
    required this.completedAt,
  });
}

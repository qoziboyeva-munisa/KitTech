import 'package:flutter/material.dart';

class BadgeDefinition {
  final String id;
  final String titleKey;
  final String descKey;
  final IconData icon;
  final Color color;
  final bool Function(ProgressSummary) condition;

  const BadgeDefinition({
    required this.id,
    required this.titleKey,
    required this.descKey,
    required this.icon,
    required this.color,
    required this.condition,
  });
}

class LeaderboardEntry {
  final String userName;
  final int totalPoints;
  final int level;
  final int avatarIndex;

  const LeaderboardEntry({
    required this.userName,
    required this.totalPoints,
    required this.level,
    required this.avatarIndex,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      LeaderboardEntry(
        userName: json['userName'] as String,
        totalPoints: json['totalPoints'] as int,
        level: json['level'] as int,
        avatarIndex: json['avatarIndex'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'userName': userName,
        'totalPoints': totalPoints,
        'level': level,
        'avatarIndex': avatarIndex,
      };
}

class ProgressSummary {
  final int totalPoints;
  final int currentLevel;
  final double levelProgress;
  final int pointsToNextLevel;
  final int completedLessons;
  final int totalLessons;
  final int passedExercises;
  final int completedQuizzes;
  final bool hasPerfectQuiz;
  final Set<String> earnedBadgeIds;
  final List<dynamic> recentQuizResults; // List<QuizResult>

  const ProgressSummary({
    required this.totalPoints,
    required this.currentLevel,
    required this.levelProgress,
    required this.pointsToNextLevel,
    required this.completedLessons,
    required this.totalLessons,
    required this.passedExercises,
    required this.completedQuizzes,
    required this.hasPerfectQuiz,
    required this.earnedBadgeIds,
    required this.recentQuizResults,
  });
}

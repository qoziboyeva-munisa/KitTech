import 'package:boilerplate/core/services/progress_sync_service.dart';
import 'package:boilerplate/features/gamification/data/models/gamification_models.dart';
import 'package:boilerplate/features/home/data/datasources/database_service.dart';
import 'package:boilerplate/features/quiz/data/models/quiz_models.dart';
import 'package:flutter/material.dart';

class GamificationService {
  static final GamificationService _instance = GamificationService._internal();
  factory GamificationService() => _instance;
  GamificationService._internal();

  final DatabaseService _db = DatabaseService();

  static const List<int> _thresholds = [0, 100, 250, 500, 800];

  int computeLevel(int pts) {
    for (int i = _thresholds.length - 1; i >= 0; i--) {
      if (pts >= _thresholds[i]) return i + 1;
    }
    return 1;
  }

  int pointsToNextLevel(int pts) {
    final level = computeLevel(pts);
    if (level >= _thresholds.length) return 0;
    return _thresholds[level] - pts;
  }

  double levelProgress(int pts) {
    final level = computeLevel(pts);
    if (level >= _thresholds.length) return 1.0;
    final start = _thresholds[level - 1];
    final end = _thresholds[level];
    return ((pts - start) / (end - start)).clamp(0.0, 1.0);
  }

  Future<int> getTotalPoints() => _db.getTotalPoints();

  Future<int> addPoints(int pts) async {
    final current = await _db.getTotalPoints();
    final newTotal = current + pts;
    await _db.upsertUserPoints(newTotal, computeLevel(newTotal));
    ProgressSyncService.saveToCloud();
    return newTotal;
  }

  /// Award 10 pts for lesson. Call only when lesson was NOT previously completed.
  Future<void> awardLessonPoints() async {
    await addPoints(10);
  }

  Future<void> awardExercisePoints(int exerciseId) async {
    final already = await _db.hasPassedExercise(exerciseId);
    if (!already) await addPoints(5);
  }

  Future<void> awardQuizPoints(int correctCount, int totalQ) async {
    int pts = 0;
    if (totalQ > 0) {
      if (correctCount == totalQ) {
        pts = 20;
      } else if (correctCount >= 2) {
        pts = 15;
      } else if (correctCount >= 1) {
        pts = 10;
      }
    }
    if (pts > 0) await addPoints(pts);
  }

  Future<void> saveQuizResult(int lessonId, int score, int totalQ, int pointsEarned) =>
      _db.insertQuizResult(lessonId, score, totalQ, pointsEarned);

  Future<List<QuizResult>> getRecentQuizResults({int limit = 5}) =>
      _db.getRecentQuizResults(limit: limit);

  Future<bool> hasCompletedQuiz(int lessonId) => _db.hasCompletedQuiz(lessonId);

  Future<void> saveExerciseResult(int exerciseId, int lessonId, bool passed, int pts) =>
      _db.insertExerciseResult(exerciseId, lessonId, passed, pts);

  List<BadgeDefinition> getAllBadgeDefinitions() => [
        BadgeDefinition(id: 'first_lesson', titleKey: 'badge_first_lesson_title', descKey: 'badge_first_lesson_desc', icon: Icons.school_rounded, color: const Color(0xFF22c55e), condition: (s) => s.completedLessons >= 1),
        BadgeDefinition(id: 'lesson_streak_5', titleKey: 'badge_lesson_streak_5_title', descKey: 'badge_lesson_streak_5_desc', icon: Icons.local_fire_department_rounded, color: const Color(0xFFf97316), condition: (s) => s.completedLessons >= 5),
        BadgeDefinition(id: 'all_lessons', titleKey: 'badge_all_lessons_title', descKey: 'badge_all_lessons_desc', icon: Icons.workspace_premium_rounded, color: const Color(0xFFf59e0b), condition: (s) => s.completedLessons >= 12),
        BadgeDefinition(id: 'first_quiz', titleKey: 'badge_first_quiz_title', descKey: 'badge_first_quiz_desc', icon: Icons.quiz_rounded, color: const Color(0xFF2B7FFF), condition: (s) => s.completedQuizzes >= 1),
        BadgeDefinition(id: 'perfect_quiz', titleKey: 'badge_perfect_quiz_title', descKey: 'badge_perfect_quiz_desc', icon: Icons.stars_rounded, color: const Color(0xFFAD47FF), condition: (s) => s.hasPerfectQuiz),
        BadgeDefinition(id: 'first_exercise', titleKey: 'badge_first_exercise_title', descKey: 'badge_first_exercise_desc', icon: Icons.fitness_center_rounded, color: const Color(0xFF14b8a6), condition: (s) => s.passedExercises >= 1),
        BadgeDefinition(id: 'reach_level_3', titleKey: 'badge_reach_level_3_title', descKey: 'badge_reach_level_3_desc', icon: Icons.trending_up_rounded, color: const Color(0xFF6366f1), condition: (s) => s.currentLevel >= 3),
        BadgeDefinition(id: 'point_collector', titleKey: 'badge_point_collector_title', descKey: 'badge_point_collector_desc', icon: Icons.emoji_events_rounded, color: const Color(0xFFfbbf24), condition: (s) => s.totalPoints >= 200),
      ];

  Future<Set<String>> getEarnedBadgeIds() => _db.getEarnedBadgeIds();

  Future<List<BadgeDefinition>> checkAndAwardBadges() async {
    final summary = await getProgressSummary();
    final newlyEarned = <BadgeDefinition>[];
    for (final def in getAllBadgeDefinitions()) {
      if (!summary.earnedBadgeIds.contains(def.id) && def.condition(summary)) {
        await _db.insertEarnedBadge(def.id);
        newlyEarned.add(def);
      }
    }
    if (newlyEarned.isNotEmpty) ProgressSyncService.saveToCloud();
    return newlyEarned;
  }

  Future<ProgressSummary> getProgressSummary() async {
    final pts = await _db.getTotalPoints();
    final level = computeLevel(pts);
    return ProgressSummary(
      totalPoints: pts,
      currentLevel: level,
      levelProgress: levelProgress(pts),
      pointsToNextLevel: pointsToNextLevel(pts),
      completedLessons: await _db.getCompletedLessonsCount(),
      totalLessons: await _db.getTotalLessonsCount(),
      passedExercises: await _db.getPassedExercisesCount(),
      completedQuizzes: await _db.getCompletedQuizzesCount(),
      hasPerfectQuiz: await _db.hasPerfectQuiz(),
      earnedBadgeIds: await _db.getEarnedBadgeIds(),
      recentQuizResults: await _db.getRecentQuizResults(limit: 5),
    );
  }
}

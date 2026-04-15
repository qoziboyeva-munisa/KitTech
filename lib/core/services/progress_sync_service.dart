import 'package:boilerplate/core/services/supabase_service.dart';
import 'package:boilerplate/features/home/data/datasources/database_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Syncs gamification progress to/from Supabase user metadata.
/// No extra DB tables needed — stored as a compact JSON blob in auth metadata.
class ProgressSyncService {
  ProgressSyncService._();

  static final _db = DatabaseService();

  // ── Save local → cloud ────────────────────────────────────────────────────

  /// Call after any progress change (points, lesson complete, badge earned).
  static Future<void> saveToCloud() async {
    if (!SupabaseService.isSignedIn) return;
    try {
      final pts = await _db.getTotalPoints();
      final completedIds = await _db.getAllCompletedLessonIds();
      final badges = await _db.getEarnedBadgeIds();
      final quizCount = await _db.getCompletedQuizzesCount();
      final exerciseCount = await _db.getPassedExercisesCount();

      await SupabaseService.client.auth.updateUser(
        UserAttributes(
          data: {
            'progress': {
              'pts': pts,
              'lessons': completedIds.toList(),
              'badges': badges.toList(),
              'quizzes': quizCount,
              'exercises': exerciseCount,
            },
          },
        ),
      );
    } catch (_) {
      // Cloud save failure is non-fatal — local data stays intact.
    }
  }

  // ── Load cloud → local ────────────────────────────────────────────────────

  /// Call right after login and on app startup when already signed in.
  static Future<void> loadFromCloud() async {
    if (!SupabaseService.isSignedIn) return;
    try {
      // Refresh session to get the latest metadata from server.
      await SupabaseService.client.auth.refreshSession();
      final meta = SupabaseService.currentUser?.userMetadata;
      if (meta == null || meta['progress'] == null) return;

      final p = meta['progress'] as Map<String, dynamic>;

      final pts = (p['pts'] as num?)?.toInt() ?? 0;

      // Compute level from points (mirrors GamificationService thresholds)
      const thresholds = [0, 100, 250, 500, 800];
      int level = 1;
      for (int i = thresholds.length - 1; i >= 0; i--) {
        if (pts >= thresholds[i]) {
          level = i + 1;
          break;
        }
      }

      await _db.upsertUserPoints(pts, level);

      final lessons = (p['lessons'] as List?)?.cast<dynamic>() ?? [];
      for (final id in lessons) {
        await _db.markLessonAsCompleted((id as num).toInt());
      }

      final badges = (p['badges'] as List?)?.cast<String>() ?? [];
      for (final b in badges) {
        await _db.insertEarnedBadge(b);
      }
    } catch (_) {
      // Cloud load failure is non-fatal — local data (if any) stays.
    }
  }
}

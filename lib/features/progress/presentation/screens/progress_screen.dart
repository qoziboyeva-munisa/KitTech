import 'package:boilerplate/features/gamification/data/models/gamification_models.dart';
import 'package:boilerplate/features/gamification/data/services/gamification_service.dart';
import 'package:boilerplate/features/quiz/data/models/quiz_models.dart';
import 'package:boilerplate/features/settings/presentation/screens/settings_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  static const Color _bg = Color(0xFFF8F9FF);
  static const Color _textPrimary = Color(0xFF030213);
  static const Color _textMuted = Color(0xFF707081);
  static const Color _blue = Color(0xFF2B7FFF);
  static const Color _green = Color(0xFF22c55e);

  ProgressSummary? _summary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  Future<void> _load() async {
    final s = await GamificationService().getProgressSummary();
    if (mounted) setState(() { _summary = s; _loading = false; });
  }

  String _levelName(int level) {
    switch (level) {
      case 1: return tr('progress_level_1');
      case 2: return tr('progress_level_2');
      case 3: return tr('progress_level_3');
      case 4: return tr('progress_level_4');
      case 5: return tr('progress_level_5');
      default: return tr('progress_level_1');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: _blue))
            : _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    final s = _summary!;
    final badges = GamificationService().getAllBadgeDefinitions();

    return RefreshIndicator(
      onRefresh: _load,
      color: _blue,
      child: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 16.w, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr('progress_title'),
                            style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.bold, color: _textPrimary)),
                        Text(tr('progress_subtitle'),
                            style: TextStyle(fontSize: 14.sp, color: _textMuted)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.settings_rounded, color: _textMuted, size: 24.sp),
                    tooltip: tr('progress_settings_hint'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(child: SizedBox(height: 20.h)),

          // ── Level Card ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: _LevelCard(summary: s, levelName: _levelName(s.currentLevel)),
            ),
          ),

          SliverToBoxAdapter(child: SizedBox(height: 16.h)),

          // ── Stats Row ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                children: [
                  Expanded(child: _StatBox(value: '${s.completedLessons}/${s.totalLessons}', label: tr('progress_completed_lessons'), color: _blue, icon: Icons.menu_book_rounded)),
                  SizedBox(width: 10.w),
                  Expanded(child: _StatBox(value: '${s.passedExercises}', label: tr('progress_exercises_passed'), color: const Color(0xFF7B61FF), icon: Icons.extension_rounded)),
                  SizedBox(width: 10.w),
                  Expanded(child: _StatBox(value: '${s.completedQuizzes}', label: tr('progress_quizzes_done'), color: _green, icon: Icons.quiz_rounded)),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(child: SizedBox(height: 24.h)),

          // ── Badges ───────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(tr('progress_badges_title'),
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: _textPrimary)),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 12.h)),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 10.h,
                childAspectRatio: 1.4,
              ),
              delegate: SliverChildBuilderDelegate(
                (ctx, i) {
                  final badge = badges[i];
                  final isEarned = s.earnedBadgeIds.contains(badge.id);
                  return _BadgeCard(badge: badge, isEarned: isEarned);
                },
                childCount: badges.length,
              ),
            ),
          ),

          SliverToBoxAdapter(child: SizedBox(height: 24.h)),

          // ── Recent Quizzes ───────────────────────────────────────────────
          if (s.recentQuizResults.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Text(tr('progress_recent_quizzes'),
                    style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: _textPrimary)),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 12.h)),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) {
                  final r = s.recentQuizResults[i] as QuizResult;
                  return Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 10.h),
                    child: _QuizResultTile(result: r),
                  );
                },
                childCount: s.recentQuizResults.length,
              ),
            ),
          ],

          SliverToBoxAdapter(child: SizedBox(height: 32.h)),
        ],
      ),
    );
  }
}

// ─── Level Card ──────────────────────────────────────────────────────────────

class _LevelCard extends StatelessWidget {
  final ProgressSummary summary;
  final String levelName;
  const _LevelCard({required this.summary, required this.levelName});

  static const Color _blue = Color(0xFF2B7FFF);

  @override
  Widget build(BuildContext context) {
    final s = summary;
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2B7FFF), Color(0xFF7B61FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(color: _blue.withValues(alpha: 0.3), blurRadius: 16.r, offset: Offset(0, 6.h)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  tr('progress_level', namedArgs: {'n': s.currentLevel.toString()}),
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const Spacer(),
              Text(
                tr('progress_points', namedArgs: {'pts': s.totalPoints.toString()}),
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(levelName, style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold, color: Colors.white)),
          SizedBox(height: 14.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: LinearProgressIndicator(
              value: s.levelProgress,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 8.h,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            s.pointsToNextLevel > 0
                ? tr('progress_next_level', namedArgs: {'pts': s.pointsToNextLevel.toString()})
                : tr('progress_max_level'),
            style: TextStyle(fontSize: 12.sp, color: Colors.white.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }
}

// ─── Stat Box ────────────────────────────────────────────────────────────────

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final IconData icon;
  const _StatBox({required this.value, required this.label, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22.sp),
          SizedBox(height: 6.h),
          Text(value, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: const Color(0xFF030213))),
          SizedBox(height: 2.h),
          Text(label, style: TextStyle(fontSize: 10.sp, color: const Color(0xFF707081)), textAlign: TextAlign.center, maxLines: 2),
        ],
      ),
    );
  }
}

// ─── Badge Card ──────────────────────────────────────────────────────────────

class _BadgeCard extends StatelessWidget {
  final BadgeDefinition badge;
  final bool isEarned;
  const _BadgeCard({required this.badge, required this.isEarned});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isEarned ? 1.0 : 0.4,
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: isEarned ? badge.color.withValues(alpha: 0.08) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isEarned ? badge.color.withValues(alpha: 0.3) : const Color(0xFFE5E7EB),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(badge.icon, color: isEarned ? badge.color : const Color(0xFF9CA3AF), size: 28.sp),
            SizedBox(height: 6.h),
            Text(
              tr(badge.titleKey),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
                color: isEarned ? const Color(0xFF030213) : const Color(0xFF9CA3AF),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Quiz Result Tile ─────────────────────────────────────────────────────────

class _QuizResultTile extends StatelessWidget {
  final QuizResult result;
  const _QuizResultTile({required this.result});

  static const Color _green = Color(0xFF22c55e);
  static const Color _blue = Color(0xFF2B7FFF);
  static const Color _red = Color(0xFFef4444);

  @override
  Widget build(BuildContext context) {
    final isPerfect = result.score == result.totalQ;
    final color = isPerfect ? _green : result.score >= 2 ? _blue : _red;
    final date = DateFormat('dd.MM.yyyy').format(result.takenAt);

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Center(
              child: Text(
                tr('progress_quiz_score', namedArgs: {'score': result.score.toString(), 'total': result.totalQ.toString()}),
                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: color),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dars #${result.lessonId}', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: const Color(0xFF030213))),
                Text(date, style: TextStyle(fontSize: 11.sp, color: const Color(0xFF707081))),
              ],
            ),
          ),
          if (result.pointsEarned > 0)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: _green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text('+${result.pointsEarned}', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: _green)),
            ),
        ],
      ),
    );
  }
}

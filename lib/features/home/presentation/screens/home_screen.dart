import 'package:boilerplate/core/services/supabase_data_service.dart';
import 'package:boilerplate/core/services/supabase_service.dart';
import 'package:boilerplate/core/utils/app_state_wrapper.dart';
import 'package:boilerplate/core/utils/app_router.dart';
import 'package:boilerplate/core/design_system/app_colors.dart';
import 'package:boilerplate/features/home/data/datasources/database_service.dart';
import 'package:boilerplate/features/home/data/models/grade_model.dart';
import 'package:boilerplate/features/home/data/models/lesson_model.dart';
import 'package:boilerplate/features/home/presentation/screens/lesson_detail_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _databaseService = DatabaseService();
  List<GradeModel> _grades = [];
  List<LessonModel> _lessons = [];
  int _selectedGradeId = 1;
  bool _isLoading = true;
  int _completedCount = 0;
  int _totalLessons = 0;
  Set<int> _completedLessonIds = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final supabase = SupabaseDataService.instance;
    final results = await Future.wait([
      supabase.getAllGrades(),
      supabase.getLessonsByGrade(_selectedGradeId),
      _databaseService.getCompletedLessonsCount(),
      _databaseService.getTotalLessonsCount(),
      _databaseService.getAllCompletedLessonIds(),
    ]);
    setState(() {
      _grades = results[0] as List<GradeModel>;
      _lessons = results[1] as List<LessonModel>;
      _completedCount = results[2] as int;
      _totalLessons = results[3] as int;
      _completedLessonIds = results[4] as Set<int>;
      _isLoading = false;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshProgress());
  }

  Future<void> _refreshProgress() async {
    final results = await Future.wait([
      _databaseService.getCompletedLessonsCount(),
      _databaseService.getTotalLessonsCount(),
      _databaseService.getAllCompletedLessonIds(),
    ]);
    if (mounted) {
      setState(() {
        _completedCount = results[0] as int;
        _totalLessons = results[1] as int;
        _completedLessonIds = results[2] as Set<int>;
      });
    }
  }

  Future<void> _onGradeSelected(int gradeId) async {
    setState(() {
      _selectedGradeId = gradeId;
      _isLoading = true;
    });
    final lessons = await SupabaseDataService.instance.getLessonsByGrade(gradeId);
    setState(() {
      _lessons = lessons;
      _isLoading = false;
    });
  }

  String get _motivationalText {
    if (_totalLessons == 0) return tr('home_motivational_zero');
    final pct = _completedCount / _totalLessons;
    if (pct == 0) return tr('home_motivational_low');
    if (pct < 0.3) return tr('home_motivational_mid');
    if (pct < 1.0) return tr('home_motivational_high');
    return tr('home_motivational_done');
  }

  String get _progressSubtitle {
    final remaining = _totalLessons - _completedCount;
    if (remaining == 0) return tr('home_all_done');
    return tr('home_remaining', namedArgs: {'count': remaining.toString()});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      body: AppStateWrapper(
        builder: (colors, texts, colorScheme) => SafeArea(
          child: Column(
            children: [
              _AppBar(colors: colors),
              Expanded(
                child: _isLoading && _grades.isEmpty
                    ? Center(
                        child: CircularProgressIndicator(
                          color: colors.blue,
                          strokeCap: StrokeCap.round,
                        ),
                      )
                    : RefreshIndicator(
                        color: colors.blue,
                        onRefresh: _loadData,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 16.h,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _HeroBanner(colors: colors),
                              SizedBox(height: 16.h),
                              _ProgressCard(
                                colors: colors,
                                completedCount: _completedCount,
                                totalLessons: _totalLessons,
                                motivationalText: _motivationalText,
                                progressSubtitle: _progressSubtitle,
                              ),
                              SizedBox(height: 22.h),
                              Text(
                                tr('home_select_grade'),
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: colors.primaryLight,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              _GradeSelector(
                                grades: _grades,
                                selectedGradeId: _selectedGradeId,
                                onSelect: _onGradeSelected,
                                colors: colors,
                              ),
                              SizedBox(height: 20.h),
                              if (_isLoading)
                                Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(vertical: 40.h),
                                    child: CircularProgressIndicator(
                                      color: colors.blue,
                                      strokeCap: StrokeCap.round,
                                    ),
                                  ),
                                )
                              else if (_lessons.isEmpty)
                                _EmptyState(colors: colors)
                              else
                                ...List.generate(
                                  _lessons.length,
                                  (i) => Padding(
                                    padding: EdgeInsets.only(bottom: 16.h),
                                    child: _LessonCard(
                                      lesson: _lessons[i],
                                      colors: colors,
                                      isCompleted: _completedLessonIds
                                          .contains(_lessons[i].id),
                                      isFirst: i == 0,
                                      onTap: () => AppRouter.go(
                                        LessonDetailScreen(
                                          lesson: _lessons[i],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              SizedBox(height: 8.h),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── App Bar ───────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget {
  final AppColors colors;
  const _AppBar({required this.colors});

  @override
  Widget build(BuildContext context) {
    final name = SupabaseService.currentUser
            ?.userMetadata?['full_name'] as String? ??
        '';
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('app_name'),
                style: TextStyle(
                  fontSize: 13.sp,
                  color: colors.mutedForegroundLight,
                ),
              ),
              Text(
                '${tr('home_greeting')}, $name!',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: colors.primaryLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Hero Banner ───────────────────────────────────────────────────────────

class _HeroBanner extends StatelessWidget {
  final AppColors colors;
  const _HeroBanner({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 148.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A50C8), Color(0xFF6B21C8)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      clipBehavior: Clip.hardEdge,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(20.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Qog'oz Sehrini\nKashf Et!",
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    "Bugun qaysi shaklni yasaymiz?",
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 120.w,
            child: Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: CachedNetworkImage(
                imageUrl:
                    'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Bird-2x3-Featured.webp',
                fit: BoxFit.contain,
                placeholder: (c, u) => const SizedBox.shrink(),
                errorWidget: (c, u, e) => Icon(
                  Icons.auto_awesome_rounded,
                  size: 60.sp,
                  color: Colors.white.withValues(alpha: 0.4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Progress Card ─────────────────────────────────────────────────────────

class _ProgressCard extends StatelessWidget {
  final AppColors colors;
  final int completedCount;
  final int totalLessons;
  final String motivationalText;
  final String progressSubtitle;

  const _ProgressCard({
    required this.colors,
    required this.completedCount,
    required this.totalLessons,
    required this.motivationalText,
    required this.progressSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    final pct = totalLessons == 0 ? 0.0 : completedCount / totalLessons;
    final pctText = '${(pct * 100).round()}%';

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: colors.blue,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.star_rounded,
                  color: Colors.white,
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      motivationalText,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: colors.primaryLight,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      progressSubtitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: colors.mutedForegroundLight,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                pctText,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: colors.blue,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: colors.lightBlue,
              valueColor: AlwaysStoppedAnimation<Color>(colors.blue),
              minHeight: 8.h,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Grade Selector ────────────────────────────────────────────────────────

class _GradeSelector extends StatelessWidget {
  final List<GradeModel> grades;
  final int selectedGradeId;
  final ValueChanged<int> onSelect;
  final AppColors colors;

  const _GradeSelector({
    required this.grades,
    required this.selectedGradeId,
    required this.onSelect,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: grades.map((grade) {
        final isSelected = grade.id == selectedGradeId;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(grade.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                right: grade == grades.last ? 0 : 10.w,
              ),
              padding: EdgeInsets.symmetric(vertical: 10.h),
              decoration: BoxDecoration(
                color: isSelected ? colors.blue : Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isSelected ? colors.blue : colors.borderLight,
                  width: 1.5.w,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: colors.blue.withValues(alpha: 0.25),
                          blurRadius: 8.r,
                          offset: Offset(0, 4.h),
                        ),
                      ]
                    : [],
              ),
              child: Column(
                children: [
                  Text(
                    '${grade.number}',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : colors.primaryLight,
                    ),
                  ),
                  Text(
                    tr('home_grade_word'),
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.85)
                          : colors.mutedForegroundLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Lesson Card ───────────────────────────────────────────────────────────

class _LessonCard extends StatelessWidget {
  final LessonModel lesson;
  final AppColors colors;
  final bool isCompleted;
  final bool isFirst;
  final VoidCallback onTap;

  const _LessonCard({
    required this.lesson,
    required this.colors,
    required this.isCompleted,
    required this.isFirst,
    required this.onTap,
  });

  String get _difficulty {
    if (lesson.gradeId == 1) return tr('home_badge_easy');
    if (lesson.gradeId == 2) return tr('home_badge_medium');
    return tr('home_badge_hard');
  }

  Color get _difficultyColor {
    if (lesson.gradeId == 1) return const Color(0xFF22c55e);
    if (lesson.gradeId == 2) return const Color(0xFFf97316);
    return const Color(0xFFd4183d);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with badges
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.r),
                  ),
                  child: lesson.imageUrl.isEmpty
                      ? Image.asset(
                          'content/steps/result.png',
                          width: double.infinity,
                          height: 190.h,
                          fit: BoxFit.cover,
                        )
                      : CachedNetworkImage(
                          imageUrl: lesson.imageUrl,
                          width: double.infinity,
                          height: 190.h,
                          fit: BoxFit.cover,
                          placeholder: (c, u) => Container(
                            height: 190.h,
                            color: colors.lightBlue,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: colors.blue,
                                strokeWidth: 2.w,
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                          ),
                          errorWidget: (c, u, e) => Image.asset(
                            'content/steps/result.png',
                            width: double.infinity,
                            height: 190.h,
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
                // Badges
                Positioned(
                  top: 12.h,
                  left: 12.w,
                  child: Row(
                    children: [
                      _Badge(
                        label: _difficulty,
                        color: _difficultyColor,
                      ),
                      if (isFirst) ...[
                        SizedBox(width: 6.w),
                        _Badge(
                          label: tr('home_badge_popular'),
                          color: colors.blue,
                          icon: Icons.star_rounded,
                        ),
                      ],
                    ],
                  ),
                ),
                // Completed overlay
                if (isCompleted)
                  Positioned(
                    top: 12.h,
                    right: 12.w,
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: colors.greenPrimary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: colors.greenPrimary.withValues(alpha: 0.4),
                            blurRadius: 8.r,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 14.sp,
                      ),
                    ),
                  ),
              ],
            ),
            // Content
            Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: isCompleted
                          ? colors.greenPrimary
                          : colors.primaryLight,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  // Boshlash button
                  Container(
                    width: double.infinity,
                    height: 42.h,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? colors.lightGreen
                          : colors.lightBlue,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Center(
                      child: Text(
                        isCompleted ? '✓ ${tr('home_badge_completed')}' : tr('home_start'),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: isCompleted
                              ? colors.greenPrimary
                              : colors.blue,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const _Badge({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 10.sp),
            SizedBox(width: 3.w),
          ],
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final AppColors colors;
  const _EmptyState({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40.h),
        child: Column(
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64.sp,
              color: colors.mutedForegroundLight,
            ),
            SizedBox(height: 12.h),
            Text(
              tr('home_empty_lessons'),
              style: TextStyle(
                fontSize: 16.sp,
                color: colors.mutedForegroundLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

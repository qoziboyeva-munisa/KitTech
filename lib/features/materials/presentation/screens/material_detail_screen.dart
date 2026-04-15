import 'package:boilerplate/core/services/supabase_data_service.dart';
import 'package:boilerplate/features/home/data/datasources/database_service.dart';
import 'package:boilerplate/features/home/data/models/lesson_model.dart';
import 'package:boilerplate/features/home/data/models/material_model.dart';
import 'package:boilerplate/features/home/presentation/screens/lesson_detail_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MaterialDetailScreen extends StatefulWidget {
  final MaterialModel material;

  const MaterialDetailScreen({super.key, required this.material});

  @override
  State<MaterialDetailScreen> createState() => _MaterialDetailScreenState();
}

class _MaterialDetailScreenState extends State<MaterialDetailScreen> {
  static const Color _bg = Color(0xFFF8F9FF);
  static const Color _textPrimary = Color(0xFF030213);
  static const Color _textMuted = Color(0xFF707081);
  static const Color _blue = Color(0xFF2B7FFF);
  static const Color _purple = Color(0xFF7B61FF);
  static const Color _border = Color(0xFFE5E7EB);

  List<LessonModel> _lessons = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  Future<void> _loadLessons() async {
    final localLessons = await DatabaseService().getLessonsForMaterial(widget.material.id);
    final lessons = <LessonModel>[];
    for (final local in localLessons) {
      final fresh = await SupabaseDataService.instance.getLessonById(local.id);
      lessons.add(fresh ?? local);
    }
    if (mounted) {
      setState(() {
        _lessons = lessons;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final material = widget.material;
    final isAsset = !material.imageUrl.startsWith('http');

    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          // ── App Bar with large image ──────────────────────────────────
          SliverAppBar(
            expandedHeight: 280.h,
            pinned: true,
            backgroundColor: _bg,
            leading: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                margin: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8.r,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: _textPrimary,
                  size: 20.sp,
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  isAsset
                      ? Image.asset(
                          material.imageUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (_, e, s) => _ImagePlaceholder(color: _blue),
                        )
                      : CachedNetworkImage(
                          imageUrl: material.imageUrl,
                          fit: BoxFit.contain,
                          placeholder: (_, url) => _ImagePlaceholder(color: _blue),
                          errorWidget: (_, url, e) => _ImagePlaceholder(color: _blue),
                        ),
                  // Bottom fade
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, _bg.withValues(alpha: 0.9)],
                          stops: const [0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Content ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 40.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    material.name,
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  // Description
                  Text(
                    material.description,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: _textMuted,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 32.h),

                  // ── Lessons section ───────────────────────────────────
                  Row(
                    children: [
                      Container(
                        width: 4.w,
                        height: 20.h,
                        decoration: BoxDecoration(
                          color: _purple,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        tr('material_used_in_lessons'),
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),

                  if (_loading)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.h),
                        child: CircularProgressIndicator(
                          color: _blue,
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                    )
                  else if (_lessons.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: _border),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.school_outlined, color: _textMuted, size: 36.sp),
                          SizedBox(height: 10.h),
                          Text(
                            tr('material_no_lessons'),
                            style: TextStyle(fontSize: 14.sp, color: _textMuted),
                          ),
                        ],
                      ),
                    )
                  else
                    ...(_lessons.map((lesson) => _LessonRow(lesson: lesson))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Lesson Row ───────────────────────────────────────────────────────────────

class _LessonRow extends StatelessWidget {
  final LessonModel lesson;

  static const Color _textPrimary = Color(0xFF030213);
  static const Color _textMuted = Color(0xFF707081);
  static const Color _blue = Color(0xFF2B7FFF);
  static const Color _border = Color(0xFFE5E7EB);

  const _LessonRow({required this.lesson});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LessonDetailScreen(lesson: lesson),
        ),
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: _border, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Row(
          children: [
            // Lesson thumbnail
            ClipRRect(
              borderRadius: BorderRadius.horizontal(left: Radius.circular(16.r)),
              child: CachedNetworkImage(
                imageUrl: lesson.imageUrl,
                width: 90.w,
                height: 80.h,
                fit: BoxFit.cover,
                placeholder: (_, url) => Container(
                  width: 90.w,
                  height: 80.h,
                  color: const Color(0xFFE5F3FF),
                ),
                errorWidget: (_, url, e) => Container(
                  width: 90.w,
                  height: 80.h,
                  color: const Color(0xFFE5F3FF),
                  child: Icon(Icons.image_outlined, color: _textMuted, size: 28.sp),
                ),
              ),
            ),
            SizedBox(width: 14.w),
            // Title
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    tr('lesson_stages_count', namedArgs: {'count': lesson.stages.length.toString()}),
                    style: TextStyle(fontSize: 12.sp, color: _textMuted),
                  ),
                ],
              ),
            ),
            // Arrow
            Padding(
              padding: EdgeInsets.only(right: 14.w),
              child: Icon(Icons.arrow_forward_ios_rounded, size: 14.sp, color: _blue),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Image Placeholder ────────────────────────────────────────────────────────

class _ImagePlaceholder extends StatelessWidget {
  final Color color;
  const _ImagePlaceholder({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF0F4FF),
      child: Center(
        child: Icon(Icons.inventory_2_rounded, size: 60.sp, color: color.withValues(alpha: 0.4)),
      ),
    );
  }
}

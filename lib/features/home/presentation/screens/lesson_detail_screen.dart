import 'package:boilerplate/core/services/local_materials_service.dart';
import 'package:boilerplate/core/utils/app_router.dart';
import 'package:boilerplate/features/materials/presentation/screens/material_detail_screen.dart';
import 'package:boilerplate/features/exercises/presentation/screens/exercise_screen.dart';
import 'package:boilerplate/features/gamification/data/services/gamification_service.dart';
import 'package:boilerplate/features/home/data/datasources/database_service.dart';
import 'package:boilerplate/features/home/data/models/lesson_model.dart';
import 'package:boilerplate/features/home/data/models/material_model.dart';
import 'package:boilerplate/features/quiz/presentation/screens/quiz_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';

class LessonDetailScreen extends StatefulWidget {
  final LessonModel lesson;

  const LessonDetailScreen({super.key, required this.lesson});

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  VideoPlayerController? _videoPlayerController;
  bool _isVideoInitialized = false;
  bool _isVideoPlaying = false;
  final DatabaseService _databaseService = DatabaseService();
  List<MaterialModel> _materials = [];
  bool _materialsLoading = true;
  bool _isCompleted = false;
  bool _checkingCompletion = true;
  Set<int> _completedStageIndices = {};
  String _lastLang = '';
  List<String> _localStepAssets = [];
  bool _loadingLocalSteps = false;

  // Light theme colors (hardcoded to always be light regardless of system theme)
  static const Color _bg = Color(0xFFF8F9FF);
  static const Color _textPrimary = Color(0xFF030213);
  static const Color _textMuted = Color(0xFF707081);
  static const Color _blue = Color(0xFF2B7FFF);
  static const Color _green = Color(0xFF22c55e);
  static const Color _purple = Color(0xFF7B61FF);

  @override
  void initState() {
    super.initState();
    _initializeVideo();
    _checkCompletionStatus();
    if (widget.lesson.stages.isEmpty) {
      _loadLocalSteps();
    }
  }

  Future<void> _loadLocalSteps() async {
    if (mounted) setState(() => _loadingLocalSteps = true);
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final matched = manifest
          .listAssets()
          .where((k) => k.startsWith('content/steps/step') && k.endsWith('.png'))
          .toList();
      matched.sort((a, b) => _stepNum(a).compareTo(_stepNum(b)));
      if (mounted) setState(() { _localStepAssets = matched; _loadingLocalSteps = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingLocalSteps = false);
    }
  }

  static int _stepNum(String assetPath) {
    final m = RegExp(r'step(\d+)\.png').firstMatch(assetPath.split('/').last);
    return m != null ? int.parse(m.group(1)!) : 0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.locale.languageCode;
    if (lang != _lastLang) {
      _lastLang = lang;
      _loadMaterials(lang);
    }
  }

  Future<void> _loadMaterials(String lang) async {
    final ids = await _databaseService.getMaterialIdsForLesson(widget.lesson.id);
    final all = await LocalMaterialsService.instance.load(lang);
    if (!mounted) return;
    setState(() {
      _materials = all.where((m) => ids.contains(m.id)).toList();
      _materialsLoading = false;
    });
  }

  Future<void> _checkCompletionStatus() async {
    final isCompleted =
        await _databaseService.isLessonCompleted(widget.lesson.id);
    setState(() {
      _isCompleted = isCompleted;
      _checkingCompletion = false;
      if (isCompleted) {
        _completedStageIndices =
            Set.from(List.generate(widget.lesson.stages.length, (i) => i));
      }
    });
  }

  Future<void> _markAsCompleted() async {
    final wasAlreadyCompleted = _isCompleted;
    await _databaseService.markLessonAsCompleted(widget.lesson.id);
    if (!wasAlreadyCompleted) {
      await GamificationService().awardLessonPoints();
      await GamificationService().checkAndAwardBadges();
    }
    setState(() {
      _isCompleted = true;
      _completedStageIndices =
          Set.from(List.generate(widget.lesson.stages.length, (i) => i));
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('lesson_congrats')),
          backgroundColor: _green,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
    }
  }

  void _toggleStageCompletion(int stageIndex) {
    setState(() {
      if (_completedStageIndices.contains(stageIndex)) {
        _completedStageIndices.remove(stageIndex);
      } else {
        _completedStageIndices.add(stageIndex);
      }
    });
  }

  Future<void> _initializeVideo() async {
    if (widget.lesson.videoUrl.isEmpty) return;
    try {
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(widget.lesson.videoUrl),
      );
      await _videoPlayerController!.initialize();
      setState(() => _isVideoInitialized = true);
    } catch (e) {
      debugPrint('Error initializing video: $e');
    }
  }

  void _togglePlayPause() {
    if (_videoPlayerController != null) {
      if (_isVideoPlaying) {
        _videoPlayerController!.pause();
      } else {
        _videoPlayerController!.play();
      }
      setState(() => _isVideoPlaying = !_isVideoPlaying);
    }
  }

  void _seekBackward() {
    if (_videoPlayerController != null && _isVideoInitialized) {
      final pos = _videoPlayerController!.value.position;
      final newPos = pos - const Duration(seconds: 5);
      _videoPlayerController!
          .seekTo(newPos < Duration.zero ? Duration.zero : newPos);
    }
  }

  void _seekForward() {
    if (_videoPlayerController != null && _isVideoInitialized) {
      final pos = _videoPlayerController!.value.position;
      final dur = _videoPlayerController!.value.duration;
      final newPos = pos + const Duration(seconds: 5);
      _videoPlayerController!.seekTo(newPos > dur ? dur : newPos);
    }
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _enterFullscreen() async {
    _videoPlayerController?.pause();
    setState(() => _isVideoPlaying = false);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    if (mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => _FullScreenVideoPage(
            controller: _videoPlayerController!,
          ),
        ),
      );
    }
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    if (mounted) setState(() => _isVideoPlaying = false);
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stages = widget.lesson.stages;
    final totalStages = stages.length;
    final completedStages = _completedStageIndices.length;
    final progressPct =
        totalStages == 0 ? 0.0 : completedStages / totalStages;

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          // ── Hero Image ─────────────────────────────────────────────────
          SizedBox(
            height: 240.h,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: widget.lesson.imageUrl.isEmpty
                      ? Image.asset('content/steps/result.png', fit: BoxFit.cover)
                      : CachedNetworkImage(
                          imageUrl: widget.lesson.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (c, u) => Container(color: const Color(0xFFE5F3FF)),
                          errorWidget: (c, u, e) =>
                              Image.asset('content/steps/result.png', fit: BoxFit.cover),
                        ),
                ),
                // Light gradient overlay — bottom fades to bg
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.15),
                          _bg.withValues(alpha: 0.9),
                        ],
                        stops: const [0.3, 1.0],
                      ),
                    ),
                  ),
                ),
                // Top bar
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => AppRouter.close(),
                          child: Container(
                            padding: EdgeInsets.all(8.r),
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
                        Expanded(
                          child: Center(
                            child: Text(
                              tr('app_name'),
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.4),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 34.w),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Scrollable Content ─────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header Info ──────────────────────────────────────
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Purple badge
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: _purple.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            '${tr('lesson_project_prefix')}: ${widget.lesson.title.toUpperCase()}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                              color: _purple,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          widget.lesson.title,
                          style: TextStyle(
                            fontSize: 26.sp,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        // Progress row
                        Row(
                          children: [
                            Text(
                              tr('lesson_progress', namedArgs: {'done': completedStages.toString(), 'total': totalStages.toString()}),
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: _blue,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              tr('lesson_progress_pct', namedArgs: {'pct': (progressPct * 100).round().toString()}),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: _textMuted,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        _SegmentedProgressBar(
                          total: totalStages,
                          completed: completedStages,
                        ),
                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),

                  // ── Video Section ────────────────────────────────────
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('lesson_video_title'),
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16.r),
                          child: _isVideoInitialized &&
                                  _videoPlayerController != null
                              ? _VideoPlayer(
                                  controller: _videoPlayerController!,
                                  isPlaying: _isVideoPlaying,
                                  onPlayPause: _togglePlayPause,
                                  onSeekBack: _seekBackward,
                                  onSeekForward: _seekForward,
                                  onFullscreen: _enterFullscreen,
                                  formatDuration: _formatDuration,
                                )
                              : AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1A1A2E),
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    child: widget.lesson.videoUrl.isEmpty
                                        ? Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.video_library_outlined,
                                                color: Colors.white38,
                                                size: 40.sp,
                                              ),
                                              SizedBox(height: 12.h),
                                              Text(
                                                tr('lesson_coming_soon'),
                                                style: TextStyle(
                                                  fontSize: 15.sp,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white70,
                                                ),
                                              ),
                                              SizedBox(height: 6.h),
                                              Padding(
                                                padding: EdgeInsets.symmetric(horizontal: 24.w),
                                                child: Text(
                                                  tr('lesson_coming_soon_desc'),
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    color: Colors.white38,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        : Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              CircularProgressIndicator(
                                                color: _blue,
                                                strokeCap: StrokeCap.round,
                                              ),
                                              SizedBox(height: 12.h),
                                              Text(
                                                tr('lesson_video_loading'),
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  color: Colors.white70,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // ── Materials ────────────────────────────────────────
                  if (!_materialsLoading && _materials.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        tr('lesson_materials'),
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    SizedBox(
                      height: 160.h,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        itemCount: _materials.length,
                        itemBuilder: (c, i) =>
                            _MaterialChip(material: _materials[i]),
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],

                  // ── Steps Section ─────────────────────────────────────
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr('lesson_steps_title'),
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                        ),
                        if (!_checkingCompletion)
                          _isCompleted
                              ? Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 7.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _green.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check_circle_rounded,
                                        color: _green,
                                        size: 14.sp,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        tr('lesson_completed'),
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.bold,
                                          color: _green,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : GestureDetector(
                                  onTap: _markAsCompleted,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                      vertical: 7.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _blue,
                                      borderRadius:
                                          BorderRadius.circular(20.r),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _blue.withValues(alpha: 0.3),
                                          blurRadius: 8.r,
                                          offset: Offset(0, 3.h),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      tr('lesson_complete'),
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16.h),

                  if (stages.isEmpty)
                    _loadingLocalSteps
                        ? Padding(
                            padding: EdgeInsets.symmetric(vertical: 32.h),
                            child: const Center(child: CircularProgressIndicator(color: _blue)),
                          )
                        : _localStepAssets.isNotEmpty
                            ? Column(
                                children: List.generate(_localStepAssets.length, (i) =>
                                  _LocalStageCard(
                                    assetPath: _localStepAssets[i],
                                    stageNumber: i + 1,
                                  ),
                                ),
                              )
                            : Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(vertical: 32.h),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16.r),
                                    border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(Icons.hourglass_top_rounded, color: _blue, size: 36.sp),
                                      SizedBox(height: 12.h),
                                      Text(
                                        tr('lesson_coming_soon'),
                                        style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: _textPrimary),
                                      ),
                                      SizedBox(height: 6.h),
                                      Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                                        child: Text(
                                          tr('lesson_coming_soon_desc'),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontSize: 12.sp, color: _textMuted),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                  else
                    ...stages.asMap().entries.map((entry) {
                      final i = entry.key;
                      final stage = entry.value;
                      return _StageCard(
                        stage: stage,
                        stageNumber: i + 1,
                        isCompleted: _completedStageIndices.contains(i),
                        onToggle: () => _toggleStageCompletion(i),
                      );
                    }),

                  // ── Practice Section ──────────────────────────────────
                  SizedBox(height: 24.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('lesson_practice_title'),
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            Expanded(
                              child: _ActionButton(
                                label: tr('lesson_exercises_btn'),
                                icon: Icons.extension_rounded,
                                color: _purple,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ExerciseScreen(
                                      lessonId: widget.lesson.id,
                                      lessonTitle: widget.lesson.title,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _ActionButton(
                                label: tr('lesson_quiz_btn'),
                                icon: Icons.quiz_rounded,
                                color: _blue,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => QuizScreen(
                                      lessonId: widget.lesson.id,
                                      lessonTitle: widget.lesson.title,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Action Button ────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 28.sp),
            SizedBox(height: 8.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Segmented Progress Bar ───────────────────────────────────────────────────

class _SegmentedProgressBar extends StatelessWidget {
  final int total;
  final int completed;

  const _SegmentedProgressBar({required this.total, required this.completed});

  @override
  Widget build(BuildContext context) {
    if (total == 0) return const SizedBox.shrink();
    return Row(
      children: List.generate(total, (i) {
        final active = i < completed;
        return Expanded(
          child: Container(
            height: 5.h,
            margin: EdgeInsets.symmetric(horizontal: 2.w),
            decoration: BoxDecoration(
              color: active
                  ? const Color(0xFF2B7FFF)
                  : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        );
      }),
    );
  }
}

void _showFullScreenImage(BuildContext context, String imageUrl) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.black87,
      pageBuilder: (ctx, a, b) => _FullScreenImageView(imageUrl: imageUrl),
    ),
  );
}

// ─── Stage Card ───────────────────────────────────────────────────────────────

class _StageCard extends StatelessWidget {
  final LessonStage stage;
  final int stageNumber;
  final bool isCompleted;
  final VoidCallback onToggle;

  const _StageCard({
    required this.stage,
    required this.stageNumber,
    required this.isCompleted,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Numbered circle
          Container(
            width: 40.w,
            height: 40.w,
            margin: EdgeInsets.only(top: 4.h, right: 12.w),
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFF22c55e)
                  : const Color(0xFF2B7FFF),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isCompleted
                          ? const Color(0xFF22c55e)
                          : const Color(0xFF2B7FFF))
                      .withValues(alpha: 0.3),
                  blurRadius: 8.r,
                  offset: Offset(0, 3.h),
                ),
              ],
            ),
            child: Center(
              child: isCompleted
                  ? Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 18.sp,
                    )
                  : Text(
                      '$stageNumber',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          // White card
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.07),
                    blurRadius: 12.r,
                    offset: Offset(0, 4.h),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => _showFullScreenImage(context, stage.imageUrl),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(16.r),
                          ),
                          child: CachedNetworkImage(
                            imageUrl: stage.imageUrl,
                            width: double.infinity,
                            height: 220.h,
                            fit: BoxFit.contain,
                            placeholder: (c, u) => Container(
                              height: 220.h,
                              color: const Color(0xFFE5F3FF),
                            ),
                            errorWidget: (c, u, e) => Container(
                              height: 220.h,
                              color: const Color(0xFFE5F3FF),
                              child: Icon(
                                Icons.image_outlined,
                                color: const Color(0xFF707081),
                                size: 40.sp,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8.h,
                          right: 8.w,
                          child: Container(
                            padding: EdgeInsets.all(4.r),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Icon(
                              Icons.zoom_in_rounded,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(14.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tr('lesson_step_label', namedArgs: {'n': stageNumber.toString()}),
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF030213),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: onToggle,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: isCompleted
                                      ? const Color(0xFF22c55e)
                                          .withValues(alpha: 0.12)
                                      : const Color(0xFF2B7FFF)
                                          .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isCompleted)
                                      Icon(
                                        Icons.check_circle_rounded,
                                        color: const Color(0xFF22c55e),
                                        size: 13.sp,
                                      ),
                                    if (isCompleted) SizedBox(width: 4.w),
                                    Text(
                                      isCompleted ? tr('lesson_marked') : tr('lesson_mark'),
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.bold,
                                        color: isCompleted
                                            ? const Color(0xFF22c55e)
                                            : const Color(0xFF2B7FFF),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          stage.description,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: const Color(0xFF707081),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Local Stage Card (asset fallback) ───────────────────────────────────────

class _LocalStageCard extends StatelessWidget {
  final String assetPath;
  final int stageNumber;

  const _LocalStageCard({required this.assetPath, required this.stageNumber});

  static const Color _blue = Color(0xFF2B7FFF);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            margin: EdgeInsets.only(top: 4.h, right: 12.w),
            decoration: BoxDecoration(
              color: _blue,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _blue.withValues(alpha: 0.3),
                  blurRadius: 8.r,
                  offset: Offset(0, 3.h),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '$stageNumber',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _showFullScreenAssetImage(context, assetPath),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.07),
                      blurRadius: 12.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: Image.asset(
                        assetPath,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => Container(
                          height: 120.h,
                          color: const Color(0xFFF1F5F9),
                          child: Center(child: Icon(Icons.image_outlined, color: const Color(0xFF707081), size: 36.sp)),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: Container(
                        padding: EdgeInsets.all(4.r),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(Icons.zoom_in_rounded, color: Colors.white, size: 18.sp),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showFullScreenAssetImage(BuildContext context, String assetPath) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.black87,
      pageBuilder: (ctx, a, b) => GestureDetector(
        onTap: () => Navigator.of(ctx).pop(),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: InteractiveViewer(
              child: Image.asset(assetPath),
            ),
          ),
        ),
      ),
    ),
  );
}

// ─── Material Chip ────────────────────────────────────────────────────────────

class _MaterialChip extends StatelessWidget {
  final MaterialModel material;
  const _MaterialChip({required this.material});

  @override
  Widget build(BuildContext context) {
    final isAsset = !material.imageUrl.startsWith('http');
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MaterialDetailScreen(material: material),
        ),
      ),
      child: Container(
        width: 120.w,
        margin: EdgeInsets.only(right: 14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 10.r,
              offset: Offset(0, 3.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                child: isAsset
                    ? Image.asset(
                        material.imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (c, e, s) => Container(
                          color: const Color(0xFFE5F3FF),
                          child: Icon(Icons.inventory_2_rounded, size: 30.sp, color: const Color(0xFF707081)),
                        ),
                      )
                    : CachedNetworkImage(
                        imageUrl: material.imageUrl,
                        fit: BoxFit.contain,
                        placeholder: (c, u) => Container(color: const Color(0xFFE5F3FF)),
                        errorWidget: (c, u, e) => Container(
                          color: const Color(0xFFE5F3FF),
                          child: Icon(Icons.inventory_2_rounded, size: 30.sp, color: const Color(0xFF707081)),
                        ),
                      ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
              child: Text(
                material.name,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF030213),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Inline Video Player ──────────────────────────────────────────────────────

class _VideoPlayer extends StatefulWidget {
  final VideoPlayerController controller;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback onSeekBack;
  final VoidCallback onSeekForward;
  final VoidCallback onFullscreen;
  final String Function(Duration) formatDuration;

  const _VideoPlayer({
    required this.controller,
    required this.isPlaying,
    required this.onPlayPause,
    required this.onSeekBack,
    required this.onSeekForward,
    required this.onFullscreen,
    required this.formatDuration,
  });

  @override
  State<_VideoPlayer> createState() => _VideoPlayerState();
}

class _VideoPlayerState extends State<_VideoPlayer> {
  bool _showControls = true;

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _showControls = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleControls,
      child: AspectRatio(
        aspectRatio: widget.controller.value.aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── Video ──────────────────────────────────────────
            VideoPlayer(widget.controller),

            // ── Controls overlay ───────────────────────────────
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x55000000),
                      Color(0x00000000),
                      Color(0x00000000),
                      Color(0xBB000000),
                    ],
                    stops: [0.0, 0.3, 0.6, 1.0],
                  ),
                ),
                child: Column(
                  children: [
                    // ── Center controls ──────────────────────
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _CtrlBtn(
                            icon: Icons.replay_10_rounded,
                            onTap: widget.onSeekBack,
                          ),
                          SizedBox(width: 28.w),
                          GestureDetector(
                            onTap: widget.onPlayPause,
                            child: Container(
                              width: 56.w,
                              height: 56.w,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2B7FFF),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              child: Icon(
                                widget.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 30.sp,
                              ),
                            ),
                          ),
                          SizedBox(width: 28.w),
                          _CtrlBtn(
                            icon: Icons.forward_10_rounded,
                            onTap: widget.onSeekForward,
                          ),
                        ],
                      ),
                    ),

                    // ── Bottom bar ───────────────────────────
                    Padding(
                      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 10.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Progress bar
                          VideoProgressIndicator(
                            widget.controller,
                            allowScrubbing: true,
                            padding: EdgeInsets.symmetric(vertical: 6.h),
                            colors: VideoProgressColors(
                              playedColor: const Color(0xFF2B7FFF),
                              bufferedColor: Colors.white.withValues(alpha: 0.3),
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          // Time + fullscreen row
                          ValueListenableBuilder(
                            valueListenable: widget.controller,
                            builder: (context, VideoPlayerValue v, child) => Row(
                              children: [
                                Text(
                                  widget.formatDuration(v.position),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  ' / ${widget.formatDuration(v.duration)}',
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 11.sp,
                                  ),
                                ),
                                const Spacer(),
                                GestureDetector(
                                  onTap: widget.onFullscreen,
                                  child: Icon(
                                    Icons.fullscreen_rounded,
                                    color: Colors.white,
                                    size: 22.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CtrlBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CtrlBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.35),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24.sp),
      ),
    );
  }
}

// ─── Full Screen Video Page ───────────────────────────────────────────────────

class _FullScreenVideoPage extends StatefulWidget {
  final VideoPlayerController controller;
  const _FullScreenVideoPage({required this.controller});

  @override
  State<_FullScreenVideoPage> createState() => _FullScreenVideoPageState();
}

class _FullScreenVideoPageState extends State<_FullScreenVideoPage> {
  bool _showControls = true;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _isPlaying = widget.controller.value.isPlaying;
    widget.controller.play();
    _isPlaying = true;
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _showControls = false);
      });
    }
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      widget.controller.pause();
    } else {
      widget.controller.play();
    }
    setState(() => _isPlaying = !_isPlaying);
  }

  void _seek(int seconds) {
    final pos = widget.controller.value.position;
    final dur = widget.controller.value.duration;
    final next = pos + Duration(seconds: seconds);
    widget.controller.seekTo(
      next < Duration.zero
          ? Duration.zero
          : next > dur
              ? dur
              : next,
    );
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        child: SizedBox.expand(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Video fills screen
              FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: widget.controller.value.size.width,
                  height: widget.controller.value.size.height,
                  child: VideoPlayer(widget.controller),
                ),
              ),

              // Controls
              AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x88000000),
                        Color(0x00000000),
                        Color(0x00000000),
                        Color(0xCC000000),
                      ],
                      stops: [0.0, 0.3, 0.6, 1.0],
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        // Top bar
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 8.h,
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  padding: EdgeInsets.all(6.r),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.4),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.fullscreen_exit_rounded,
                                    color: Colors.white,
                                    size: 24.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Center controls
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _CtrlBtn(
                                icon: Icons.replay_10_rounded,
                                onTap: () => _seek(-10),
                              ),
                              SizedBox(width: 36.w),
                              GestureDetector(
                                onTap: _togglePlayPause,
                                child: Container(
                                  width: 64.w,
                                  height: 64.w,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2B7FFF),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.4),
                                        blurRadius: 16,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    _isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    color: Colors.white,
                                    size: 36.sp,
                                  ),
                                ),
                              ),
                              SizedBox(width: 36.w),
                              _CtrlBtn(
                                icon: Icons.forward_10_rounded,
                                onTap: () => _seek(10),
                              ),
                            ],
                          ),
                        ),

                        // Bottom bar
                        Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              VideoProgressIndicator(
                                widget.controller,
                                allowScrubbing: true,
                                padding: EdgeInsets.symmetric(vertical: 6.h),
                                colors: VideoProgressColors(
                                  playedColor: const Color(0xFF2B7FFF),
                                  bufferedColor:
                                      Colors.white.withValues(alpha: 0.3),
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.2),
                                ),
                              ),
                              ValueListenableBuilder(
                                valueListenable: widget.controller,
                                builder: (context, VideoPlayerValue v, child) => Row(
                                  children: [
                                    Text(
                                      _fmt(v.position),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      ' / ${_fmt(v.duration)}',
                                      style: TextStyle(
                                        color: Colors.white54,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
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

// ─── Full-Screen Image Viewer ─────────────────────────────────────────────────

class _FullScreenImageView extends StatelessWidget {
  final String imageUrl;
  const _FullScreenImageView({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (c, u) => const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                    errorWidget: (c, u, e) => Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white54,
                      size: 48.sp,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12.h,
                right: 12.w,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close_rounded, color: Colors.white, size: 22.sp),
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

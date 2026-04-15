import 'package:boilerplate/core/services/supabase_data_service.dart';
import 'package:boilerplate/features/exercises/data/models/exercise_models.dart';
import 'package:boilerplate/features/gamification/data/models/gamification_models.dart';
import 'package:boilerplate/features/gamification/data/services/gamification_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExerciseScreen extends StatefulWidget {
  final int lessonId;
  final String lessonTitle;
  const ExerciseScreen({super.key, required this.lessonId, required this.lessonTitle});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  static const Color _bg = Color(0xFFF8F9FF);
  static const Color _textPrimary = Color(0xFF030213);
  static const Color _textMuted = Color(0xFF707081);
  static const Color _blue = Color(0xFF2B7FFF);
  static const Color _green = Color(0xFF22c55e);
  static const Color _red = Color(0xFFef4444);
  static const Color _purple = Color(0xFF7B61FF);

  bool _loading = true;
  List<Exercise> _exercises = [];
  int _exerciseIndex = 0;
  ExerciseSession? _session;
  bool? _checkResult; // null=not checked, true=passed, false=failed
  List<BadgeDefinition> _newBadges = [];

  // Summary tracking
  int _totalPassed = 0;
  int _totalPointsEarned = 0;
  List<BadgeDefinition> _allNewBadges = [];
  bool _showSummary = false;
  final Map<int, bool> _exerciseResults = {};

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    final exs = await SupabaseDataService.instance.getExercisesForLesson(widget.lessonTitle);
    setState(() {
      _exercises = exs;
      _loading = false;
      if (exs.isNotEmpty) _session = ExerciseSession(exs[0]);
    });
  }

  void _resetSession() {
    setState(() {
      _session = ExerciseSession(_exercises[_exerciseIndex]);
      _checkResult = null;
    });
  }

  Future<void> _check() async {
    if (_session == null) return;
    final passed = _session!.check();
    _session!.passed = passed;
    final svc = GamificationService();
    if (passed) {
      await svc.awardExercisePoints(_exercises[_exerciseIndex].id);
      await svc.saveExerciseResult(_exercises[_exerciseIndex].id, widget.lessonId, true, 5);
      final newBadges = await svc.checkAndAwardBadges();
      setState(() {
        _newBadges = newBadges;
        _totalPassed++;
        _totalPointsEarned += 5;
        _allNewBadges = [..._allNewBadges, ...newBadges];
        _exerciseResults[_exerciseIndex] = true;
      });
    } else {
      await svc.saveExerciseResult(_exercises[_exerciseIndex].id, widget.lessonId, false, 0);
      setState(() => _exerciseResults[_exerciseIndex] = false);
    }
    setState(() => _checkResult = passed);
  }

  void _nextExercise() {
    if (_exerciseIndex < _exercises.length - 1) {
      setState(() {
        _exerciseIndex++;
        _session = ExerciseSession(_exercises[_exerciseIndex]);
        _checkResult = null;
        _newBadges = [];
      });
    } else {
      setState(() => _showSummary = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close_rounded, color: _textPrimary, size: 22.sp),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          tr('exercise_title'),
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: _textPrimary),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _blue))
          : _exercises.isEmpty
              ? _buildEmpty()
              : _showSummary
                  ? _buildSummary()
                  : _buildExercise(),
    );
  }

  Widget _buildSummary() {
    final total = _exercises.length;
    final isPerfect = _totalPassed == total;
    final color = isPerfect ? _green : _totalPassed >= total ~/ 2 ? _blue : _red;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          SizedBox(height: 32.h),
          // Score circle
          Container(
            width: 130.w,
            height: 130.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.12),
              border: Border.all(color: color, width: 3),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$_totalPassed/$total',
                  style: TextStyle(fontSize: 34.sp, fontWeight: FontWeight.bold, color: color),
                ),
                Text(
                  tr('exercise_score_label'),
                  style: TextStyle(fontSize: 12.sp, color: _textMuted),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            isPerfect ? tr('exercise_summary_perfect') : tr('exercise_summary_done'),
            style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold, color: _textPrimary),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10.h),
          // Points badge
          if (_totalPointsEarned > 0)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 9.h),
              decoration: BoxDecoration(
                color: _green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: _green.withValues(alpha: 0.3)),
              ),
              child: Text(
                '+$_totalPointsEarned ${tr('exercise_points_earned')}',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: _green),
              ),
            ),
          SizedBox(height: 24.h),
          // Per-exercise breakdown
          ...List.generate(total, (i) {
            final ex = _exercises[i];
            final passed = _exerciseResults[i];
            final resultColor = passed == true ? _green : passed == false ? _red : _textMuted;
            return Container(
              margin: EdgeInsets.only(bottom: 10.h),
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: resultColor.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    passed == true ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: resultColor,
                    size: 20.sp,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      ex.title,
                      style: TextStyle(fontSize: 13.sp, color: _textPrimary, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: resultColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      ex.type == ExerciseType.ordering ? tr('exercise_type_ordering') : tr('exercise_type_matching'),
                      style: TextStyle(fontSize: 11.sp, color: resultColor, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            );
          }),
          // New badges
          if (_allNewBadges.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: _purple.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: _purple.withValues(alpha: 0.25)),
              ),
              child: Column(
                children: [
                  Text(
                    tr('exercise_new_badge'),
                    style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: _purple),
                  ),
                  SizedBox(height: 8.h),
                  ..._allNewBadges.map((b) => Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(b.icon, color: b.color, size: 18.sp),
                          SizedBox(width: 6.w),
                          Text(
                            tr(b.titleKey),
                            style: TextStyle(fontSize: 13.sp, color: _textPrimary, fontWeight: FontWeight.w600),
                          ),
                        ],
                      )),
                ],
              ),
            ),
          ],
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: _blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                elevation: 0,
              ),
              child: Text(tr('exercise_back'), style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
            ),
          ),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Widget _buildEmpty() => Center(
        child: Text('No exercises available', style: TextStyle(fontSize: 15.sp, color: _textMuted)),
      );

  Widget _buildExercise() {
    final ex = _exercises[_exerciseIndex];
    final total = _exercises.length;

    return Column(
      children: [
        // Progress indicator
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_exerciseIndex + 1} / $total',
                style: TextStyle(fontSize: 13.sp, color: _textMuted, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: LinearProgressIndicator(
                  value: (_exerciseIndex + 1) / total,
                  backgroundColor: const Color(0xFFE5E7EB),
                  valueColor: const AlwaysStoppedAnimation<Color>(_purple),
                  minHeight: 6.h,
                ),
              ),
            ],
          ),
        ),
        // Title
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              ex.title,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: _textPrimary),
            ),
          ),
        ),
        // Exercise widget
        Expanded(
          child: ex.type == ExerciseType.ordering
              ? _OrderingWidget(session: _session!, checkResult: _checkResult)
              : _MatchingWidget(session: _session!, checkResult: _checkResult, onUpdate: () => setState(() {})),
        ),
        // Feedback + buttons
        _buildBottomBar(),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 32.h),
      child: Column(
        children: [
          // Feedback row
          if (_checkResult != null) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
              decoration: BoxDecoration(
                color: (_checkResult! ? _green : _red).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: (_checkResult! ? _green : _red).withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(_checkResult! ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      color: _checkResult! ? _green : _red, size: 20.sp),
                  SizedBox(width: 8.w),
                  Text(
                    _checkResult! ? tr('exercise_passed') : tr('exercise_failed'),
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600,
                        color: _checkResult! ? _green : _red),
                  ),
                ],
              ),
            ),
            if (_newBadges.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
                decoration: BoxDecoration(
                  color: _purple.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Icon(Icons.emoji_events_rounded, color: _purple, size: 18.sp),
                    SizedBox(width: 8.w),
                    Text('Yangi nishon: ${tr(_newBadges.first.titleKey)}',
                        style: TextStyle(fontSize: 13.sp, color: _purple, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
            SizedBox(height: 10.h),
          ],
          // Action buttons
          Row(
            children: [
              if (_checkResult == null)
                Expanded(
                  child: ElevatedButton(
                    onPressed: _check,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _purple,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                      elevation: 0,
                    ),
                    child: Text(tr('exercise_check'), style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
                  ),
                )
              else ...[
                if (!_checkResult!)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _resetSession,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _purple,
                        side: BorderSide(color: _purple),
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                      ),
                      child: Text(tr('exercise_try_again'), style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
                    ),
                  ),
                if (!_checkResult!) SizedBox(width: 10.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _nextExercise,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _checkResult! ? _green : _blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                      elevation: 0,
                    ),
                    child: Text(
                      _exerciseIndex < _exercises.length - 1 ? tr('exercise_next') : tr('exercise_done_back'),
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Ordering Widget ─────────────────────────────────────────────────────────

class _OrderingWidget extends StatefulWidget {
  final ExerciseSession session;
  final bool? checkResult;
  const _OrderingWidget({required this.session, required this.checkResult});

  @override
  State<_OrderingWidget> createState() => _OrderingWidgetState();
}

class _OrderingWidgetState extends State<_OrderingWidget> {
  static const Color _purple = Color(0xFF7B61FF);
  static const Color _green = Color(0xFF22c55e);
  static const Color _red = Color(0xFFef4444);
  static const Color _textPrimary = Color(0xFF030213);

  @override
  Widget build(BuildContext context) {
    final data = widget.session.exercise.data as OrderingData;
    final order = widget.session.userOrder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Text(
            data.prompt,
            style: TextStyle(fontSize: 14.sp, color: const Color(0xFF707081)),
          ),
        ),
        SizedBox(height: 12.h),
        Expanded(
          child: ReorderableListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            itemCount: order.length,
            onReorder: widget.checkResult != null
                ? (oldIdx, newIdx) {}
                : (oldIdx, newIdx) {
                    setState(() {
                      if (newIdx > oldIdx) newIdx--;
                      final item = widget.session.userOrder.removeAt(oldIdx);
                      widget.session.userOrder.insert(newIdx, item);
                    });
                  },
            itemBuilder: (context, idx) {
              final originalIdx = order[idx];
              final isCorrect = widget.checkResult != null && originalIdx == idx;
              return Container(
                key: ValueKey('order_item_$originalIdx'),
                margin: EdgeInsets.only(bottom: 8.h),
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: widget.checkResult == null
                      ? Colors.white
                      : isCorrect
                          ? _green.withValues(alpha: 0.08)
                          : _red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: widget.checkResult == null
                        ? const Color(0xFFE5E7EB)
                        : isCorrect
                            ? _green.withValues(alpha: 0.5)
                            : _red.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28.w,
                      height: 28.w,
                      decoration: BoxDecoration(
                        color: _purple.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Center(
                        child: Text('${idx + 1}', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: _purple)),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(data.items[originalIdx],
                          style: TextStyle(fontSize: 14.sp, color: _textPrimary)),
                    ),
                    if (widget.checkResult == null)
                      Icon(Icons.drag_handle_rounded, color: const Color(0xFFD1D5DB), size: 20.sp),
                    if (widget.checkResult != null)
                      Icon(isCorrect ? Icons.check_rounded : Icons.close_rounded,
                          color: isCorrect ? _green : _red, size: 18.sp),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Matching Widget ─────────────────────────────────────────────────────────

class _MatchingWidget extends StatefulWidget {
  final ExerciseSession session;
  final bool? checkResult;
  final VoidCallback onUpdate;
  const _MatchingWidget({required this.session, required this.checkResult, required this.onUpdate});

  @override
  State<_MatchingWidget> createState() => _MatchingWidgetState();
}

class _MatchingWidgetState extends State<_MatchingWidget> {
  static const Color _purple = Color(0xFF7B61FF);
  static const Color _blue = Color(0xFF2B7FFF);
  static const Color _green = Color(0xFF22c55e);
  static const Color _red = Color(0xFFef4444);
  static const Color _textPrimary = Color(0xFF030213);

  int? _selectedLeft;

  Color _getLeftColor(int i) {
    if (widget.checkResult != null) {
      return widget.session.userMatches[i] == i ? _green : _red;
    }
    if (_selectedLeft == i) return _blue;
    if (widget.session.userMatches[i] != null) return _purple;
    return const Color(0xFFE5E7EB);
  }

  Color _getRightColor(int shuffledIdx) {
    final originalIdx = widget.session.shuffledRightIndices[shuffledIdx];
    if (widget.checkResult != null) {
      // find left that matched to this original
      final leftIdx = widget.session.userMatches.entries
          .firstWhere((e) => e.value == originalIdx, orElse: () => const MapEntry(-1, -1))
          .key;
      if (leftIdx == -1) return const Color(0xFFE5E7EB);
      return leftIdx == originalIdx ? _green : _red;
    }
    final isMatched = widget.session.userMatches.values.contains(originalIdx);
    if (isMatched) return _purple;
    return const Color(0xFFE5E7EB);
  }

  void _tapLeft(int i) {
    if (widget.checkResult != null) return;
    setState(() => _selectedLeft = _selectedLeft == i ? null : i);
  }

  void _tapRight(int shuffledIdx) {
    if (widget.checkResult != null) return;
    if (_selectedLeft == null) return;
    final originalIdx = widget.session.shuffledRightIndices[shuffledIdx];
    setState(() {
      // Remove any existing match to this right item
      widget.session.userMatches.removeWhere((_, v) => v == originalIdx);
      widget.session.userMatches[_selectedLeft!] = originalIdx;
      _selectedLeft = null;
    });
    widget.onUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.session.exercise.data as MatchingData;
    final pairs = data.pairs;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(data.prompt, style: TextStyle(fontSize: 14.sp, color: const Color(0xFF707081))),
          SizedBox(height: 4.h),
          if (_selectedLeft != null)
            Text(
              'Endi o\'ng tomondagi juftlikni tanlang',
              style: TextStyle(fontSize: 12.sp, color: _blue, fontStyle: FontStyle.italic),
            ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column
              Expanded(
                child: Column(
                  children: List.generate(pairs.length, (i) {
                    final borderColor = _getLeftColor(i);
                    final isSelected = _selectedLeft == i;
                    final isMatched = widget.session.userMatches[i] != null;
                    return GestureDetector(
                      onTap: () => _tapLeft(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: EdgeInsets.only(bottom: 10.h),
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _blue.withValues(alpha: 0.08)
                              : isMatched
                                  ? _purple.withValues(alpha: 0.06)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: borderColor, width: isSelected ? 2 : 1.5),
                        ),
                        child: Text(pairs[i].left,
                            style: TextStyle(fontSize: 13.sp, color: _textPrimary, fontWeight: FontWeight.w500),
                            textAlign: TextAlign.center),
                      ),
                    );
                  }),
                ),
              ),
              SizedBox(width: 12.w),
              // Right column (shuffled)
              Expanded(
                child: Column(
                  children: List.generate(pairs.length, (shuffledIdx) {
                    final originalIdx = widget.session.shuffledRightIndices[shuffledIdx];
                    final borderColor = _getRightColor(shuffledIdx);
                    final isMatched = widget.session.userMatches.values.contains(originalIdx);
                    return GestureDetector(
                      onTap: () => _tapRight(shuffledIdx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: EdgeInsets.only(bottom: 10.h),
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: isMatched ? _purple.withValues(alpha: 0.06) : Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: borderColor, width: 1.5),
                        ),
                        child: Text(pairs[originalIdx].right,
                            style: TextStyle(fontSize: 13.sp, color: _textPrimary, fontWeight: FontWeight.w500),
                            textAlign: TextAlign.center),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}

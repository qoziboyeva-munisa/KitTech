import 'package:boilerplate/core/services/supabase_data_service.dart';
import 'package:boilerplate/features/gamification/data/models/gamification_models.dart';
import 'package:boilerplate/features/gamification/data/services/gamification_service.dart';
import 'package:boilerplate/features/quiz/data/models/quiz_models.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuizScreen extends StatefulWidget {
  final int lessonId;
  final String lessonTitle;
  const QuizScreen({super.key, required this.lessonId, required this.lessonTitle});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

enum _QuizState { loading, question, result }

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  static const Color _bg = Color(0xFFF8F9FF);
  static const Color _textPrimary = Color(0xFF030213);
  static const Color _textMuted = Color(0xFF707081);
  static const Color _blue = Color(0xFF2B7FFF);
  static const Color _green = Color(0xFF22c55e);
  static const Color _red = Color(0xFFef4444);
  static const Color _purple = Color(0xFF7B61FF);

  _QuizState _state = _QuizState.loading;
  late QuizSession _session;
  int _currentIndex = 0;
  int? _selectedSingle;
  Set<int> _selectedMultiple = {};
  bool _answered = false;
  int _pointsEarned = 0;
  List<BadgeDefinition> _newBadges = [];

  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _slideAnim = Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));
    _loadQuiz();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadQuiz() async {
    final questions = await SupabaseDataService.instance.getQuizForLesson(widget.lessonTitle);
    setState(() {
      _session = QuizSession(lessonId: widget.lessonId, questions: questions);
      _state = _QuizState.question;
    });
    _slideCtrl.forward(from: 0);
  }

  QuizQuestion get _currentQuestion => _session.questions[_currentIndex];

  void _selectSingle(int idx) {
    if (_answered) return;
    setState(() => _selectedSingle = idx);
  }

  void _toggleMultiple(int idx) {
    if (_answered) return;
    setState(() {
      if (_selectedMultiple.contains(idx)) {
        _selectedMultiple.remove(idx);
      } else {
        _selectedMultiple.add(idx);
      }
    });
  }

  Future<void> _next() async {
    final q = _currentQuestion;
    dynamic userAnswer;
    if (q.type == QuestionType.singleChoice) {
      if (_selectedSingle == null) return;
      userAnswer = _selectedSingle;
    } else {
      if (_selectedMultiple.isEmpty) return;
      userAnswer = _selectedMultiple.toList()..sort();
    }
    _session.setAnswer(q.id, userAnswer);

    if (_currentIndex < _session.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedSingle = null;
        _selectedMultiple = {};
        _answered = false;
      });
      _slideCtrl.forward(from: 0);
    } else {
      await _submitQuiz();
    }
  }

  Future<void> _submitQuiz() async {
    final svc = GamificationService();
    final pts = _session.pointsEarned;
    await svc.awardQuizPoints(_session.score, _session.questions.length);
    await svc.saveQuizResult(widget.lessonId, _session.score, _session.questions.length, pts);
    final newBadges = await svc.checkAndAwardBadges();
    setState(() {
      _pointsEarned = pts;
      _newBadges = newBadges;
      _state = _QuizState.result;
    });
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
          tr('quiz_title'),
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: _textPrimary),
        ),
        centerTitle: true,
      ),
      body: _state == _QuizState.loading
          ? const Center(child: CircularProgressIndicator(color: _blue))
          : _state == _QuizState.question
              ? _buildQuestion()
              : _buildResult(),
    );
  }

  Widget _buildQuestion() {
    final total = _session.questions.length;
    final progress = (_currentIndex + 1) / total;
    final q = _currentQuestion;

    return Column(
      children: [
        // Progress bar
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('quiz_question_label', namedArgs: {'n': (_currentIndex + 1).toString(), 'total': total.toString()}),
                style: TextStyle(fontSize: 13.sp, color: _textMuted, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: const Color(0xFFE5E7EB),
                  valueColor: const AlwaysStoppedAnimation<Color>(_blue),
                  minHeight: 6.h,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        // Question card + options
        Expanded(
          child: SlideTransition(
            position: _slideAnim,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.r),
                    decoration: BoxDecoration(
                      color: _blue.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: _blue.withValues(alpha: 0.15), width: 1.5),
                    ),
                    child: Text(
                      q.question,
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: _textPrimary, height: 1.4),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    q.type == QuestionType.singleChoice ? tr('quiz_select_one') : tr('quiz_select_many'),
                    style: TextStyle(fontSize: 12.sp, color: _textMuted),
                  ),
                  SizedBox(height: 12.h),
                  // Options
                  ...List.generate(q.options.length, (i) {
                    final isSelectedSingle = q.type == QuestionType.singleChoice && _selectedSingle == i;
                    final isSelectedMulti = q.type == QuestionType.multipleChoice && _selectedMultiple.contains(i);
                    final isSelected = isSelectedSingle || isSelectedMulti;
                    return _OptionTile(
                      label: q.options[i],
                      index: i,
                      isSelected: isSelected,
                      isMultiple: q.type == QuestionType.multipleChoice,
                      onTap: () => q.type == QuestionType.singleChoice ? _selectSingle(i) : _toggleMultiple(i),
                    );
                  }),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        ),
        // Next / Submit button
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 32.h),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final hasAnswer = _currentQuestion.type == QuestionType.singleChoice
                    ? _selectedSingle != null
                    : _selectedMultiple.isNotEmpty;
                if (hasAnswer) _next();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                elevation: 0,
              ),
              child: Text(
                _currentIndex < _session.questions.length - 1 ? tr('quiz_next') : tr('quiz_submit'),
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    final score = _session.score;
    final total = _session.questions.length;
    final isPerfect = score == total;
    final color = isPerfect ? _green : score >= 2 ? _blue : _red;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          SizedBox(height: 24.h),
          // Score circle
          Container(
            width: 120.w,
            height: 120.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.12),
              border: Border.all(color: color, width: 3),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$score/$total', style: TextStyle(fontSize: 32.sp, fontWeight: FontWeight.bold, color: color)),
                Text(tr('quiz_result_title'), style: TextStyle(fontSize: 12.sp, color: _textMuted)),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            tr('quiz_score', namedArgs: {'score': score.toString(), 'total': total.toString()}),
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: _textPrimary),
          ),
          SizedBox(height: 8.h),
          if (_pointsEarned > 0)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: _green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: _green.withValues(alpha: 0.3)),
              ),
              child: Text(
                tr('quiz_points_earned', namedArgs: {'pts': _pointsEarned.toString()}),
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: _green),
              ),
            ),
          SizedBox(height: 24.h),
          // Per-question breakdown
          ...List.generate(_session.questions.length, (i) {
            final q = _session.questions[i];
            final correct = _session.isCorrect(q);
            return Container(
              margin: EdgeInsets.only(bottom: 10.h),
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: correct ? _green.withValues(alpha: 0.3) : _red.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: correct ? _green : _red,
                    size: 20.sp,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      q.question,
                      style: TextStyle(fontSize: 13.sp, color: _textPrimary, fontWeight: FontWeight.w500),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }),
          // New badges
          if (_newBadges.isNotEmpty) ...[
            SizedBox(height: 16.h),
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
                  Text('🎉 Yangi nishon!', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: _purple)),
                  SizedBox(height: 8.h),
                  ..._newBadges.map((b) => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(b.icon, color: b.color, size: 18.sp),
                      SizedBox(width: 6.w),
                      Text(tr(b.titleKey), style: TextStyle(fontSize: 13.sp, color: _textPrimary, fontWeight: FontWeight.w600)),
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
              child: Text(tr('quiz_back'), style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
            ),
          ),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final int index;
  final bool isSelected;
  final bool isMultiple;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.index,
    required this.isSelected,
    required this.isMultiple,
    required this.onTap,
  });

  static const Color _blue = Color(0xFF2B7FFF);
  static const Color _textPrimary = Color(0xFF030213);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: isSelected ? _blue.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? _blue : const Color(0xFFE5E7EB),
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 22.w,
              height: 22.w,
              decoration: BoxDecoration(
                shape: isMultiple ? BoxShape.rectangle : BoxShape.circle,
                borderRadius: isMultiple ? BorderRadius.circular(5.r) : null,
                color: isSelected ? _blue : Colors.transparent,
                border: Border.all(
                  color: isSelected ? _blue : const Color(0xFFD1D5DB),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Icon(Icons.check_rounded, color: Colors.white, size: 14.sp)
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: _textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

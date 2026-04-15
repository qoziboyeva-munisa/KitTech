import 'dart:convert';

enum QuestionType { singleChoice, multipleChoice }

class QuizQuestion {
  final int id;
  final String lessonTitle;
  final String question;
  final QuestionType type;
  final List<String> options;
  final dynamic answer; // int for single, List<int> for multiple

  const QuizQuestion({
    required this.id,
    required this.lessonTitle,
    required this.question,
    required this.type,
    required this.options,
    required this.answer,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final type = json['type'] == 'multipleChoice'
        ? QuestionType.multipleChoice
        : QuestionType.singleChoice;
    final optionsList =
        (jsonDecode(json['options'] as String) as List).cast<String>();
    final rawAnswer = jsonDecode(json['answer'] as String);
    dynamic answer;
    if (type == QuestionType.multipleChoice) {
      answer = (rawAnswer as List).cast<int>();
    } else {
      answer = rawAnswer as int;
    }
    return QuizQuestion(
      id: json['id'] as int,
      lessonTitle: json['lessonTitle'] as String,
      question: json['question'] as String,
      type: type,
      options: optionsList,
      answer: answer,
    );
  }

  /// Parses a row returned directly from Supabase (JSONB columns come as
  /// native Dart types — no jsonDecode needed).
  factory QuizQuestion.fromSupabase(Map<String, dynamic> json) {
    final type = json['type'] == 'multipleChoice'
        ? QuestionType.multipleChoice
        : QuestionType.singleChoice;
    final optionsList = (json['options'] as List).cast<String>();
    final rawAnswer = json['answer'];
    dynamic answer;
    if (type == QuestionType.multipleChoice) {
      answer = (rawAnswer as List).map((e) => (e as num).toInt()).toList();
    } else {
      answer = (rawAnswer as num).toInt();
    }
    return QuizQuestion(
      id: (json['id'] as num).toInt(),
      lessonTitle: json['lesson_title'] as String,
      question: json['question'] as String,
      type: type,
      options: optionsList,
      answer: answer,
    );
  }

  bool isCorrect(dynamic userAnswer) {
    if (type == QuestionType.singleChoice) {
      return userAnswer == answer;
    } else {
      if (userAnswer is! List<int>) return false;
      final correctSet = Set<int>.from(answer as List<int>);
      final userSet = Set<int>.from(userAnswer);
      return correctSet.length == userSet.length &&
          correctSet.containsAll(userSet);
    }
  }
}

class QuizSession {
  final int lessonId;
  final List<QuizQuestion> questions;
  final Map<int, dynamic> userAnswers = {};

  QuizSession({required this.lessonId, required this.questions});

  void setAnswer(int questionId, dynamic answer) {
    userAnswers[questionId] = answer;
  }

  bool isCorrect(QuizQuestion q) => q.isCorrect(userAnswers[q.id]);

  int get score => questions.where((q) => isCorrect(q)).length;

  int get pointsEarned {
    final s = score;
    if (s == questions.length && s > 0) return 20;
    if (s >= 2) return 15;
    if (s >= 1) return 10;
    return 0;
  }
}

class QuizResult {
  final int id;
  final int lessonId;
  final int score;
  final int totalQ;
  final int pointsEarned;
  final DateTime takenAt;

  const QuizResult({
    required this.id,
    required this.lessonId,
    required this.score,
    required this.totalQ,
    required this.pointsEarned,
    required this.takenAt,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) => QuizResult(
        id: json['id'] as int,
        lessonId: json['lessonId'] as int,
        score: json['score'] as int,
        totalQ: json['totalQ'] as int,
        pointsEarned: json['pointsEarned'] as int,
        takenAt: DateTime.parse(json['takenAt'] as String),
      );
}

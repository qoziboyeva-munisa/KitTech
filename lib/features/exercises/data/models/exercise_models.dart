import 'dart:convert';
import 'dart:math';

enum ExerciseType { ordering, matching }

class MatchingPair {
  final String left;
  final String right;
  const MatchingPair({required this.left, required this.right});
  factory MatchingPair.fromJson(Map<String, dynamic> json) =>
      MatchingPair(left: json['left'] as String, right: json['right'] as String);
}

class OrderingData {
  final String prompt;
  final List<String> items;
  const OrderingData({required this.prompt, required this.items});
  factory OrderingData.fromJson(Map<String, dynamic> json) => OrderingData(
        prompt: json['prompt'] as String,
        items: (json['items'] as List).cast<String>(),
      );
}

class MatchingData {
  final String prompt;
  final List<MatchingPair> pairs;
  const MatchingData({required this.prompt, required this.pairs});
  factory MatchingData.fromJson(Map<String, dynamic> json) => MatchingData(
        prompt: json['prompt'] as String,
        pairs: (json['pairs'] as List)
            .map((p) => MatchingPair.fromJson(p as Map<String, dynamic>))
            .toList(),
      );
}

class Exercise {
  final int id;
  final String lessonTitle;
  final ExerciseType type;
  final String title;
  final dynamic data; // OrderingData or MatchingData

  const Exercise({
    required this.id,
    required this.lessonTitle,
    required this.type,
    required this.title,
    required this.data,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    final type = json['type'] == 'matching'
        ? ExerciseType.matching
        : ExerciseType.ordering;
    final dataMap = jsonDecode(json['data'] as String) as Map<String, dynamic>;
    final dynamic parsedData = type == ExerciseType.matching
        ? MatchingData.fromJson(dataMap)
        : OrderingData.fromJson(dataMap);
    return Exercise(
      id: json['id'] as int,
      lessonTitle: json['lessonTitle'] as String,
      type: type,
      title: json['title'] as String,
      data: parsedData,
    );
  }

  /// Parses a row returned directly from Supabase (JSONB data column comes as
  /// a native Map — no jsonDecode needed).
  factory Exercise.fromSupabase(Map<String, dynamic> json) {
    final type = json['type'] == 'matching'
        ? ExerciseType.matching
        : ExerciseType.ordering;
    final dataMap = json['data'] as Map<String, dynamic>;
    final dynamic parsedData = type == ExerciseType.matching
        ? MatchingData.fromJson(dataMap)
        : OrderingData.fromJson(dataMap);
    return Exercise(
      id: (json['id'] as num).toInt(),
      lessonTitle: json['lesson_title'] as String,
      type: type,
      title: json['title'] as String,
      data: parsedData,
    );
  }
}

class ExerciseSession {
  final Exercise exercise;
  // For ordering: current permutation of item indices
  late List<int> userOrder;
  // For matching: leftIndex → rightIndex (shuffled)
  late Map<int, int?> userMatches;
  // For matching: shuffled indices of right column
  late List<int> shuffledRightIndices;

  bool passed = false;

  ExerciseSession(this.exercise) {
    if (exercise.type == ExerciseType.ordering) {
      final count = (exercise.data as OrderingData).items.length;
      userOrder = List.generate(count, (i) => i)..shuffle(Random(12));
    } else {
      final count = (exercise.data as MatchingData).pairs.length;
      userMatches = {for (int i = 0; i < count; i++) i: null};
      shuffledRightIndices = List.generate(count, (i) => i)..shuffle(Random(34));
    }
  }

  bool checkOrdering() {
    for (int i = 0; i < userOrder.length; i++) {
      if (userOrder[i] != i) return false;
    }
    return true;
  }

  bool checkMatching() {
    for (final entry in userMatches.entries) {
      if (entry.value != entry.key) return false;
    }
    return true;
  }

  bool check() =>
      exercise.type == ExerciseType.ordering ? checkOrdering() : checkMatching();
}

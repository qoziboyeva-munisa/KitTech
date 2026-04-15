class LessonModel {
  final int id;
  final int gradeId;
  final String title;
  final String imageUrl;
  final String videoUrl;
  final List<LessonStage> stages;

  LessonModel({
    required this.id,
    required this.gradeId,
    required this.title,
    required this.imageUrl,
    required this.videoUrl,
    required this.stages,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'gradeId': gradeId,
      'title': title,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'stages': stages.map((stage) => stage.toJson()).toList(),
    };
  }

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    return LessonModel(
      id: json['id'] as int,
      gradeId: json['gradeId'] as int,
      title: json['title'] as String,
      imageUrl: json['imageUrl'] as String,
      videoUrl: json['videoUrl'] as String,
      stages: (json['stages'] as List)
          .map((stage) => LessonStage.fromJson(stage as Map<String, dynamic>))
          .toList(),
    );
  }
}

class LessonStage {
  final int id;
  final int lessonId;
  final int stageNumber;
  final String description;
  final String imageUrl;

  LessonStage({
    required this.id,
    required this.lessonId,
    required this.stageNumber,
    required this.description,
    required this.imageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lessonId': lessonId,
      'stageNumber': stageNumber,
      'description': description,
      'imageUrl': imageUrl,
    };
  }

  factory LessonStage.fromJson(Map<String, dynamic> json) {
    return LessonStage(
      id: json['id'] as int,
      lessonId: json['lessonId'] as int,
      stageNumber: json['stageNumber'] as int,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
    );
  }
}


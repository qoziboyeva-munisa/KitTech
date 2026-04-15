/// Model for shared products that students upload
class SharedProductModel {
  final int id;
  final String uploaderName;
  final int gradeId;
  final String gradeName;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime createdAt;
  final int likes;

  SharedProductModel({
    required this.id,
    required this.uploaderName,
    required this.gradeId,
    required this.gradeName,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.createdAt,
    this.likes = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uploaderName': uploaderName,
      'gradeId': gradeId,
      'gradeName': gradeName,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SharedProductModel.fromJson(Map<String, dynamic> json) {
    return SharedProductModel(
      id: json['id'] as int,
      uploaderName: json['uploaderName'] as String,
      gradeId: json['gradeId'] as int,
      gradeName: json['gradeName'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}


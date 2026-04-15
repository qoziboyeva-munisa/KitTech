/// Model for materials needed for origami lessons
class MaterialModel {
  final int id;
  final String name;
  final String imageUrl;
  final String description;
  final List<int> suitableGrades;
  final String categoryId; // used for filter chips

  MaterialModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.suitableGrades,
    this.categoryId = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'description': description,
      'suitableGrades': suitableGrades,
    };
  }

  factory MaterialModel.fromJson(Map<String, dynamic> json) {
    return MaterialModel(
      id: json['id'] as int,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
      description: json['description'] as String,
      suitableGrades: (json['suitableGrades'] as List).map((e) => e as int).toList(),
    );
  }
}


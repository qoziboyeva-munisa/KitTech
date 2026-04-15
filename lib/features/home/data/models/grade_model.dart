class GradeModel {
  final int id;
  final String name;
  final int number;

  GradeModel({
    required this.id,
    required this.name,
    required this.number,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'number': number,
    };
  }

  factory GradeModel.fromJson(Map<String, dynamic> json) {
    return GradeModel(
      id: json['id'] as int,
      name: json['name'] as String,
      number: json['number'] as int,
    );
  }
}


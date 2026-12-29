
class SubjectModel {
  final int? id;
  final String name;
  final String teacher;
  final String description;

  SubjectModel({
    this.id,
    required this.name,
    required this.teacher,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'teacher': teacher,
      'description': description,
    };
  }

  factory SubjectModel.fromMap(Map<String, dynamic> map) {
    return SubjectModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      teacher: map['teacher'] as String,
      description: map['description'] as String,
    );
  }
}

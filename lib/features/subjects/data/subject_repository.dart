
import '../../../core/database/database_helper.dart';
import '../domain/subject_model.dart';

class SubjectRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  // Add Subject
  Future<int> addSubject(SubjectModel subject) async {
    return await _databaseHelper.insertSubject(
      subject.toMap(),
    );
  }

  // Get All Subjects
  Future<List<SubjectModel>> getAllSubjects() async {
    final subjectMaps = await _databaseHelper.getSubjects();

    return subjectMaps
        .map((subjectMap) => SubjectModel.fromMap(subjectMap))
        .toList();
  }

  // Update Subject
  Future<int> updateSubject(SubjectModel subject) async {
    if (subject.id == null) {
      throw Exception('Subject ID is required for updating.');
    }

    return await _databaseHelper.updateSubject(
      subject.id!,
      subject.toMap(),
    );
  }

  // Delete Subject
  Future<int> deleteSubject(int id) async {
    return await _databaseHelper.deleteSubject(id);
  }
}


import '../../../core/database/database_helper.dart';
import '../domain/assignment_model.dart';

class AssignmentRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<int> addAssignment(AssignmentModel assignment) async {
    return await _databaseHelper.insertAssignment(
      assignment.toMap(),
    );
  }

  Future<List<AssignmentModel>> getAllAssignments() async {
    final assignmentMaps = await _databaseHelper.getAssignments();

    return assignmentMaps
        .map((assignmentMap) => AssignmentModel.fromMap(assignmentMap))
        .toList();
  }

  Future<int> updateAssignment(AssignmentModel assignment) async {
    if (assignment.id == null) {
      throw Exception('Assignment ID is required for updating.');
    }

    return await _databaseHelper.updateAssignment(
      assignment.id!,
      assignment.toMap(),
    );
  }

  Future<int> deleteAssignment(int id) async {
    return await _databaseHelper.deleteAssignment(id);
  }
}

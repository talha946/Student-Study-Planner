import '../../../core/database/database_helper.dart';
import '../domain/progress_model.dart';

class ProgressRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<ProgressModel> getProgress() async {
    // Get all tasks and assignments from database
    final tasks = await _databaseHelper.getTasks();
    final assignments = await _databaseHelper.getAssignments();

    // Count completed tasks
    final completedTasks =
        tasks.where((task) => task['isCompleted'] == 1).length;

    // Count completed assignments
    final completedAssignments =
        assignments.where(
              (assignment) => assignment['isCompleted'] == 1,
        ).length;

    return ProgressModel(
      totalTasks: tasks.length,
      completedTasks: completedTasks,
      pendingTasks: tasks.length - completedTasks,

      totalAssignments: assignments.length,
      completedAssignments: completedAssignments,
      pendingAssignments: assignments.length - completedAssignments,
    );
  }
}
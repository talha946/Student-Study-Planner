
import '../../../core/database/database_helper.dart';

class DashboardRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<Map<String, dynamic>> getDashboardData() async {
    final tasks = await _databaseHelper.getTasks();
    final assignments = await _databaseHelper.getAssignments();

    final completedTasks =
        tasks.where((task) => task['isCompleted'] == 1).length;

    final completedAssignments = assignments
        .where((assignment) => assignment['isCompleted'] == 1)
        .length;

    final totalItems = tasks.length + assignments.length;
    final completedItems = completedTasks + completedAssignments;

    final progress = totalItems == 0
        ? 0.0
        : completedItems / totalItems;

    return {
      'totalTasks': tasks.length,
      'completedTasks': completedTasks,
      'totalAssignments': assignments.length,
      'completedAssignments': completedAssignments,
      'progress': progress,
      'tasks': tasks,
    };
  }
}

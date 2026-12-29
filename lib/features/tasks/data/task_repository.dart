
import '../../../core/database/database_helper.dart';
import '../domain/task_model.dart';

class TaskRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  // Add new task
  Future<int> addTask(TaskModel task) async {
    return await _databaseHelper.insertTask(task.toMap());
  }

  // Get all tasks
  Future<List<TaskModel>> getAllTasks() async {
    final taskMaps = await _databaseHelper.getTasks();

    return taskMaps
        .map((taskMap) => TaskModel.fromMap(taskMap))
        .toList();
  }

  // Update task
  Future<int> updateTask(TaskModel task) async {
    if (task.id == null) {
      throw Exception('Task ID is required for updating.');
    }

    return await _databaseHelper.updateTask(
      task.id!,
      task.toMap(),
    );
  }

  // Delete task
  Future<int> deleteTask(int id) async {
    return await _databaseHelper.deleteTask(id);
  }
}

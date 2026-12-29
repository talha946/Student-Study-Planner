
import '../../../core/database/database_helper.dart';
import '../domain/schedule_model.dart';

class ScheduleRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<int> addSchedule(ScheduleModel schedule) async {
    return await _databaseHelper.insertSchedule(schedule.toMap());
  }

  Future<List<ScheduleModel>> getAllSchedules() async {
    final scheduleMaps = await _databaseHelper.getSchedules();

    return scheduleMaps
        .map((scheduleMap) => ScheduleModel.fromMap(scheduleMap))
        .toList();
  }

  Future<int> updateSchedule(ScheduleModel schedule) async {
    if (schedule.id == null) {
      throw Exception('Schedule ID is required for updating.');
    }

    return await _databaseHelper.updateSchedule(
      schedule.id!,
      schedule.toMap(),
    );
  }

  Future<int> deleteSchedule(int id) async {
    return await _databaseHelper.deleteSchedule(id);
  }
}

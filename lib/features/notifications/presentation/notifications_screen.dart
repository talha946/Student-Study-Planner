
import 'package:flutter/material.dart';

import '../../tasks/data/task_repository.dart';
import '../../tasks/domain/task_model.dart';
import '../../assignments/data/assignment_repository.dart';
import '../../assignments/domain/assignment_model.dart';
import '../../schedule/data/schedule_repository.dart';
import '../../schedule/domain/schedule_model.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final TaskRepository _taskRepository = TaskRepository();
  final AssignmentRepository _assignmentRepository =
  AssignmentRepository();
  final ScheduleRepository _scheduleRepository =
  ScheduleRepository();

  List<TaskModel> _tasks = [];
  List<AssignmentModel> _assignments = [];
  List<ScheduleModel> _schedules = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _taskRepository.getAllTasks(),
        _assignmentRepository.getAllAssignments(),
        _scheduleRepository.getAllSchedules(),
      ]);

      if (!mounted) return;

      setState(() {
        _tasks = results[0] as List<TaskModel>;
        _assignments = results[1] as List<AssignmentModel>;
        _schedules = results[2] as List<ScheduleModel>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to load notifications.';
        _isLoading = false;
      });
    }
  }

  DateTime? _parseTaskDate(String date) {
    try {
      return DateTime.parse(date);
    } catch (_) {
      return null;
    }
  }

  String _getDateStatus(DateTime dueDate) {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
    );

    if (dueDay.isBefore(today)) {
      return 'Overdue';
    } else if (dueDay.isAtSameMomentAs(today)) {
      return 'Due Today';
    } else {
      return 'Upcoming';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Overdue':
        return Colors.red;
      case 'Due Today':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  bool _isTodaySchedule(String day) {
    final today = DateTime.now();

    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return day.toLowerCase() ==
        weekdays[today.weekday - 1].toLowerCase();
  }

  Widget _buildSectionHeading(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 20,
        bottom: 10,
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskNotifications() {
    final pendingTasks = _tasks
        .where((task) => !task.isCompleted)
        .toList();

    pendingTasks.sort((a, b) {
      final dateA = _parseTaskDate(a.dueDate);
      final dateB = _parseTaskDate(b.dueDate);

      if (dateA == null) return 1;
      if (dateB == null) return -1;

      return dateA.compareTo(dateB);
    });

    if (pendingTasks.isEmpty) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.check_circle_outline),
          title: Text('No pending tasks'),
          subtitle: Text('You have completed all your tasks.'),
        ),
      );
    }

    return Column(
      children: pendingTasks.map((task) {
        final dueDate = _parseTaskDate(task.dueDate);
        final status = dueDate == null
            ? 'Upcoming'
            : _getDateStatus(dueDate);

        return Card(
          child: ListTile(
            leading: const Icon(Icons.task_alt),
            title: Text(task.title),
            subtitle: Text(
              dueDate == null
                  ? 'Due date: ${task.dueDate}'
                  : 'Due: ${task.dueDate}',
            ),
            trailing: Text(
              status,
              style: TextStyle(
                color: _getStatusColor(status),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAssignmentNotifications() {
    final pendingAssignments = _assignments
        .where((assignment) => !assignment.isCompleted)
        .toList();

    pendingAssignments.sort(
          (a, b) => a.dueDate.compareTo(b.dueDate),
    );

    if (pendingAssignments.isEmpty) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.check_circle_outline),
          title: Text('No pending assignments'),
          subtitle: Text('You have no incomplete assignments.'),
        ),
      );
    }

    return Column(
      children: pendingAssignments.map((assignment) {
        final status = _getDateStatus(assignment.dueDate);

        return Card(
          child: ListTile(
            leading: const Icon(Icons.assignment_outlined),
            title: Text(assignment.title),
            subtitle: Text(
              '${assignment.subject}\n'
                  'Due: ${assignment.dueDate.day}/'
                  '${assignment.dueDate.month}/'
                  '${assignment.dueDate.year}',
            ),
            isThreeLine: true,
            trailing: Text(
              status,
              style: TextStyle(
                color: _getStatusColor(status),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildScheduleNotifications() {
    final todaySchedules = _schedules
        .where((schedule) => _isTodaySchedule(schedule.day))
        .toList();

    if (todaySchedules.isEmpty) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.event_available),
          title: Text('No classes scheduled today'),
          subtitle: Text('Enjoy your free time!'),
        ),
      );
    }

    return Column(
      children: todaySchedules.map((schedule) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.school_outlined),
            title: Text(schedule.subject),
            subtitle: Text(
              '${schedule.startTime} - ${schedule.endTime}\n'
                  'Room: ${schedule.room}',
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.notifications_active_outlined),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadNotifications,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : _errorMessage != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 45,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            Text(_errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadNotifications,
              child: const Text('Try Again'),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _loadNotifications,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Stay updated with your study activities.',
              style: TextStyle(fontSize: 14),
            ),

            _buildSectionHeading(
              'Task Reminders',
              Icons.task_alt,
            ),
            _buildTaskNotifications(),

            _buildSectionHeading(
              'Assignment Reminders',
              Icons.assignment_outlined,
            ),
            _buildAssignmentNotifications(),

            _buildSectionHeading(
              "Today's Study Schedule",
              Icons.calendar_month,
            ),
            _buildScheduleNotifications(),

            const SizedBox(height: 20),
            const Center(
              child: Text(
                'Stay organized and keep learning!',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

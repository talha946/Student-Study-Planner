
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../authentication/presentation/login_screen.dart';
import '../../authentication/presentation/profile_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../data/dashboard_repository.dart';
import '../../tasks/presentation/tasks_screen.dart';
import '../../schedule/presentation/schedule_screen.dart';
import '../../assignments/presentation/assignments_screen.dart';
import '../../subjects/presentation/subjects_screen.dart';
import '../../progress/presentation/progress_screen.dart';
import '../../settings/presentation/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardRepository _repository = DashboardRepository();

  late Future<Map<String, dynamic>> _dashboardFuture;

  String _userName = 'Student';

  @override
  void initState() {
    super.initState();
    _loadDashboard();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _userName = prefs.getString('userName') ?? 'Student';
    });
  }

  void _loadDashboard() {
    _dashboardFuture = _repository.getDashboardData();
  }

  Future<void> _refreshDashboard() async {
    setState(() {
      _loadDashboard();
    });

    try {
      await _dashboardFuture;
      await _loadUserName();
    } catch (_) {
      // FutureBuilder will display the error.
    }
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );

    if (!mounted) return;

    await _loadUserName();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await _logout();
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('isLoggedIn');
    await prefs.remove('userId');
    await prefs.remove('userName');
    await prefs.remove('userEmail');

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  Future<void> _openScreen(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => screen,
      ),
    );

    if (!mounted) return;

    await _refreshDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Study Planner',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              _openScreen(const NotificationsScreen());
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            tooltip: 'My Profile',
            onPressed: _openProfile,
            icon: const Icon(Icons.account_circle_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              _openScreen(const SettingsScreen());
            },
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),

      body: FutureBuilder<Map<String, dynamic>>(
        future: _dashboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoadingIndicator(
              message: 'Loading dashboard...',
            );
          }

          if (snapshot.hasError) {
            return AppEmptyState(
              title: 'Unable to Load Dashboard',
              message:
              'Something went wrong while loading your dashboard. Please try again.',
              icon: Icons.error_outline,
              buttonText: 'Try Again',
              onButtonPressed: _refreshDashboard,
            );
          }

          if (!snapshot.hasData) {
            return const AppEmptyState(
              title: 'No Dashboard Data',
              message: 'Dashboard information is not available.',
              icon: Icons.dashboard_outlined,
            );
          }

          final data = snapshot.data!;

          final totalTasks = (data['totalTasks'] as num).toInt();
          final completedTasks =
          (data['completedTasks'] as num).toInt();

          final pendingTasks = totalTasks - completedTasks;

          final rawProgress = (data['progress'] as num).toDouble();
          final progress = rawProgress.clamp(0.0, 1.0);

          final tasks =
          data['tasks'] as List<Map<String, dynamic>>;

          final today = DateTime.now();

          final todayTasks = tasks.where((task) {
            try {
              final dueDate =
              DateTime.parse(task['dueDate'] as String);

              return dueDate.year == today.year &&
                  dueDate.month == today.month &&
                  dueDate.day == today.day;
            } catch (_) {
              return false;
            }
          }).toList();

          return RefreshIndicator(
            onRefresh: _refreshDashboard,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_getGreeting()}, $_userName! 👋',
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "Let's make today productive.",
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 25),

                  const AppSectionHeading(
                    title: 'Task Overview',
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Total Tasks',
                          '$totalTasks',
                          Icons.task_alt,
                          primaryColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatCard(
                          'Completed',
                          '$completedTasks',
                          Icons.check_circle_outline,
                          AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatCard(
                          'Pending',
                          '$pendingTasks',
                          Icons.pending_actions,
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  const AppSectionHeading(
                    title: 'Study Progress',
                  ),

                  const SizedBox(height: 12),

                  Card(
                    color: Colors.white,
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Overall Completion'),
                              Text(
                                '${(progress * 100).toStringAsFixed(0)}%',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 10,
                              backgroundColor:
                              const Color(0xFFE2E8F0),
                              color: primaryColor,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            totalTasks == 0
                                ? 'Add tasks to start tracking your progress.'
                                : 'Keep going! You are doing great.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                _openScreen(
                                  const ProgressScreen(),
                                );
                              },
                              child: const Text('View Details'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  Row(
                    children: [
                      const Expanded(
                        child: AppSectionHeading(
                          title: "Today's Tasks",
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          _openScreen(const TasksScreen());
                        },
                        child: const Text('View All'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  if (todayTasks.isEmpty)
                    const AppEmptyState(
                      title: 'No Tasks Due Today',
                      message:
                      'Enjoy your day or add a new task to stay productive.',
                      icon: Icons.event_available,
                    )
                  else
                    ...todayTasks.map((task) {
                      return _buildTaskTile(
                        task['title'] as String,
                        task['dueDate'] as String,
                        task['isCompleted'] == 1,
                        primaryColor,
                      );
                    }),

                  const SizedBox(height: 28),

                  const AppSectionHeading(
                    title: 'Quick Access',
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickAccess(
                          'My Tasks',
                          Icons.checklist_rounded,
                          primaryColor,
                              () => _openScreen(
                            const TasksScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildQuickAccess(
                          'Schedule',
                          Icons.calendar_month_rounded,
                          AppColors.secondary,
                              () => _openScreen(
                            const ScheduleScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickAccess(
                          'Assignments',
                          Icons.assignment_rounded,
                          primaryColor,
                              () => _openScreen(
                            const AssignmentsScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildQuickAccess(
                          'Subjects',
                          Icons.menu_book_rounded,
                          AppColors.secondary,
                              () => _openScreen(
                            const SubjectsScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickAccess(
                          'My Progress',
                          Icons.trending_up_rounded,
                          primaryColor,
                              () => _openScreen(
                            const ProgressScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Card(
      color: color.withValues(alpha: 0.08),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 16,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 26,
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskTile(
      String title,
      String dueDate,
      bool isCompleted,
      Color primaryColor,
      ) {
    String formattedDate = dueDate;

    try {
      final date = DateTime.parse(dueDate);
      formattedDate = '${date.day}/${date.month}/${date.year}';
    } catch (_) {}

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 5,
        ),
        leading: Icon(
          isCompleted
              ? Icons.check_circle
              : Icons.task_alt,
          color: isCompleted
              ? AppColors.success
              : primaryColor,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            decoration: isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
        subtitle: Text(
          'Due: $formattedDate',
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        trailing: Text(
          isCompleted ? 'Done' : 'Pending',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isCompleted
                ? AppColors.success
                : Colors.orange,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAccess(
      String title,
      IconData icon,
      Color color,
      VoidCallback onTap,
      ) {
    return Card(
      color: color.withValues(alpha: 0.08),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(
                icon,
                color: color,
                size: 32,
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';

import '../../../core/widgets/common_widgets.dart';
import '../data/progress_repository.dart';
import '../domain/progress_model.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final ProgressRepository _repository = ProgressRepository();

  late Future<ProgressModel> _progressFuture;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  void _loadProgress() {
    _progressFuture = _repository.getProgress();
  }

  Future<void> _refreshProgress() async {
    setState(() {
      _loadProgress();
    });

    try {
      await _progressFuture;
    } catch (_) {
      // FutureBuilder will display the error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Progress'),
        actions: [
          IconButton(
            onPressed: _refreshProgress,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<ProgressModel>(
        future: _progressFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoadingIndicator(
              message: 'Loading your progress...',
            );
          }

          if (snapshot.hasError) {
            return AppEmptyState(
              title: 'Unable to Load Progress',
              message:
              'Something went wrong while loading your progress. Please try again.',
              icon: Icons.error_outline,
              buttonText: 'Try Again',
              onButtonPressed: _refreshProgress,
            );
          }

          if (!snapshot.hasData) {
            return const AppEmptyState(
              title: 'No Progress Data',
              message: 'No progress data is available yet.',
              icon: Icons.analytics_outlined,
            );
          }

          final progress = snapshot.data!;

          final totalItems =
              progress.totalTasks + progress.totalAssignments;

          final completedItems =
              progress.completedTasks +
                  progress.completedAssignments;

          return RefreshIndicator(
            onRefresh: _refreshProgress,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _buildOverallCard(
                  progress,
                  primaryColor,
                  totalItems,
                  completedItems,
                ),

                const SizedBox(height: 16),

                _buildInsightCard(progress, totalItems),

                const SizedBox(height: 24),

                const AppSectionHeading(
                  title: 'Tasks Progress',
                  subtitle: 'Track your completed and pending tasks',
                ),

                const SizedBox(height: 12),

                _buildProgressCard(
                  title: 'Tasks',
                  icon: Icons.task_alt,
                  total: progress.totalTasks,
                  completed: progress.completedTasks,
                  pending: progress.pendingTasks,
                  percentage: progress.taskPercentage,
                  color: primaryColor,
                ),

                const SizedBox(height: 20),

                const AppSectionHeading(
                  title: 'Assignments Progress',
                  subtitle: 'Track your assignment completion',
                ),

                const SizedBox(height: 12),

                _buildProgressCard(
                  title: 'Assignments',
                  icon: Icons.assignment,
                  total: progress.totalAssignments,
                  completed: progress.completedAssignments,
                  pending: progress.pendingAssignments,
                  percentage: progress.assignmentPercentage,
                  color: Colors.orange,
                ),

                const SizedBox(height: 20),

                _buildSummaryCard(
                  totalItems,
                  completedItems,
                  progress.pendingTasks +
                      progress.pendingAssignments,
                  primaryColor,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Overall progress card.
  Widget _buildOverallCard(
      ProgressModel progress,
      Color primaryColor,
      int totalItems,
      int completedItems,
      ) {
    final percentage =
    progress.overallPercentage.clamp(0.0, 1.0).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Overall Completion',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 145,
              width: 145,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: percentage,
                    strokeWidth: 13,
                    backgroundColor: Colors.grey.shade300,
                    color: primaryColor,
                    strokeCap: StrokeCap.round,
                  ),

                  Center(
                    child: Text(
                      '${(percentage * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Text(
              '$completedItems out of $totalItems items completed',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Motivational insight card.
  Widget _buildInsightCard(
      ProgressModel progress,
      int totalItems,
      ) {
    final percentage =
    progress.overallPercentage.clamp(0.0, 1.0);

    String message;
    IconData icon;
    Color color;

    if (totalItems == 0) {
      message = 'Start by adding your first task or assignment!';
      icon = Icons.lightbulb_outline;
      color = Colors.orange;
    } else if (percentage >= 1.0) {
      message = 'Excellent! You have completed everything.';
      icon = Icons.emoji_events;
      color = Colors.green;
    } else if (percentage >= 0.7) {
      message = 'Great progress! You are almost there.';
      icon = Icons.trending_up;
      color = Colors.green;
    } else if (percentage >= 0.4) {
      message = 'Good work! Keep going and stay consistent.';
      icon = Icons.thumb_up_alt_outlined;
      color = Colors.blue;
    } else {
      message = 'Keep working! Every completed item counts.';
      icon = Icons.flag_outlined;
      color = Colors.orange;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Progress Insight',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Individual task or assignment progress card.
  Widget _buildProgressCard({
    required String title,
    required IconData icon,
    required int total,
    required int completed,
    required int pending,
    required double percentage,
    required Color color,
  }) {
    final safePercentage =
    percentage.clamp(0.0, 1.0).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 10),

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            LinearProgressIndicator(
              value: safePercentage,
              minHeight: 10,
              backgroundColor: Colors.grey.shade300,
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),

            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCount('Total', total),
                _buildCount('Completed', completed),
                _buildCount('Pending', pending),
              ],
            ),

            const SizedBox(height: 14),

            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${(safePercentage * 100).toStringAsFixed(0)}% completed',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Overall summary card.
  Widget _buildSummaryCard(
      int total,
      int completed,
      int pending,
      Color primaryColor,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppSectionHeading(
              title: 'Progress Summary',
            ),

            const SizedBox(height: 16),

            _buildSummaryRow(
              'Total Items',
              total,
              Icons.list_alt,
              primaryColor,
            ),

            const Divider(height: 22),

            _buildSummaryRow(
              'Completed Items',
              completed,
              Icons.check_circle_outline,
              Colors.green,
            ),

            const Divider(height: 22),

            _buildSummaryRow(
              'Pending Items',
              pending,
              Icons.pending_actions,
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  // Summary row.
  Widget _buildSummaryRow(
      String label,
      int value,
      IconData icon,
      Color color,
      ) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 12),

        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14),
          ),
        ),

        Text(
          '$value',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Count display.
  Widget _buildCount(String label, int value) {
    return Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}


class ProgressModel {
  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;

  final int totalAssignments;
  final int completedAssignments;
  final int pendingAssignments;

  const ProgressModel({
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.totalAssignments,
    required this.completedAssignments,
    required this.pendingAssignments,
  });

  double get taskPercentage {
    if (totalTasks == 0) return 0;
    return completedTasks / totalTasks;
  }

  double get assignmentPercentage {
    if (totalAssignments == 0) return 0;
    return completedAssignments / totalAssignments;
  }

  double get overallPercentage {
    final total = totalTasks + totalAssignments;

    if (total == 0) return 0;

    final completed = completedTasks + completedAssignments;

    return completed / total;
  }
}

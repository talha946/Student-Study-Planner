
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../data/task_repository.dart';
import '../domain/task_model.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TaskRepository _repository = TaskRepository();
  final TextEditingController searchController =
  TextEditingController();

  List<TaskModel> tasks = [];
  bool isLoading = true;

  String selectedFilter = 'All';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // FILTER TASKS BY STATUS AND SEARCH QUERY
  List<TaskModel> get filteredTasks {
    List<TaskModel> result = tasks;

    if (selectedFilter == 'Pending') {
      result = result.where((task) => !task.isCompleted).toList();
    } else if (selectedFilter == 'Completed') {
      result = result.where((task) => task.isCompleted).toList();
    }

    if (searchQuery.isNotEmpty) {
      result = result.where((task) {
        return task.title.toLowerCase().contains(searchQuery) ||
            task.description.toLowerCase().contains(searchQuery);
      }).toList();
    }

    return result;
  }

  // LOAD TASKS FROM SQLITE
  Future<void> loadTasks() async {
    try {
      final result = await _repository.getAllTasks();

      if (!mounted) return;

      setState(() {
        tasks = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading tasks: $e')),
      );
    }
  }

  // SAVE NEW OR UPDATED TASK
  Future<void> saveTask(
      TaskModel? existingTask,
      String title,
      String description,
      String dueDate,
      ) async {
    if (existingTask == null) {
      final newTask = TaskModel(
        title: title,
        description: description,
        dueDate: dueDate,
      );

      await _repository.addTask(newTask);
    } else {
      final updatedTask = TaskModel(
        id: existingTask.id,
        title: title,
        description: description,
        dueDate: dueDate,
        isCompleted: existingTask.isCompleted,
      );

      await _repository.updateTask(updatedTask);
    }
  }

  // OPEN ADD/EDIT DIALOG
  Future<void> showTaskDialog({TaskModel? existingTask}) async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return TaskFormDialog(
          existingTask: existingTask,
          onSave: (title, description, dueDate) {
            return saveTask(
              existingTask,
              title,
              description,
              dueDate,
            );
          },
        );
      },
    );

    if (!mounted) return;

    await loadTasks();
  }

  // MARK TASK COMPLETED OR INCOMPLETE
  Future<void> toggleTask(TaskModel task, bool value) async {
    try {
      final updatedTask = TaskModel(
        id: task.id,
        title: task.title,
        description: task.description,
        dueDate: task.dueDate,
        isCompleted: value,
      );

      await _repository.updateTask(updatedTask);
      await loadTasks();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating task: $e')),
      );
    }
  }

  // DELETE TASK
  Future<void> deleteTask(TaskModel task) async {
    if (task.id == null) return;

    try {
      await _repository.deleteTask(task.id!);
      await loadTasks();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task deleted successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting task: $e')),
      );
    }
  }

  // FORMAT DATE
  String formatDate(String date) {
    if (date.isEmpty) return 'No due date';

    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) return 'Invalid date';

    return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
  }

  // BUILD FILTER CHIP
  Widget buildFilterChip(String filter) {
    final isSelected = selectedFilter == filter;

    return ChoiceChip(
      label: Text(filter),
      selected: isSelected,
      onSelected: (value) {
        setState(() {
          selectedFilter = filter;
        });
      },
      selectedColor: Theme.of(context).colorScheme.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // BUILD TASK CARD
  Widget buildTaskCard(TaskModel task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          activeColor: AppColors.success,
          onChanged: (value) {
            toggleTask(task, value ?? false);
          },
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
        subtitle: Text(
          '${task.description}\nDue: ${formatDate(task.dueDate)}',
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              showTaskDialog(existingTask: task);
            } else if (value == 'delete') {
              deleteTask(task);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_outlined),
                  SizedBox(width: 10),
                  Text('Edit Task'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                  SizedBox(width: 10),
                  Text('Delete Task'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completedCount =
        tasks.where((task) => task.isCompleted).length;

    final pendingCount = tasks.length - completedCount;
    final visibleTasks = filteredTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Tasks',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showTaskDialog(),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const AppLoadingIndicator(
        message: 'Loading tasks...',
      )
          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TASK STATISTICS
            AppSectionHeading(
              title: '${tasks.length} Total Tasks',
              subtitle:
              '$completedCount Completed • $pendingCount Pending',
            ),

            const SizedBox(height: 20),

            // SEARCH FIELD
            TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();

                    setState(() {
                      searchQuery = '';
                    });
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // STATUS FILTERS
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  buildFilterChip('All'),
                  const SizedBox(width: 8),
                  buildFilterChip('Pending'),
                  const SizedBox(width: 8),
                  buildFilterChip('Completed'),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // TASK LIST
            Expanded(
              child: visibleTasks.isEmpty
                  ? AppEmptyState(
                title: searchQuery.isNotEmpty
                    ? 'No matching tasks found'
                    : tasks.isEmpty
                    ? 'No tasks yet'
                    : 'No $selectedFilter tasks',
                message: tasks.isEmpty
                    ? 'Tap the + button to add your first task.'
                    : 'Try another filter or search.',
                icon: searchQuery.isNotEmpty
                    ? Icons.search_off
                    : Icons.task_alt,
                buttonText: tasks.isEmpty
                    ? 'Add Task'
                    : null,
                onButtonPressed: tasks.isEmpty
                    ? () => showTaskDialog()
                    : null,
              )
                  : ListView.builder(
                itemCount: visibleTasks.length,
                itemBuilder: (context, index) {
                  return buildTaskCard(
                    visibleTasks[index],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// SEPARATE DIALOG WIDGET FOR ADDING AND EDITING TASKS
class TaskFormDialog extends StatefulWidget {
  final TaskModel? existingTask;

  final Future<void> Function(
      String title,
      String description,
      String dueDate,
      ) onSave;

  const TaskFormDialog({
    super.key,
    this.existingTask,
    required this.onSave,
  });

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;

  late DateTime selectedDate;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.existingTask?.title ?? '',
    );

    descriptionController = TextEditingController(
      text: widget.existingTask?.description ?? '',
    );

    selectedDate = DateTime.tryParse(
      widget.existingTask?.dueDate ?? '',
    ) ??
        DateTime.now();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // SAVE TASK
  Future<void> submitTask() async {
    final title = titleController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter task title'),
        ),
      );

      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await widget.onSave(
        title,
        descriptionController.text.trim(),
        selectedDate.toIso8601String(),
      );

      if (!mounted) return;

      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving task: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTask != null;

    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Task' : 'Add New Task',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              enabled: !isSaving,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: descriptionController,
              enabled: !isSaving,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.description_outlined),
              ),
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: isSaving
                  ? null
                  : () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );

                if (pickedDate != null && mounted) {
                  setState(() {
                    selectedDate = pickedDate;
                  });
                }
              },
              icon: const Icon(Icons.calendar_month),
              label: Text(
                '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving
              ? null
              : () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        AppButton(
          text: isEditing ? 'Update Task' : 'Save Task',
          onPressed: submitTask,
          isLoading: isSaving,
          isExpanded: false,
        ),
      ],
    );
  }
}

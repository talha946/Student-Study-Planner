
import 'package:flutter/material.dart';

import '../../../core/widgets/common_widgets.dart';
import '../data/assignment_repository.dart';
import '../domain/assignment_model.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  final AssignmentRepository _repository = AssignmentRepository();
  final TextEditingController searchController =
  TextEditingController();

  List<AssignmentModel> assignments = [];
  bool isLoading = true;

  String selectedFilter = 'All';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadAssignments();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // LOAD ASSIGNMENTS FROM SQLITE
  Future<void> loadAssignments() async {
    try {
      final result = await _repository.getAllAssignments();

      if (!mounted) return;

      setState(() {
        assignments = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage('Error loading assignments: $e');
    }
  }

  // FILTER ASSIGNMENTS BY SEARCH AND STATUS
  List<AssignmentModel> get filteredAssignments {
    return assignments.where((assignment) {
      final matchesSearch =
          assignment.title.toLowerCase().contains(searchQuery) ||
              assignment.description.toLowerCase().contains(searchQuery) ||
              assignment.subject.toLowerCase().contains(searchQuery);

      final matchesFilter = selectedFilter == 'All' ||
          (selectedFilter == 'Completed' && assignment.isCompleted) ||
          (selectedFilter == 'Pending' && !assignment.isCompleted);

      return matchesSearch && matchesFilter;
    }).toList();
  }

  // ADD OR UPDATE ASSIGNMENT
  Future<void> saveAssignment(
      AssignmentModel? existingAssignment,
      String title,
      String description,
      String subject,
      DateTime dueDate,
      ) async {
    if (existingAssignment == null) {
      final newAssignment = AssignmentModel(
        title: title,
        description: description,
        subject: subject,
        dueDate: dueDate,
      );

      await _repository.addAssignment(newAssignment);
    } else {
      final updatedAssignment = AssignmentModel(
        id: existingAssignment.id,
        title: title,
        description: description,
        subject: subject,
        dueDate: dueDate,
        isCompleted: existingAssignment.isCompleted,
      );

      await _repository.updateAssignment(updatedAssignment);
    }
  }

  // OPEN ADD OR EDIT DIALOG
  Future<void> showAssignmentDialog({
    AssignmentModel? existingAssignment,
  }) async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AssignmentFormDialog(
          existingAssignment: existingAssignment,
          onSave: (title, description, subject, dueDate) {
            return saveAssignment(
              existingAssignment,
              title,
              description,
              subject,
              dueDate,
            );
          },
        );
      },
    );

    if (!mounted) return;

    await loadAssignments();
  }

  // MARK ASSIGNMENT COMPLETED OR PENDING
  Future<void> toggleAssignment(
      AssignmentModel assignment,
      bool value,
      ) async {
    try {
      final updatedAssignment = AssignmentModel(
        id: assignment.id,
        title: assignment.title,
        description: assignment.description,
        subject: assignment.subject,
        dueDate: assignment.dueDate,
        isCompleted: value,
      );

      await _repository.updateAssignment(updatedAssignment);
      await loadAssignments();
    } catch (e) {
      if (!mounted) return;

      showMessage('Error updating assignment: $e');
    }
  }

  // DELETE ASSIGNMENT
  Future<void> deleteAssignment(AssignmentModel assignment) async {
    if (assignment.id == null) return;

    try {
      await _repository.deleteAssignment(assignment.id!);
      await loadAssignments();

      if (!mounted) return;

      showMessage('Assignment deleted successfully');
    } catch (e) {
      if (!mounted) return;

      showMessage('Error deleting assignment: $e');
    }
  }

  // SHOW MESSAGE
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // FORMAT DATE
  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // BUILD FILTER CHIP
  Widget buildFilterChip(String filter) {
    final isSelected = selectedFilter == filter;

    return ChoiceChip(
      label: Text(filter),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          selectedFilter = filter;
        });
      },
    );
  }

  // BUILD ASSIGNMENT CARD
  Widget buildAssignmentCard(AssignmentModel assignment) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Checkbox(
          value: assignment.isCompleted,
          activeColor: Theme.of(context).colorScheme.primary,
          onChanged: (value) {
            toggleAssignment(
              assignment,
              value ?? false,
            );
          },
        ),
        title: Text(
          assignment.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: assignment.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
        subtitle: Text(
          'Subject: ${assignment.subject}\n'
              'Due: ${formatDate(assignment.dueDate)}',
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              showAssignmentDialog(
                existingAssignment: assignment,
              );
            } else if (value == 'delete') {
              deleteAssignment(assignment);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_outlined),
                  SizedBox(width: 10),
                  Text('Edit Assignment'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline),
                  SizedBox(width: 10),
                  Text('Delete Assignment'),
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
        assignments.where((a) => a.isCompleted).length;

    final pendingCount = assignments.length - completedCount;

    final displayedAssignments = filteredAssignments;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Assignments',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAssignmentDialog(),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const AppLoadingIndicator(
        message: 'Loading assignments...',
      )
          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ASSIGNMENT STATISTICS
            AppSectionHeading(
              title: '${assignments.length} Total Assignments',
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
                hintText: 'Search assignments...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    searchController.clear();

                    setState(() {
                      searchQuery = '';
                    });
                  },
                  icon: const Icon(Icons.clear),
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // ASSIGNMENT FILTERS
            Wrap(
              spacing: 8,
              children: [
                buildFilterChip('All'),
                buildFilterChip('Pending'),
                buildFilterChip('Completed'),
              ],
            ),

            const SizedBox(height: 15),

            // ASSIGNMENT LIST
            Expanded(
              child: assignments.isEmpty
                  ? AppEmptyState(
                title: 'No assignments yet',
                message:
                'Tap the + button to add your first assignment.',
                icon: Icons.assignment_outlined,
                buttonText: 'Add Assignment',
                onButtonPressed: () =>
                    showAssignmentDialog(),
              )
                  : displayedAssignments.isEmpty
                  ? AppEmptyState(
                title: 'No matching assignments found',
                message:
                'Try another search or filter.',
                icon: Icons.search_off,
              )
                  : ListView.builder(
                itemCount: displayedAssignments.length,
                itemBuilder: (context, index) {
                  return buildAssignmentCard(
                    displayedAssignments[index],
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

// ASSIGNMENT ADD/EDIT DIALOG
class AssignmentFormDialog extends StatefulWidget {
  final AssignmentModel? existingAssignment;

  final Future<void> Function(
      String title,
      String description,
      String subject,
      DateTime dueDate,
      ) onSave;

  const AssignmentFormDialog({
    super.key,
    this.existingAssignment,
    required this.onSave,
  });

  @override
  State<AssignmentFormDialog> createState() =>
      _AssignmentFormDialogState();
}

class _AssignmentFormDialogState extends State<AssignmentFormDialog> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late final TextEditingController subjectController;

  late DateTime selectedDate;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.existingAssignment?.title ?? '',
    );

    descriptionController = TextEditingController(
      text: widget.existingAssignment?.description ?? '',
    );

    subjectController = TextEditingController(
      text: widget.existingAssignment?.subject ?? '',
    );

    selectedDate =
        widget.existingAssignment?.dueDate ?? DateTime.now();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    subjectController.dispose();
    super.dispose();
  }

  // SAVE ASSIGNMENT
  Future<void> submitAssignment() async {
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    final subject = subjectController.text.trim();

    if (title.isEmpty || subject.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter assignment title and subject',
          ),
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
        description,
        subject,
        selectedDate,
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
          content: Text('Error saving assignment: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingAssignment != null;

    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Assignment' : 'Add Assignment',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              enabled: !isSaving,
              decoration: const InputDecoration(
                labelText: 'Assignment Title',
                prefixIcon: Icon(Icons.assignment_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: subjectController,
              enabled: !isSaving,
              decoration: const InputDecoration(
                labelText: 'Subject',
                prefixIcon: Icon(Icons.menu_book),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              enabled: !isSaving,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.description_outlined),
              ),
            ),
            const SizedBox(height: 12),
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
              : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        AppButton(
          text: isEditing ? 'Update' : 'Save',
          onPressed: submitAssignment,
          isLoading: isSaving,
          isExpanded: false,
        ),
      ],
    );
  }
}

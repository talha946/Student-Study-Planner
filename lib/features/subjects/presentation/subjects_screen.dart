
import 'package:flutter/material.dart';

import '../../../core/widgets/common_widgets.dart';
import '../data/subject_repository.dart';
import '../domain/subject_model.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final SubjectRepository _repository = SubjectRepository();

  final TextEditingController _searchController =
  TextEditingController();

  List<SubjectModel> _subjects = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Load subjects from SQLite.
  Future<void> _loadSubjects() async {
    try {
      final subjects = await _repository.getAllSubjects();

      if (!mounted) return;

      setState(() {
        _subjects = subjects;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Error loading subjects: $e');
    }
  }

  // Search subjects by name, teacher or description.
  List<SubjectModel> get _filteredSubjects {
    if (_searchQuery.isEmpty) {
      return _subjects;
    }

    return _subjects.where((subject) {
      return subject.name.toLowerCase().contains(_searchQuery) ||
          subject.teacher.toLowerCase().contains(_searchQuery) ||
          subject.description.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  // Show message.
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Add or edit subject.
  Future<void> _showSubjectDialog({
    SubjectModel? subject,
  }) async {
    final isEditing = subject != null;

    // Dialog owns its controllers and disposes them safely.
    final result = await showDialog<SubjectModel>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return SubjectFormDialog(subject: subject);
      },
    );

    if (result == null || !mounted) return;

    try {
      if (isEditing) {
        await _repository.updateSubject(result);
      } else {
        await _repository.addSubject(result);
      }

      if (!mounted) return;

      await _loadSubjects();

      if (!mounted) return;

      _showMessage(
        isEditing
            ? 'Subject updated successfully!'
            : 'Subject added successfully!',
      );
    } catch (e) {
      _showMessage('Error saving subject: $e');
    }
  }

  // Delete subject.
  Future<void> _deleteSubject(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Subject'),
          content: const Text(
            'Are you sure you want to delete this subject?',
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
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await _repository.deleteSubject(id);

        if (!mounted) return;

        await _loadSubjects();

        if (!mounted) return;

        _showMessage('Subject deleted successfully');
      } catch (e) {
        _showMessage('Error deleting subject: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final filteredSubjects = _filteredSubjects;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Subjects',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const AppLoadingIndicator(
        message: 'Loading subjects...',
      )
          : _subjects.isEmpty
          ? const AppEmptyState(
        title: 'No Subjects Added Yet!',
        message: 'Tap + to add your first subject.',
        icon: Icons.menu_book_outlined,
      )
          : Column(
        children: [
          // Subject count.
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              10,
            ),
            child: AppSectionHeading(
              title: '${_subjects.length} Total Subjects',
              subtitle: 'Manage your study subjects',
            ),
          ),

          // Search field.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery =
                      value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search subjects...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon:
                _searchController.text.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    _searchController.clear();

                    setState(() {
                      _searchQuery = '';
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
          ),

          const SizedBox(height: 8),

          // Filtered subject list.
          Expanded(
            child: filteredSubjects.isEmpty
                ? const AppEmptyState(
              title: 'No Matching Subjects',
              message:
              'Try searching with another subject, teacher or description.',
              icon: Icons.search_off,
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredSubjects.length,
              itemBuilder: (context, index) {
                final subject =
                filteredSubjects[index];

                return Card(
                  elevation: 1,
                  margin: const EdgeInsets.only(
                    bottom: 12,
                  ),
                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      backgroundColor:
                      primaryColor.withValues(
                        alpha: 0.12,
                      ),
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: primaryColor,
                      ),
                    ),
                    title: Text(
                      subject.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding:
                      const EdgeInsets.only(
                        top: 6,
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Teacher: ${subject.teacher}',
                          ),
                          const SizedBox(height: 4),
                          Text(subject.description),
                        ],
                      ),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _showSubjectDialog(
                            subject: subject,
                          );
                        } else if (value == 'delete') {
                          if (subject.id != null) {
                            _deleteSubject(subject.id!);
                          }
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              SizedBox(width: 8),
                              Text('Delete'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSubjectDialog(),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// Separate dialog widget.
// It owns and disposes its own TextEditingControllers.
class SubjectFormDialog extends StatefulWidget {
  final SubjectModel? subject;

  const SubjectFormDialog({
    super.key,
    this.subject,
  });

  @override
  State<SubjectFormDialog> createState() =>
      _SubjectFormDialogState();
}

class _SubjectFormDialogState extends State<SubjectFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _teacherController;
  late final TextEditingController _descriptionController;

  bool get isEditing => widget.subject != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.subject?.name ?? '',
    );

    _teacherController = TextEditingController(
      text: widget.subject?.teacher ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.subject?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _teacherController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveSubject() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final newSubject = SubjectModel(
      id: widget.subject?.id,
      name: _nameController.text.trim(),
      teacher: _teacherController.text.trim(),
      description: _descriptionController.text.trim(),
    );

    // Return data to parent screen.
    Navigator.pop(context, newSubject);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Subject' : 'Add Subject',
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Subject name.
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Subject Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter subject name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              // Teacher name.
              TextFormField(
                controller: _teacherController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Teacher Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter teacher name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              // Description.
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
        AppButton(
          text: isEditing ? 'Update' : 'Save',
          icon: Icons.save,
          isExpanded: false,
          onPressed: _saveSubject,
        ),
      ],
    );
  }
}

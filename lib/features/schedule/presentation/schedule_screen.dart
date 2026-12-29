
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../data/schedule_repository.dart';
import '../domain/schedule_model.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final ScheduleRepository _repository = ScheduleRepository();

  final TextEditingController _searchController =
  TextEditingController();

  final List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  String _selectedDay = 'Monday';
  String _selectedFilter = 'All';
  String _searchQuery = '';

  List<ScheduleModel> _schedules = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _selectedDay = _days[DateTime.now().weekday - 1];

    _loadSchedules();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Load schedules from SQLite.
  Future<void> _loadSchedules() async {
    try {
      final result = await _repository.getAllSchedules();

      if (!mounted) return;

      setState(() {
        _schedules = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Error loading schedule: $e');
    }
  }

  // Get schedules for selected day.
  List<ScheduleModel> get _daySchedules {
    final selectedDayIndex = _days.indexOf(_selectedDay);
    final todayIndex = DateTime.now().weekday - 1;

    final result = _schedules.where((schedule) {
      if (schedule.day != _selectedDay) {
        return false;
      }

      final matchesSearch =
          schedule.subject.toLowerCase().contains(_searchQuery) ||
              schedule.room.toLowerCase().contains(_searchQuery);

      bool matchesFilter = true;

      if (_selectedFilter == 'Upcoming') {
        matchesFilter = selectedDayIndex >= todayIndex;
      } else if (_selectedFilter == 'Past') {
        matchesFilter = selectedDayIndex < todayIndex;
      }

      return matchesSearch && matchesFilter;
    }).toList();

    result.sort(
          (a, b) => a.startTime.compareTo(b.startTime),
    );

    return result;
  }

  // Open add/edit schedule dialog.
  Future<void> _showScheduleDialog({
    ScheduleModel? schedule,
  }) async {
    final result = await showDialog<ScheduleModel>(
      context: context,
      builder: (dialogContext) {
        return ScheduleFormDialog(
          existingSchedule: schedule,
          days: _days,
          onSave: (newSchedule) async {
            if (schedule == null) {
              await _repository.addSchedule(newSchedule);
            } else {
              await _repository.updateSchedule(newSchedule);
            }
          },
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() {
      _selectedDay = result.day;
    });

    await _loadSchedules();

    if (!mounted) return;

    _showMessage('Schedule saved successfully');
  }

  // Delete schedule.
  Future<void> _deleteSchedule(ScheduleModel schedule) async {
    if (schedule.id == null) return;

    try {
      await _repository.deleteSchedule(schedule.id!);
      await _loadSchedules();

      if (!mounted) return;

      _showMessage('Schedule deleted successfully');
    } catch (e) {
      _showMessage('Error deleting schedule: $e');
    }
  }

  // Show message.
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Build filter chip.
  Widget _buildFilterChip(String filter) {
    return ChoiceChip(
      label: Text(filter),
      selected: _selectedFilter == filter,
      onSelected: (_) {
        setState(() {
          _selectedFilter = filter;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final displayedSchedules = _daySchedules;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Study Schedule'),
        backgroundColor: AppColors.surface,
      ),
      body: _isLoading
          ? const AppLoadingIndicator(
        message: 'Loading schedule...',
      )
          : Column(
        children: [
          // Weekday selection.
          SizedBox(
            height: 65,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              itemCount: _days.length,
              itemBuilder: (context, index) {
                final day = _days[index];

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 12,
                  ),
                  child: ChoiceChip(
                    label: Text(day.substring(0, 3)),
                    selected: _selectedDay == day,
                    selectedColor:
                    primaryColor.withValues(alpha: 0.2),
                    onSelected: (_) {
                      setState(() {
                        _selectedDay = day;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // Search field.
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              8,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search subject or room...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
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

          // Schedule filters.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: Row(
              children: [
                _buildFilterChip('All'),
                const SizedBox(width: 8),
                _buildFilterChip('Upcoming'),
                const SizedBox(width: 8),
                _buildFilterChip('Past'),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Selected day heading.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: AppSectionHeading(
              title: _selectedDay,
              subtitle:
              '${displayedSchedules.length} study session(s)',
            ),
          ),

          const SizedBox(height: 8),

          // Schedule list.
          Expanded(
            child: displayedSchedules.isEmpty
                ? AppEmptyState(
              title: _searchQuery.isNotEmpty
                  ? 'No Matching Schedules'
                  : 'No Study Sessions',
              message: _searchQuery.isNotEmpty
                  ? 'Try searching with another subject or room.'
                  : 'There are no study sessions for this day. Tap + to add one.',
              icon: Icons.event_busy,
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: displayedSchedules.length,
              itemBuilder: (context, index) {
                final schedule =
                displayedSchedules[index];

                return Card(
                  margin: const EdgeInsets.only(
                    bottom: 12,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: primaryColor,
                      child: const Icon(
                        Icons.menu_book,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      schedule.subject,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${schedule.startTime} - '
                          '${schedule.endTime}\n'
                          '${schedule.room}',
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _showScheduleDialog(
                            schedule: schedule,
                          );
                        } else if (value == 'delete') {
                          _deleteSchedule(schedule);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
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
        onPressed: () => _showScheduleDialog(),
        backgroundColor: primaryColor,
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}

// Separate widget manages its own controllers.
class ScheduleFormDialog extends StatefulWidget {
  final ScheduleModel? existingSchedule;
  final List<String> days;
  final Future<void> Function(ScheduleModel) onSave;

  const ScheduleFormDialog({
    super.key,
    this.existingSchedule,
    required this.days,
    required this.onSave,
  });

  @override
  State<ScheduleFormDialog> createState() =>
      _ScheduleFormDialogState();
}

class _ScheduleFormDialogState extends State<ScheduleFormDialog> {
  late final TextEditingController subjectController;
  late final TextEditingController startController;
  late final TextEditingController endController;
  late final TextEditingController roomController;

  late String selectedDay;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    subjectController = TextEditingController(
      text: widget.existingSchedule?.subject ?? '',
    );

    startController = TextEditingController(
      text: widget.existingSchedule?.startTime ?? '',
    );

    endController = TextEditingController(
      text: widget.existingSchedule?.endTime ?? '',
    );

    roomController = TextEditingController(
      text: widget.existingSchedule?.room ?? '',
    );

    selectedDay =
        widget.existingSchedule?.day ?? widget.days.first;
  }

  @override
  void dispose() {
    subjectController.dispose();
    startController.dispose();
    endController.dispose();
    roomController.dispose();

    super.dispose();
  }

  // Save schedule.
  Future<void> submitSchedule() async {
    final subject = subjectController.text.trim();
    final startTime = startController.text.trim();
    final endTime = endController.text.trim();
    final room = roomController.text.trim();

    if (subject.isEmpty ||
        startTime.isEmpty ||
        endTime.isEmpty ||
        room.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final newSchedule = ScheduleModel(
      id: widget.existingSchedule?.id,
      subject: subject,
      day: selectedDay,
      startTime: startTime,
      endTime: endTime,
      room: room,
    );

    try {
      await widget.onSave(newSchedule);

      if (!mounted) return;

      Navigator.of(context).pop(newSchedule);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving schedule: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingSchedule != null;

    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Study Session' : 'Add Study Session',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectController,
              enabled: !isSaving,
              decoration: const InputDecoration(
                labelText: 'Subject',
                prefixIcon: Icon(Icons.menu_book),
              ),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: selectedDay,
              decoration: const InputDecoration(
                labelText: 'Day',
              ),
              items: widget.days.map((day) {
                return DropdownMenuItem(
                  value: day,
                  child: Text(day),
                );
              }).toList(),
              onChanged: isSaving
                  ? null
                  : (value) {
                if (value != null) {
                  setState(() {
                    selectedDay = value;
                  });
                }
              },
            ),

            const SizedBox(height: 12),

            TextField(
              controller: startController,
              enabled: !isSaving,
              decoration: const InputDecoration(
                labelText: 'Start Time',
                hintText: '09:00 AM',
                prefixIcon: Icon(Icons.access_time),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: endController,
              enabled: !isSaving,
              decoration: const InputDecoration(
                labelText: 'End Time',
                hintText: '10:00 AM',
                prefixIcon: Icon(Icons.access_time_filled),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: roomController,
              enabled: !isSaving,
              decoration: const InputDecoration(
                labelText: 'Room / Location',
                prefixIcon: Icon(Icons.location_on_outlined),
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
          icon: Icons.save,
          isExpanded: false,
          isLoading: isSaving,
          onPressed: submitSchedule,
        ),
      ],
    );
  }
}

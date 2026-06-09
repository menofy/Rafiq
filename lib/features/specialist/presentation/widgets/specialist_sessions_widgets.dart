import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_state.dart';

/// Displays a single session card with date, time, duration, and status
class SpecialistSessionCard extends StatelessWidget {
  const SpecialistSessionCard({
    required this.session,
    super.key,
  });

  final dynamic session;

  @override
  Widget build(BuildContext context) {
    final scheduledTime = session.scheduledAtUtc;
    final statusColor = SessionStatusHelper.getStatusColor(session.status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date and Status Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('MMM dd, yyyy').format(scheduledTime),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('hh:mm a').format(scheduledTime),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    border: Border.all(color: statusColor),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    SessionStatusHelper.formatStatus(session.status),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Duration Row
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  '${session.durationInMinutes} minutes',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),

            // Notes Section (if available)
            if (session.notes != null && session.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Notes: ${session.notes}',
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Modal form for creating a new session
class CreateSessionFormModal extends StatefulWidget {
  const CreateSessionFormModal({
    required this.cubit,
    super.key,
  });

  final SpecialistSessionsCubit cubit;

  @override
  State<CreateSessionFormModal> createState() => _CreateSessionFormModalState();
}

class _CreateSessionFormModalState extends State<CreateSessionFormModal> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  int _selectedDuration = 30;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _notesController.clear();
    setState(() {
      _selectedDate = null;
      _selectedDuration = 30;
    });
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _selectedDate = date.copyWith(hour: time.hour, minute: time.minute);
        });
      }
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate() && _selectedDate != null) {
      widget.cubit.createSession(
        scheduledAtUtc: _selectedDate!.toUtc(),
        durationMinutes: _selectedDuration,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      Navigator.pop(context);
      _resetForm();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create New Session',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),

            // Date & Time Picker
            ListTile(
              title: const Text('Session Date & Time'),
              subtitle: Text(
                _selectedDate == null
                    ? 'Select date'
                    : DateFormat('MMM dd, yyyy - hh:mm a')
                        .format(_selectedDate!),
              ),
              onTap: _selectDateTime,
            ),
            const SizedBox(height: 16),

            // Duration Slider
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Duration (minutes): $_selectedDuration',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Slider(
                  value: _selectedDuration.toDouble(),
                  min: 15,
                  max: 120,
                  divisions: 7,
                  label: '$_selectedDuration min',
                  onChanged: (value) {
                    setState(() => _selectedDuration = value.toInt());
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Notes Input
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Add notes (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child:
                  BlocBuilder<SpecialistSessionsCubit, SpecialistSessionsState>(
                builder: (context, state) {
                  final isCreating =
                      state.status == SpecialistSessionsStatus.creatingSession;

                  return ElevatedButton(
                    onPressed: (_selectedDate == null || isCreating)
                        ? null
                        : _submitForm,
                    child: isCreating
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Create Session'),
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

/// Helper class for session status management
class SessionStatusHelper {
  static Color getStatusColor(dynamic status) {
    final statusStr = status.toString().toLowerCase();
    if (statusStr.contains('scheduled')) return Colors.blue;
    if (statusStr.contains('completed')) return Colors.green;
    if (statusStr.contains('cancelled')) return Colors.red;
    if (statusStr.contains('upcoming')) return Colors.blue;
    return Colors.grey;
  }

  static String formatStatus(dynamic status) {
    final statusStr = status.toString();
    if (statusStr.contains('.')) {
      return statusStr.split('.').last;
    }
    return statusStr;
  }
}

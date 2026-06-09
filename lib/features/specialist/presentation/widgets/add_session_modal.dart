import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_state.dart';

class AddSessionModal extends StatefulWidget {
  const AddSessionModal({
    super.key,
    required this.onSessionAdded,
  });

  final VoidCallback onSessionAdded;

  @override
  State<AddSessionModal> createState() => _AddSessionModalState();
}

class _AddSessionModalState extends State<AddSessionModal> {
  Child? _selectedChild;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _durationMinutes = 30;
  String _sessionType = 'online'; // 'online' or 'clinic'
  final _notesController = TextEditingController();
  String? _localErrorMessage;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<SpecialistSessionsCubit>();
    if (cubit.state.children.isEmpty) {
      cubit.loadAssignedChildren();
    } else {
      _selectedChild = cubit.state.children.first;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  String _format12Hour(TimeOfDay time) {
    final hours = time.hourOfPeriod;
    final minutes = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'صباحاً' : 'مساءً';
    return '$hours:$minutes $period';
  }

  void _createSession() {
    if (_selectedChild == null) {
      setState(() => _localErrorMessage = 'اختر طفل');
      return;
    }
    if (_selectedDate == null || _selectedTime == null) {
      setState(() => _localErrorMessage = 'اختر التاريخ والوقت');
      return;
    }

    setState(() {
      _localErrorMessage = null;
    });

    final scheduledDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    final notes = _notesController.text.isEmpty
        ? null
        : '${_notesController.text}\n[${_sessionType == 'online' ? 'أونلاين' : 'في العيادة'}]';

    context.read<SpecialistSessionsCubit>().createSession(
          childId: _selectedChild!.id,
          scheduledAtUtc: scheduledDateTime.toUtc(),
          durationMinutes: _durationMinutes,
          notes: notes,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SpecialistSessionsCubit, SpecialistSessionsState>(
      listener: (context, state) {
        if (state.status == SpecialistSessionsStatus.childrenLoaded &&
            _selectedChild == null &&
            state.children.isNotEmpty) {
          setState(() {
            _selectedChild = state.children.first;
          });
        }
        if (state.status == SpecialistSessionsStatus.sessionCreated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم إنشاء الجلسة بنجاح')),
          );
          widget.onSessionAdded();
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        final displayError =
            _localErrorMessage ?? (state.hasError ? state.errorMessage : null);
        final isLoading = state.isLoading;

        return Container(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'إضافة جلسة جديدة',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 20),
                if (displayError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE4E2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      displayError,
                      style: const TextStyle(
                        color: Color(0xFFD92D20),
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(
                  'اختر الطفل',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 8),
                if (state.children.isEmpty &&
                    state.status == SpecialistSessionsStatus.loadingChildren)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (state.children.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'لا توجد أطفال مسندة لك',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                    ),
                    child: DropdownButton<Child>(
                      value: _selectedChild ??
                          (state.children.contains(_selectedChild)
                              ? _selectedChild
                              : state.children.first),
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      items: state.children
                          .map((child) => DropdownMenuItem<Child>(
                                value: child,
                                child: Text(
                                  child.fullName,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ))
                          .toList(),
                      onChanged: (child) {
                        setState(() => _selectedChild = child);
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  'نوع الجلسة',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _sessionType = 'clinic'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: _sessionType == 'clinic'
                                ? AppColor.primaryColor.withValues(alpha: 0.1)
                                : Colors.grey.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _sessionType == 'clinic'
                                  ? AppColor.primaryColor
                                  : Colors.grey.withValues(alpha: 0.2),
                              width: 2,
                            ),
                          ),
                          child: Text(
                            'في العيادة',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _sessionType == 'clinic'
                                  ? AppColor.primaryColor
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _sessionType = 'online'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: _sessionType == 'online'
                                ? AppColor.primaryColor.withValues(alpha: 0.1)
                                : Colors.grey.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _sessionType == 'online'
                                  ? AppColor.primaryColor
                                  : Colors.grey.withValues(alpha: 0.2),
                              width: 2,
                            ),
                          ),
                          child: Text(
                            'أونلاين',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _sessionType == 'online'
                                  ? AppColor.primaryColor
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _DateTimeField(
                  label: 'التاريخ',
                  value: _selectedDate != null
                      ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                      : 'اختر التاريخ',
                  onTap: _selectDate,
                  icon: Icons.calendar_today_outlined,
                ),
                const SizedBox(height: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'الوقت',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _selectTime,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.grey.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(Icons.access_time_outlined,
                                size: 18, color: Colors.grey[600]),
                            Expanded(
                              child: Text(
                                _selectedTime != null
                                    ? _format12Hour(_selectedTime!)
                                    : 'اختر الوقت',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _selectedTime == null
                                      ? Colors.grey[500]
                                      : Colors.black,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'المدة: $_durationMinutes دقيقة',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                  textAlign: TextAlign.right,
                ),
                Slider(
                  value: _durationMinutes.toDouble(),
                  min: 15,
                  max: 120,
                  divisions: 21,
                  label: '$_durationMinutes د',
                  onChanged: (value) =>
                      setState(() => _durationMinutes = value.toInt()),
                ),
                const SizedBox(height: 14),
                Text(
                  'ملاحظات (اختياري)',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  child: TextField(
                    controller: _notesController,
                    maxLines: 3,
                    textDirection: TextDirection.rtl,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(12),
                      hintText: 'أضف ملاحظات حول الجلسة',
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: isLoading ? null : _createSession,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('حفظ الجلسة'),
                    ),
                    OutlinedButton(
                      onPressed:
                          isLoading ? null : () => Navigator.pop(context),
                      child: const Text('إلغاء'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DateTimeField extends StatelessWidget {
  const _DateTimeField({
    required this.label,
    required this.value,
    required this.onTap,
    required this.icon,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          textAlign: TextAlign.right,
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 18, color: Colors.grey[600]),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 14,
                      color: value.startsWith('اختر')
                          ? Colors.grey[500]
                          : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

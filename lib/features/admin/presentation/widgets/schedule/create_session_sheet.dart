import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_schedule_date_helper.dart';

class CreateSessionDraft {
  const CreateSessionDraft({
    required this.selectedChild,
    required this.selectedDate,
    required this.title,
    required this.location,
  });

  final Child selectedChild;
  final DateTime selectedDate;
  final String title;
  final String location;
}

class CreateSessionSheet {
  static Future<CreateSessionDraft?> show({
    required BuildContext context,
    required List<Child> children,
    required Child initialChild,
    required DateTime initialDate,
  }) {
    return showModalBottomSheet<CreateSessionDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _CreateSessionSheetContent(
          children: children,
          initialChild: initialChild,
          initialDate: initialDate,
        );
      },
    );
  }
}

class _CreateSessionSheetContent extends StatefulWidget {
  const _CreateSessionSheetContent({
    required this.children,
    required this.initialChild,
    required this.initialDate,
  });

  final List<Child> children;
  final Child initialChild;
  final DateTime initialDate;

  @override
  State<_CreateSessionSheetContent> createState() =>
      _CreateSessionSheetContentState();
}

class _CreateSessionSheetContentState
    extends State<_CreateSessionSheetContent> {
  late Child _selectedChild;
  late DateTime _selectedDate;
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    _selectedChild = widget.initialChild;
    _selectedDate = widget.initialDate;
    _titleController = TextEditingController();
    _locationController = TextEditingController(text: 'العيادة الرئيسية');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _selectedDate,
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );
    if (time == null) {
      return;
    }

    setState(() {
      _selectedDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك اكتب عنوان الجلسة.')),
      );
      return;
    }

    Navigator.of(context).pop(
      CreateSessionDraft(
        selectedChild: _selectedChild,
        selectedDate: _selectedDate,
        title: title,
        location: _locationController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
        ),
        child: FractionallySizedBox(
          heightFactor: 0.82,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: context.adaptiveSurface,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              boxShadow: AppShadows.elevated(context.isDarkMode),
            ),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.adaptiveStroke,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: SingleChildScrollView(
                    child: _InlineCreateSessionCard(
                      children: widget.children,
                      selectedChild: _selectedChild,
                      selectedDate: _selectedDate,
                      titleController: _titleController,
                      locationController: _locationController,
                      onChildChanged: (child) {
                        setState(() {
                          _selectedChild = child;
                        });
                      },
                      onPickDateTime: _pickDateTime,
                      onSubmit: _submit,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InlineCreateSessionCard extends StatelessWidget {
  const _InlineCreateSessionCard({
    required this.children,
    required this.selectedChild,
    required this.selectedDate,
    required this.titleController,
    required this.locationController,
    required this.onChildChanged,
    required this.onPickDateTime,
    required this.onSubmit,
  });

  final List<Child> children;
  final Child? selectedChild;
  final DateTime selectedDate;
  final TextEditingController titleController;
  final TextEditingController locationController;
  final ValueChanged<Child> onChildChanged;
  final VoidCallback onPickDateTime;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColor.primaryColor.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
              decoration: BoxDecoration(
                color: context.adaptiveInputFill,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'إضافة جلسة',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('التاريخ', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          _FormFieldShell(
            child: InkWell(
              onTap: onPickDateTime,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: context.adaptiveTextSecondary,
                    ),
                    const Spacer(),
                    Text(AdminScheduleDateHelper.formatDateTime(selectedDate)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text('الوقت', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          _FormFieldShell(
            child: InkWell(
              onTap: onPickDateTime,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: context.adaptiveTextSecondary,
                    ),
                    const Spacer(),
                    Text(AdminScheduleDateHelper.timeOnly(selectedDate)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text('الطفل', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          _FormFieldShell(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<Child>(
                value: selectedChild,
                isExpanded: true,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: context.adaptiveTextSecondary,
                ),
                items: children
                    .map(
                      (child) => DropdownMenuItem<Child>(
                        value: child,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(child.fullName),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    onChildChanged(value);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'عنوان الجلسة',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          _FormFieldShell(
            child: TextField(
              controller: titleController,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(
                hintText: 'اكتب عنوان الجلسة',
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'مكان الجلسة',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          _FormFieldShell(
            child: TextField(
              controller: locationController,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(
                hintText: 'العيادة الرئيسية',
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: SizedBox(
              width: 110,
              child: ElevatedButton(
                onPressed: onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                child: const Text('إضافة جلسة'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormFieldShell extends StatelessWidget {
  const _FormFieldShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.adaptiveInputFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

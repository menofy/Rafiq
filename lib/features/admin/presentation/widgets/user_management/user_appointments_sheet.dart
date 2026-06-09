import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/services/appointments_service.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_models.dart';
import 'package:rafiq_app/features/admin/presentation/mappers/user_mapper.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_date_helper.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_sheet_shell.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_sheet_widgets.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_profile_sheets.dart';

class UserAppointmentsSheet {
  static const List<SheetOption> _durationChoices = [
    SheetOption(value: '15', label: '15 دقيقة'),
    SheetOption(value: '30', label: '30 دقيقة'),
    SheetOption(value: '45', label: '45 دقيقة'),
    SheetOption(value: '60', label: '60 دقيقة'),
    SheetOption(value: '90', label: '90 دقيقة'),
  ];

  static Future<void> show({
    required BuildContext context,
    required UserCardViewModel vm,
    required List<Child> children,
    required List<SpecialistListItem> specialists,
    required AppointmentsService appointmentsService,
    required VoidCallback onRefresh,
    required ValueChanged<String> showMessage,
  }) async {
    final scheduleItems = await _buildRealScheduleItems(
      vm: vm,
      children: children,
      appointmentsService: appointmentsService,
    );

    if (!context.mounted) return;

    final specialistChoices = specialists
        .map(
          (item) => SheetOption(
            value: item.specialistProfileId,
            label: item.fullName,
          ),
        )
        .toList(growable: false);

    final childChoices =
        UserMapper.resolvedChildrenFor(vm: vm, allChildren: children)
            .map(
              (child) => SheetOption(
                value: child.childId,
                label: child.fullName,
              ),
            )
            .toList(growable: false);

    String? selectedDate;
    String? selectedTime;
    String? selectedDurationMinutes;
    String? selectedLocation = 'العيادة الرئيسية';
    String? selectedSpecialistId =
        specialistChoices.isNotEmpty ? specialistChoices.first.value : null;
    String? selectedChildId =
        childChoices.isNotEmpty ? childChoices.first.value : null;
    String sessionTitle = '';

    await UserSheetShell.show(
      context: context,
      builder: (sheetContext, setModalState) {
        return Column(
          children: [
            SheetOutlinePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SheetTitlePill(
                    label: vm.isParent ? 'جدول الطفل' : 'جدول الأخصائي',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'المواعيد المسجلة',
                    style: TextStyle(
                      color: sheetContext.adaptiveTextPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (scheduleItems.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('لا توجد جلسات مسجلة حاليًا'),
                    ),
                  ...scheduleItems.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: SchedulePreviewCard(
                        item: item,
                        specialistMode: vm.isSpecialist,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SheetOutlinePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const SheetTitlePill(label: 'إضافة جلسة'),
                  const SizedBox(height: AppSpacing.md),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: sheetContext,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                      );

                      if (picked != null) {
                        setModalState(() {
                          selectedDate =
                              '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                        });
                      }
                    },
                    child: SheetReadOnlyField(
                      label: 'التاريخ',
                      value: selectedDate ?? 'اختر التاريخ',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  InkWell(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: sheetContext,
                        initialTime: TimeOfDay.now(),
                      );

                      if (picked != null) {
                        setModalState(() {
                          selectedTime =
                              '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                        });
                      }
                    },
                    child: SheetReadOnlyField(
                      label: 'التوقيت',
                      value: selectedTime == null
                          ? 'اختر الوقت'
                          : AdminDateHelper.formatStoredTimeLabel(
                              selectedTime!),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SheetDropdownField(
                    label: 'المدة',
                    value: selectedDurationMinutes,
                    options: _durationChoices,
                    onChanged: (value) {
                      setModalState(() => selectedDurationMinutes = value);
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SheetDropdownField(
                    label: 'مكان الجلسة',
                    value: selectedLocation,
                    options: const [
                      SheetOption(
                        value: 'العيادة الرئيسية',
                        label: 'العيادة الرئيسية',
                      ),
                      SheetOption(value: 'أونلاين', label: 'أونلاين'),
                    ],
                    onChanged: (value) {
                      setModalState(() => selectedLocation = value);
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SheetDropdownField(
                    label: vm.isParent ? 'الأخصائي المعالج' : 'الطفل',
                    value: vm.isParent ? selectedSpecialistId : selectedChildId,
                    options: vm.isParent ? specialistChoices : childChoices,
                    onChanged: (value) {
                      setModalState(() {
                        if (vm.isParent) {
                          selectedSpecialistId = value;
                        } else {
                          selectedChildId = value;
                        }
                      });
                    },
                  ),
                  if (!vm.isParent && childChoices.isEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'لا يوجد أطفال مرتبطون بهذا الأخصائي حاليًا.',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: sheetContext.semanticColors.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  SheetTextField(
                    label: 'عنوان الجلسة',
                    hintText: 'اكتب عنوان الجلسة',
                    onChanged: (value) => sessionTitle = value,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SheetPrimaryActionButton(
                    label: 'إضافة جلسة',
                    compact: true,
                    onTap: () async {
                      if (sessionTitle.trim().isEmpty) {
                        showMessage('اكتب عنوان الجلسة أولًا.');
                        return;
                      }

                      if (selectedChildId == null) {
                        showMessage('اختر الطفل أولًا.');
                        return;
                      }

                      if (selectedDate == null || selectedTime == null) {
                        showMessage('اختر التاريخ والتوقيت أولًا.');
                        return;
                      }

                      if (selectedDurationMinutes == null) {
                        showMessage('اختر مدة الجلسة أولًا.');
                        return;
                      }

                      try {
                        final dateParts = selectedDate!.split('-');
                        final timeParts = selectedTime!.split(':');

                        final scheduledAt = DateTime(
                          int.parse(dateParts[0]),
                          int.parse(dateParts[1]),
                          int.parse(dateParts[2]),
                          int.parse(timeParts[0]),
                          int.parse(timeParts[1]),
                        );

                        await appointmentsService.createAppointment(
                          childId: selectedChildId!,
                          scheduledAtUtc: scheduledAt,
                          durationMinutes: int.parse(selectedDurationMinutes!),
                          notes: sessionTitle,
                        );

                        if (!sheetContext.mounted) return;
                        Navigator.of(sheetContext).pop();
                        showMessage('تم إضافة الجلسة بنجاح.');
                        onRefresh();
                      } catch (e) {
                        showMessage('فشل حفظ الجلسة من الخادم.');
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static Future<List<SchedulePreviewItem>> _buildRealScheduleItems({
    required UserCardViewModel vm,
    required List<Child> children,
    required AppointmentsService appointmentsService,
  }) async {
    final List<SchedulePreviewItem> items = [];

    final resolvedChildren =
        UserMapper.resolvedChildrenFor(vm: vm, allChildren: children);

    for (final child in resolvedChildren) {
      try {
        final result = await appointmentsService.getAppointmentsByChild(
          childId: child.childId,
          pageSize: 20,
        );

        for (final appt in result.items) {
          items.add(
            SchedulePreviewItem(
              title:
                  appt.notes?.isNotEmpty == true ? appt.notes! : 'جلسة علاجية',
              subtitle: child.fullName,
              time: AdminDateHelper.formatTime12Hour(appt.scheduledAtUtc),
              statusLabel: appt.status.name,
              statusBackground: const Color(0xFF12C95F),
              statusForeground: Colors.white,
              footerLabel:
                  AdminDateHelper.formatDurationLabel(appt.durationMinutes),
              actionLabel: 'تعديل',
              highlighted: false,
            ),
          );
        }
      } catch (_) {}
    }

    return items;
  }
}

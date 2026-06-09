import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';

import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_schedule_date_helper.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';

class ScheduleCalendarSection extends StatelessWidget {
  const ScheduleCalendarSection({
    super.key,
    required this.selectedDate,
    required this.selectedDayOffset,
    required this.appointmentsCount,
    required this.onDayOffsetChanged,
  });

  final DateTime selectedDate;
  final int selectedDayOffset;
  final int appointmentsCount;
  final ValueChanged<int> onDayOffsetChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AdminSurfaceCard(
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.chevron_right_rounded,
                    color: context.adaptiveTextSecondary,
                  ),
                  const Spacer(),
                  Text(
                    AdminScheduleDateHelper.monthLabel(selectedDate),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 19,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_left_rounded,
                    color: context.adaptiveTextSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  final offset = index - 2;
                  final date = DateTime.now().add(Duration(days: offset));
                  final selected = selectedDayOffset == offset;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: index == 0 ? 0 : 6,
                      ),
                      child: _DayChip(
                        date: date,
                        selected: selected,
                        onTap: () => onDayOffsetChanged(offset),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _ModePill(label: 'يوم', selected: true, onTap: () {}),
            const SizedBox(width: 8),
            _ModePill(label: 'أسبوع', selected: false, onTap: () {}),
            const Spacer(),
            Text(
              'جلسات اليوم $appointmentsCount',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: context.adaptiveTextPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF3F6FB) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE9EEF6)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: selected
                ? context.adaptiveTextPrimary
                : context.adaptiveTextSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final weekday = AdminScheduleDateHelper.weekdayLabel(date.weekday);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColor.primaryColor : context.adaptiveInputFill,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              weekday,
              style: TextStyle(
                color:
                    selected ? AppColor.white : context.adaptiveTextSecondary,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${date.day}',
              style: TextStyle(
                color: selected ? AppColor.white : context.adaptiveTextPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

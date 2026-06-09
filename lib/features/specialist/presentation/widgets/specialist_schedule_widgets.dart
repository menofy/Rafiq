import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_helpers.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/appointment_item.dart';

class SpecialistScheduleDaySelector extends StatelessWidget {
  const SpecialistScheduleDaySelector({
    required this.days,
    required this.sessions,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<DateTime> days;
  final List<ScheduleViewData> sessions;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Text(
            '${SpecialistHelpers.monthLabel(days[selectedIndex])} ${days[selectedIndex].year}',
            style: const TextStyle(fontWeight: FontWeight.w300),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(days.length, (index) {
              final d = days[index];
              final isSelected = index == selectedIndex;
              final dayCount = sessions
                  .where((session) =>
                      SpecialistHelpers.isSameDay(session.scheduledAt, d))
                  .length;

              return GestureDetector(
                onTap: () => onSelected(index),
                child: Container(
                  width: 50,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColor.primaryColor
                        : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${d.day}',
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$dayCount جلسات',
                        style: TextStyle(
                          fontSize: 10,
                          color: isSelected
                              ? Colors.white70
                              : const Color.fromARGB(255, 112, 111, 111),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class SpecialistScheduleSessionSection extends StatelessWidget {
  const SpecialistScheduleSessionSection({
    required this.selectedDate,
    required this.sessions,
    required this.onJoin,
    super.key,
  });

  final DateTime selectedDate;
  final List<ScheduleViewData> sessions;
  final ValueChanged<ScheduleViewData> onJoin;

  @override
  Widget build(BuildContext context) {
    final filtered = sessions
        .where((session) => SpecialistHelpers.isSameDay(
              session.scheduledAt,
              selectedDate,
            ))
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'جلسات اليوم / ${filtered.length}',
          textAlign: TextAlign.right,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const AppEmptyState(
            title: 'لا توجد جلسات',
            subtitle: 'لا توجد مواعيد في هذا اليوم',
          )
        else
          ...filtered.map(
            (session) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: AppointmentItem(
                session: session,
                onJoin: () => onJoin(session),
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}

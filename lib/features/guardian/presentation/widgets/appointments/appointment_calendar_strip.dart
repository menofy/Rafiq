import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class AppointmentCalendarStrip extends StatelessWidget {
  const AppointmentCalendarStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final day = now.add(Duration(days: index));
          final isSelected = index == 0;

          const labels = [
            'الأحد',
            'الإثنين',
            'الثلاثاء',
            'الأربعاء',
            'الخميس',
            'الجمعة',
            'السبت',
          ];

          return Container(
            width: 64,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF19A7A8)
                  : context.adaptiveSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF19A7A8)
                    : context.adaptiveStroke,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  labels[day.weekday % 7],
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : context.adaptiveTextSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${day.day}',
                  style: TextStyle(
                    color:
                        isSelected ? Colors.white : context.adaptiveTextPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

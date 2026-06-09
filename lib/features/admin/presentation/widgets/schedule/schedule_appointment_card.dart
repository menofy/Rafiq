import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/data/models/schedule/schedule_models.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_schedule_status_helper.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';

class ScheduleAppointmentCard extends StatelessWidget {
  const ScheduleAppointmentCard({
    super.key,
    required this.item,
    required this.isSubmitting,
    required this.onComplete,
    required this.onRefresh,
  });

  final AdminScheduleAppointmentViewModel item;
  final bool isSubmitting;
  final VoidCallback onComplete;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        AdminScheduleStatusHelper.colorFor(item.appointment.status);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AdminSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.startTime,
                      style: TextStyle(
                        color: context.adaptiveTextPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                    Text(
                      'إلى ${item.endTime}',
                      style: TextStyle(
                        color: context.adaptiveTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.childName,
                        style: TextStyle(
                          color: context.adaptiveTextSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AdminStatusChip(
                        label: item.statusLabel,
                        color: statusColor.withValues(alpha: 0.12),
                        textColor: statusColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.place_outlined,
                  size: 15,
                  color: context.adaptiveTextSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  'أونلاين',
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.person_outline_rounded,
                  size: 15,
                  color: context.adaptiveTextSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  item.childName,
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : item.isActive
                        ? onComplete
                        : onRefresh,
                style: ElevatedButton.styleFrom(
                  backgroundColor: statusColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(item.actionLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

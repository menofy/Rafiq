import 'package:flutter/material.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/features/workspace/helpers/workspace_formatters.dart';

import 'package:rafiq_app/features/workspace/presentation/widgets/workspace_card.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/workspace_list_with_action.dart';

class WorkspaceAppointmentsTab extends StatelessWidget {
  const WorkspaceAppointmentsTab({
    super.key,
    required this.items,
    required this.onCreate,
    required this.onCancel,
    required this.onComplete,
  });

  final List<Appointment> items;
  final Future<void> Function()? onCreate;
  final Future<void> Function(Appointment item) onCancel;
  final Future<void> Function(Appointment item) onComplete;
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: WorkspaceListWithAction(
        title: 'المواعيد',
        buttonLabel: 'موعد جديد',
        onTap: onCreate,
        emptyTitle: 'لا توجد مواعيد',
        emptySubtitle: 'ابدأ بإضافة موعد جديد.',
        children: items.map((item) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: WorkspaceCard(
              title: formatWorkspaceDateTime(item.scheduledAtUtc),
              lines: [
                'الحالة: ${item.status.displayName}',
                'المدة: ${item.durationMinutes} دقيقة',
                'الملاحظات: ${(item.notes == null || item.notes!.trim().isEmpty) ? 'لا توجد' : item.notes!}',
              ],
              footer: Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  OutlinedButton(
                    onPressed: item.status == AppointmentStatus.scheduled
                        ? () => onCancel(item)
                        : null,
                    child: const Text('حذف'),
                  ),
                  OutlinedButton(
                    onPressed: item.status == AppointmentStatus.scheduled
                        ? () => onComplete(item)
                        : null,
                    child: const Text('إنهاء'),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/session.dart';
import 'package:rafiq_app/features/workspace/helpers/workspace_formatters.dart';

import 'package:rafiq_app/features/workspace/presentation/widgets/workspace_card.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/workspace_list_with_action.dart';

class WorkspaceSessionsTab extends StatelessWidget {
  const WorkspaceSessionsTab({
    super.key,
    required this.items,
    this.onStart,
    this.onSubmit,
  });

  final List<Session> items;
  final Future<void> Function()? onStart;
  final Future<void> Function(String id)? onSubmit;

  @override
  Widget build(BuildContext context) {
    return WorkspaceListWithAction(
      title: 'الجلسات',
      buttonLabel: 'جلسة جديدة',
      onTap: onStart,
      emptyTitle: 'لا توجد جلسات',
      emptySubtitle: 'ابدأ أول جلسة.',
      children: items.map((item) {
        final hasVideo =
            item.mediaId != null && item.mediaId!.trim().isNotEmpty;
        final result = item.result;
        final accuracyScore = result == null
            ? null
            : (result.accuracyScore <= 1
                ? result.accuracyScore * 100
                : result.accuracyScore);
        final lines = <String>[
          'الحالة: ${item.status.displayName}',
          'الوقت: ${formatWorkspaceDateTime(item.createdAtUtc)}',
          'الفيديو: ${hasVideo ? 'تم الرفع' : 'لم يتم الرفع'}',
        ];

        if (result != null) {
          lines.addAll([
            'دقة الأداء: ${accuracyScore!.toStringAsFixed(0)}%',
            'التكرارات المنفذة: ${result.repetitionCount}',
            'عدد الأخطاء: ${result.mistakeCount}',
            'ملاحظات الذكاء الاصطناعي: ${result.feedback.trim().isEmpty ? 'لا توجد' : result.feedback}',
          ]);
        } else {
          lines.add('التحليل: في انتظار رفع الفيديو');
        }

        final Widget footer;
        if (!hasVideo) {
          footer = OutlinedButton(
            onPressed: onSubmit == null ? null : () => onSubmit!(item.id),
            child: const Text('رفع فيديو التنفيذ'),
          );
        } else if (result != null) {
          footer = const OutlinedButton(
            onPressed: null,
            child: Text('تم تحليل الجلسة'),
          );
        } else {
          footer = const OutlinedButton(
            onPressed: null,
            child: Text('جاري تحليل الفيديو'),
          );
        }

        return WorkspaceCard(
          title: 'جلسة #${item.id}',
          lines: lines,
          footer: footer,
        );
      }).toList(),
    );
  }
}

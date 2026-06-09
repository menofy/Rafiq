import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/reports/progress_report.dart';

import 'package:rafiq_app/features/workspace/presentation/widgets/workspace_card.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/workspace_list_with_action.dart';

class WorkspaceProgressTab extends StatelessWidget {
  const WorkspaceProgressTab({
    super.key,
    required this.items,
    this.onGenerate,
  });

  final List<ProgressReport> items;
  final Future<void> Function()? onGenerate;

  @override
  Widget build(BuildContext context) {
    return WorkspaceListWithAction(
      title: 'تقارير التقدم',
      buttonLabel: 'توليد تقرير',
      onTap: onGenerate,
      emptyTitle: 'لا توجد تقارير تقدم',
      emptySubtitle: 'ولّد أول تقرير تقدم.',
      children: items.map((item) {
        return WorkspaceCard(
          title: 'تقرير #${item.id}',
          lines: [
            'الفترة: ${item.fromDate.toString().split(' ').first} ← ${item.toDate.toString().split(' ').first}',
            'التحسن: ${item.improvementPercentage.toStringAsFixed(1)}%',
            'الملخص: ${item.summary}',
          ],
        );
      }).toList(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/features/workspace/helpers/workspace_formatters.dart';
import 'package:rafiq_app/features/workspace/presentation/dialogs/shared/workspace_dialog_shared.dart';

class WorkspaceDateRangeDraft {
  const WorkspaceDateRangeDraft({
    required this.fromDate,
    required this.toDate,
  });

  final String fromDate;
  final String toDate;
}

Future<WorkspaceDateRangeDraft?> showWorkspaceDateRangeDraft(
  BuildContext context,
) async {
  final now = DateTime.now();
  final fromController = TextEditingController(
    text: formatWorkspaceDateOnly(now.subtract(const Duration(days: 30))),
  );
  final toController = TextEditingController(
    text: formatWorkspaceDateOnly(now),
  );

  final result = await showModalBottomSheet<WorkspaceDateRangeDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;
          final surfaceColor = isDark ? const Color(0xFF151E20) : Colors.white;
          final sectionColor =
              isDark ? const Color(0xFF1B2729) : const Color(0xFFF7FBFB);
          final borderColor = isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xFFDCE8EA);

          return Padding(
            padding: EdgeInsets.only(
              right: AppSpacing.md,
              left: AppSpacing.md,
              top: AppSpacing.lg,
              bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Container(
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: isDark ? 0.34 : 0.12),
                      blurRadius: 34,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const WorkspaceBottomSheetHandle(),
                      const SizedBox(height: AppSpacing.md),
                      WorkspaceDialogHeroBanner(
                        title: 'توليد تقرير التقدم',
                        subtitle:
                            'اختر الفترة التي تريد قياسها، وسنجهز لك قراءة مختصرة للتطور العلاجي.',
                        icon: Icons.trending_up_rounded,
                        accent: AppColor.primaryColor,
                        gradientColors: const [
                          Color(0xFF0E7490),
                          Color(0xFF169B9D),
                          Color(0xFF215A7A),
                        ],
                        metrics: [
                          WorkspaceHeroMetricData(
                            label: 'مدة الفترة',
                            value: resolveProgressRangeDurationLabel(
                              fromController.text.trim(),
                              toController.text.trim(),
                            ),
                          ),
                          WorkspaceHeroMetricData(
                            label: 'من',
                            value: fromController.text.trim(),
                          ),
                          WorkspaceHeroMetricData(
                            label: 'إلى',
                            value: toController.text.trim(),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: sectionColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const WorkspaceDialogSectionHeader(
                              title: 'الفترة الزمنية',
                              subtitle:
                                  'استخدم صيغة `YYYY-MM-DD` أو اختر واحدة من الفترات السريعة.',
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: buildStyledTextField(
                                    controller: toController,
                                    label: 'تاريخ النهاية',
                                    icon: Icons.event_rounded,
                                    hint: 'YYYY-MM-DD',
                                    onChanged: (_) => setModalState(() {}),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: buildStyledTextField(
                                    controller: fromController,
                                    label: 'تاريخ البداية',
                                    icon: Icons.calendar_today_rounded,
                                    hint: 'YYYY-MM-DD',
                                    onChanged: (_) => setModalState(() {}),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.end,
                                children: [
                                  ProgressRangePresetChip(
                                    label: '7 أيام',
                                    onTap: () {
                                      final range =
                                          resolveProgressPresetRange(7);
                                      fromController.text = range.$1;
                                      toController.text = range.$2;
                                      setModalState(() {});
                                    },
                                  ),
                                  ProgressRangePresetChip(
                                    label: '14 يومًا',
                                    onTap: () {
                                      final range =
                                          resolveProgressPresetRange(14);
                                      fromController.text = range.$1;
                                      toController.text = range.$2;
                                      setModalState(() {});
                                    },
                                  ),
                                  ProgressRangePresetChip(
                                    label: '30 يومًا',
                                    onTap: () {
                                      final range =
                                          resolveProgressPresetRange(30);
                                      fromController.text = range.$1;
                                      toController.text = range.$2;
                                      setModalState(() {});
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColor.primaryColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color:
                                AppColor.primaryColor.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'ما الذي ستحصل عليه؟',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'ملخص تلقائي للفترة + قراءة أولية للتحسن + ربط أوضح بين الجلسات والنتائج.',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.72),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColor.primaryColor,
                                AppColor.primaryDark,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColor.primaryColor.withValues(
                                  alpha: 0.36,
                                ),
                                blurRadius: 18,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () {
                                Navigator.of(context).pop(
                                  WorkspaceDateRangeDraft(
                                    fromDate: fromController.text.trim(),
                                    toDate: toController.text.trim(),
                                  ),
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 17),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.trending_up_rounded,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'توليد التقرير',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );

  return result;
}

class ProgressRangePresetChip extends StatelessWidget {
  const ProgressRangePresetChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      backgroundColor: AppColor.primaryColor.withValues(alpha: 0.10),
      side: BorderSide(
        color: AppColor.primaryColor.withValues(alpha: 0.16),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      label: Text(
        label,
        style: const TextStyle(
          color: AppColor.primaryColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

String resolveProgressRangeDurationLabel(String fromDate, String toDate) {
  final from = DateTime.tryParse(fromDate);
  final to = DateTime.tryParse(toDate);
  if (from == null || to == null) {
    return 'غير محسوبة';
  }

  final days = to.difference(from).inDays + 1;
  if (days <= 0) {
    return 'راجع التواريخ';
  }
  if (days == 1) {
    return 'يوم واحد';
  }
  return '$days يومًا';
}

(String, String) resolveProgressPresetRange(int days) {
  final now = DateTime.now();
  final from = now.subtract(Duration(days: days - 1));
  return (
    formatWorkspaceDateOnly(from),
    formatWorkspaceDateOnly(now),
  );
}

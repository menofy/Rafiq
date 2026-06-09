import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/reports/progress_report.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/workspace/helpers/workspace_formatters.dart';
import 'package:rafiq_app/features/workspace/presentation/utils/workspace_helpers.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/progress_detail_metric_tile.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/progress_detail_info_pill.dart';

Future<void> showProgressReportDetailsSheet(
  BuildContext context,
  ProgressReport report,
) async {
  final accent = resolveProgressDetailAccent(report.improvementPercentage);
  final headline = resolveProgressDetailHeadline(
    report.improvementPercentage,
  );

  await showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: FractionallySizedBox(
          heightFactor: 0.92,
          child: Container(
            decoration: BoxDecoration(
              color: context.adaptiveSurface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Center(
                    child: Container(
                      width: 52,
                      height: 5,
                      decoration: BoxDecoration(
                        color: context.adaptiveStroke.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          accent,
                          AppColor.primaryColor,
                          AppColor.primaryDark,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.primaryDark.withValues(alpha: 0.22),
                          blurRadius: 24,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: -30,
                          left: -8,
                          child: Container(
                            width: 104,
                            height: 104,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -38,
                          right: -22,
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.12),
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.auto_graph_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'تقرير تقدم',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              headline,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                height: 1.05,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${report.fromDate} ← ${report.toDate}',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.86),
                                fontSize: 13,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ProgressDetailMetricTile(
                                    label: 'التحسن',
                                    value:
                                        '${report.improvementPercentage.toStringAsFixed(1)}%',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ProgressDetailMetricTile(
                                    label: 'الجلسات',
                                    value: report.sessionFrequency.toString(),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ProgressDetailMetricTile(
                                    label: 'تاريخ الإنشاء',
                                    value: report.createdAtUtc
                                        .toLocal()
                                        .toString()
                                        .split(' ')
                                        .first,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'قراءة سريعة',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Text(
                      report.summary.trim().isEmpty
                          ? 'لا يوجد ملخص نصي لهذا التقرير حتى الآن، لكن بيانات الفترة والتحسن محفوظة ويمكن الرجوع لها.'
                          : report.summary,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: context.adaptiveTextSecondary,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'معلومات التقرير',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ProgressDetailInfoPill(
                        icon: Icons.calendar_today_rounded,
                        label: 'من ${report.fromDate}',
                        accent: accent,
                      ),
                      ProgressDetailInfoPill(
                        icon: Icons.event_rounded,
                        label: 'إلى ${report.toDate}',
                        accent: accent,
                      ),
                      ProgressDetailInfoPill(
                        icon: Icons.play_circle_fill_rounded,
                        label: '${report.sessionFrequency} جلسات مرتبطة',
                        accent: accent,
                      ),
                      ProgressDetailInfoPill(
                        icon: Icons.schedule_rounded,
                        label: formatWorkspaceDateTimeWith12Hour(
                            report.createdAtUtc),
                        accent: accent,
                      ),
                    ],
                  ),
                  if (report.accuracyTrendsJson.trim().isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.adaptiveSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: context.adaptiveStroke.withValues(
                            alpha: 0.52,
                          ),
                        ),
                        boxShadow: AppShadows.card(context.isDarkMode),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.insights_rounded,
                              color: accent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'تم حفظ اتجاهات الدقة ضمن التقرير ويمكن الاستفادة منها لاحقًا في التحليلات الأعمق.',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: context.adaptiveTextSecondary,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

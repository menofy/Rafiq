import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/core/models/reports/progress_report.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/features/workspace/helpers/workspace_formatters.dart';

import 'package:rafiq_app/features/workspace/presentation/tabs/overview_tab.dart'
    show resolveLatestProgress, truncateText;
import 'package:rafiq_app/features/workspace/presentation/widgets/overview_section_heading.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/plans_hero_metric.dart';

class WorkspaceReportsTab extends StatelessWidget {
  const WorkspaceReportsTab({
    super.key,
    required this.medicalReports,
    required this.progressReports,
    this.onCreateMedical,
    this.onDeleteMedical,
    required this.onDownloadMedical,
    this.onGenerateProgress,
    this.onViewProgressReport,
  });

  final List<MedicalReport> medicalReports;
  final List<ProgressReport> progressReports;
  final Future<void> Function()? onCreateMedical;
  final Future<void> Function(String id)? onDeleteMedical;
  final Future<void> Function(String id) onDownloadMedical;
  final Future<void> Function()? onGenerateProgress;
  final Future<void> Function(ProgressReport)? onViewProgressReport;

  @override
  Widget build(BuildContext context) {
    final isEmpty = medicalReports.isEmpty && progressReports.isEmpty;
    final latestMedical = medicalReports.isEmpty
        ? null
        : medicalReports.reduce(
            (first, second) => first.createdAtUtc.isAfter(second.createdAtUtc)
                ? first
                : second,
          );
    final latestProgress = resolveLatestProgress(progressReports);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          WorkspaceReportsHero(
            medicalCount: medicalReports.length,
            progressCount: progressReports.length,
            latestMedical: latestMedical,
            latestProgress: latestProgress,
            onCreate: onCreateMedical,
            onGenerateProgress: onGenerateProgress,
          ),
          const SizedBox(height: AppSpacing.lg),
          OverviewSectionHeading(
            title: isEmpty ? 'مركز التقارير' : 'أرشيف التقارير',
            subtitle: isEmpty
                ? 'ابدأ أول تقرير طبي أو تقرير تقدم حتى تتحول المتابعة لسجل أوضح وأغنى.'
                : 'كل تقرير هنا يضيف طبقة أوضح للفهم والمتابعة واتخاذ القرار.',
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isEmpty)
            WorkspaceReportsEmptyState(
              onCreate: onCreateMedical,
              onGenerateProgress: onGenerateProgress,
            )
          else ...[
            if (progressReports.isNotEmpty) ...[
              const OverviewSectionHeading(
                title: 'تقارير التقدم',
                subtitle:
                    'قراءة علاجية سريعة توضح التحسن والفترة وعدد الجلسات المرتبطة.',
              ),
              const SizedBox(height: AppSpacing.sm),
              ...progressReports.reversed.map(
                (item) => WorkspaceProgressReportCard(
                  report: item,
                  onView: onViewProgressReport,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            if (medicalReports.isNotEmpty) ...[
              const OverviewSectionHeading(
                title: 'التقارير الطبية',
                subtitle:
                    'ملفات مرفقة يمكن الرجوع لها سريعًا مع ملاحظات الحالة والإجراءات.',
              ),
              const SizedBox(height: AppSpacing.sm),
              ...medicalReports.reversed.map(
                (item) => WorkspaceMedicalReportCard(
                  report: item,
                  onDelete: onDeleteMedical,
                  onDownload: onDownloadMedical,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class WorkspaceReportsHero extends StatelessWidget {
  const WorkspaceReportsHero({
    required this.medicalCount,
    required this.progressCount,
    required this.latestMedical,
    required this.latestProgress,
    required this.onCreate,
    required this.onGenerateProgress,
  });

  final int medicalCount;
  final int progressCount;
  final MedicalReport? latestMedical;
  final ProgressReport? latestProgress;
  final Future<void> Function()? onCreate;
  final Future<void> Function()? onGenerateProgress;

  @override
  Widget build(BuildContext context) {
    final totalReports = medicalCount + progressCount;
    final highlightText = _resolveReportsHighlightText(
      latestMedical: latestMedical,
      latestProgress: latestProgress,
    );

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF0E7490),
            Color(0xFF169B9D),
            Color(0xFF215A7A),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryDark.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -36,
            left: -18,
            child: Container(
              width: 116,
              height: 116,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -48,
            right: -18,
            child: Container(
              width: 148,
              height: 148,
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
                  if (onCreate != null)
                    Expanded(
                      child: ReportsHeroActionButton(
                        label: 'إضافة تقرير',
                        icon: Icons.add_rounded,
                        onTap: () => onCreate!(),
                      ),
                    ),
                  if (onCreate != null && onGenerateProgress != null)
                    const SizedBox(width: 10),
                  if (onGenerateProgress != null)
                    Expanded(
                      child: ReportsHeroActionButton(
                        label: 'تقدم سريع',
                        icon: Icons.auto_graph_rounded,
                        onTap: () => onGenerateProgress!(),
                        filled: false,
                      ),
                    ),
                ],
              ),
              if (onCreate != null || onGenerateProgress != null)
                const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: const Icon(
                      Icons.medical_information_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.insert_drive_file_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$totalReports سجل',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'التقارير الطبية',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _resolveReportsHeroBody(
                  medicalCount: medicalCount,
                  progressCount: progressCount,
                ),
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontSize: 13,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'آخر حركة مهمة',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.90),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      highlightText,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: PlansHeroMetric(
                      label: 'التقارير الطبية',
                      value: medicalCount.toString(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PlansHeroMetric(
                      label: 'تقارير التقدم',
                      value: progressCount.toString(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PlansHeroMetric(
                      label: 'إجمالي السجل',
                      value: totalReports.toString(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReportsHeroActionButton extends StatelessWidget {
  const ReportsHeroActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final background =
        filled ? Colors.white : Colors.white.withValues(alpha: 0.12);
    final foreground = filled ? AppColor.primaryDark : Colors.white;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: filled ? 0 : 0.18),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: foreground, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WorkspaceReportsEmptyState extends StatelessWidget {
  const WorkspaceReportsEmptyState({
    required this.onCreate,
    required this.onGenerateProgress,
  });

  final Future<void> Function()? onCreate;
  final Future<void> Function()? onGenerateProgress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: context.adaptiveStroke.withValues(alpha: 0.55),
        ),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColor.primaryColor.withValues(alpha: 0.18),
                  AppColor.primaryColor.withValues(alpha: 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.description_rounded,
              color: AppColor.primaryColor,
              size: 30,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'لا توجد تقارير بعد',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ابدأ بتقرير طبي مرفوع أو تقرير تقدم مولّد من الجلسات حتى يكون للطفل سجل علاجي أقوى وأسهل للمراجعة.',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextSecondary.withValues(alpha: 0.84),
              height: 1.6,
            ),
          ),
          if (onCreate != null || onGenerateProgress != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 10,
              runSpacing: 10,
              children: [
                if (onCreate != null)
                  ElevatedButton.icon(
                    onPressed: () => onCreate!(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    label: const Text(
                      'إضافة تقرير',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                if (onGenerateProgress != null)
                  TextButton.icon(
                    onPressed: () => onGenerateProgress!(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColor.primaryColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: AppColor.primaryColor.withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.trending_up_rounded),
                    label: const Text(
                      'تقرير تقدم',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class WorkspaceProgressReportCard extends StatelessWidget {
  const WorkspaceProgressReportCard({
    required this.report,
    required this.onView,
  });

  final ProgressReport report;
  final Future<void> Function(ProgressReport report)? onView;

  @override
  Widget build(BuildContext context) {
    final accent = _resolveProgressAccent(report.improvementPercentage);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            context.adaptiveSurface,
            accent.withValues(alpha: context.isDarkMode ? 0.16 : 0.07),
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: 0.18),
        ),
        boxShadow: [
          ...AppShadows.card(context.isDarkMode),
          BoxShadow(
            color: accent.withValues(alpha: context.isDarkMode ? 0.12 : 0.08),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onView == null ? null : () => onView!(report),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    if (onView != null)
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: accent.withValues(alpha: 0.60),
                      ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_graph_rounded,
                            color: accent,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'تقرير تقدم',
                            style: TextStyle(
                              color: accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Center(
                        child: Text(
                          '${report.improvementPercentage.toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: accent,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _resolveProgressHeadline(
                                report.improvementPercentage),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: context.adaptiveTextPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${report.fromDate} ← ${report.toDate}',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: context.adaptiveTextSecondary
                                  .withValues(alpha: 0.80),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ReportMetricPill(
                      icon: Icons.stacked_line_chart_rounded,
                      label:
                          'تحسن ${report.improvementPercentage.toStringAsFixed(1)}%',
                      accent: accent,
                    ),
                    ReportMetricPill(
                      icon: Icons.play_circle_fill_rounded,
                      label: '${report.sessionFrequency} جلسات',
                      accent: accent,
                    ),
                    ReportMetricPill(
                      icon: Icons.schedule_rounded,
                      label: formatWorkspaceDateTimeWith12Hour(
                          report.createdAtUtc),
                      accent: accent,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    truncateText(
                      report.summary.trim().isEmpty
                          ? 'لا يوجد ملخص نصي لهذا التقرير حتى الآن.'
                          : report.summary,
                      150,
                    ),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: context.adaptiveTextSecondary,
                      height: 1.55,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WorkspaceMedicalReportCard extends StatelessWidget {
  const WorkspaceMedicalReportCard({
    required this.report,
    required this.onDelete,
    required this.onDownload,
  });

  final MedicalReport report;
  final Future<void> Function(String id)? onDelete;
  final Future<void> Function(String id) onDownload;

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFE8B547);
    final note = report.notes?.trim();
    final hasFile = report.mediaId != null && report.mediaId!.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            context.adaptiveSurface,
            accent.withValues(alpha: context.isDarkMode ? 0.12 : 0.06),
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: 0.20),
        ),
        boxShadow: [
          ...AppShadows.card(context.isDarkMode),
          BoxShadow(
            color: accent.withValues(alpha: context.isDarkMode ? 0.10 : 0.08),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        hasFile
                            ? Icons.picture_as_pdf_rounded
                            : Icons.description_outlined,
                        color: accent,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        hasFile ? 'PDF مرفق' : 'بدون ملف',
                        style: const TextStyle(
                          color: accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  'تقرير طبي',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                ReportMetricPill(
                  icon: Icons.schedule_rounded,
                  label: formatWorkspaceDateTimeWith12Hour(report.createdAtUtc),
                  accent: accent,
                ),
                ReportMetricPill(
                  icon: Icons.verified_rounded,
                  label: hasFile ? 'جاهز للتنزيل' : 'معلومة محفوظة',
                  accent: accent,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                note == null || note.isEmpty
                    ? 'لا توجد ملاحظات مضافة لهذا التقرير الطبي.'
                    : note,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: context.adaptiveTextSecondary,
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                ElevatedButton.icon(
                  onPressed: () => onDownload(report.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black87,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text(
                    'تحميل',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                if (onDelete != null)
                  TextButton.icon(
                    onPressed: () => onDelete!(report.id),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColor.error,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: AppColor.error.withValues(alpha: 0.24),
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text(
                      'حذف',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ReportMetricPill extends StatelessWidget {
  const ReportMetricPill({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

String _resolveReportsHeroBody({
  required int medicalCount,
  required int progressCount,
}) {
  if (medicalCount == 0 && progressCount == 0) {
    return 'حوّل كل متابعة إلى سجل مرتب يجمع ملفات الأطباء وقراءات التقدم في مكان واحد.';
  }
  if (progressCount == 0) {
    return 'التقارير الطبية موجودة، والخطوة التالية المثالية هي توليد تقرير تقدم يعكس أثر الجلسات.';
  }
  if (medicalCount == 0) {
    return 'تقارير التقدم موجودة بالفعل، وإضافة تقرير طبي ستكمل الصورة العلاجية بشكل أقوى.';
  }
  return 'لديك الآن سجل علاجي متوازن بين الملفات الطبية وقياسات التقدم المستمر.';
}

String _resolveReportsHighlightText({
  required MedicalReport? latestMedical,
  required ProgressReport? latestProgress,
}) {
  if (latestMedical == null && latestProgress == null) {
    return 'ابدأ أول تقرير حتى تظهر هنا آخر حركة مؤثرة داخل الملف العلاجي.';
  }

  if (latestProgress == null) {
    return 'آخر تقرير طبي تم رفعه في ${formatWorkspaceDateTimeWith12Hour(latestMedical!.createdAtUtc)}.';
  }

  if (latestMedical == null) {
    return 'آخر تقرير تقدم سجّل ${latestProgress.improvementPercentage.toStringAsFixed(1)}% تحسن خلال ${latestProgress.fromDate} ← ${latestProgress.toDate}.';
  }

  if (latestProgress.createdAtUtc.isAfter(latestMedical.createdAtUtc)) {
    return 'آخر قراءة تقدم سجّلت ${latestProgress.improvementPercentage.toStringAsFixed(1)}% تحسن خلال ${latestProgress.fromDate} ← ${latestProgress.toDate}.';
  }

  return 'آخر تقرير طبي تم رفعه في ${formatWorkspaceDateTimeWith12Hour(latestMedical.createdAtUtc)}.';
}

Color _resolveProgressAccent(double improvementPercentage) {
  if (improvementPercentage >= 70) {
    return const Color(0xFF0E9F6E);
  }
  if (improvementPercentage >= 35) {
    return const Color(0xFF0E7490);
  }
  return AppColor.primaryColor;
}

String _resolveProgressHeadline(double improvementPercentage) {
  if (improvementPercentage >= 70) {
    return 'قفزة علاجية قوية';
  }
  if (improvementPercentage >= 35) {
    return 'تقدم واضح ومستقر';
  }
  return 'المتابعة بدأت تتحرك';
}

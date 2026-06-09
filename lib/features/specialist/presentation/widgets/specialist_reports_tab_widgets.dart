import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_reports_filters.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/report_filter_chip.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/sheet_action_tile.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/premium_report_card.dart';

class SpecialistReportsLoadingState extends StatelessWidget {
  const SpecialistReportsLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}

class SpecialistReportsResultsHeader extends StatelessWidget {
  const SpecialistReportsResultsHeader({
    required this.visibleCount,
    required this.onRefresh,
    super.key,
  });

  final int visibleCount;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TextButton.icon(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('تحديث'),
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'أحدث النتائج',
              style: TextStyle(
                color: context.adaptiveTextPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$visibleCount تقرير ظاهر الآن',
              style: TextStyle(
                color: context.adaptiveTextSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class SpecialistReportsFilterCard extends StatelessWidget {
  const SpecialistReportsFilterCard({
    required this.totalReports,
    required this.progressCount,
    required this.medicalCount,
    required this.selectedFilter,
    required this.onFilterChanged,
    super.key,
  });

  final int totalReports;
  final int progressCount;
  final int medicalCount;
  final SpecialistReportFilter selectedFilter;
  final ValueChanged<SpecialistReportFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return SpecialistSurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'تصفية التقارير',
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'استعرض كل التقارير أو ركّز على نوع محدد.',
            textAlign: TextAlign.right,
            style: TextStyle(color: context.adaptiveTextSecondary),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Row(
              children: [
                ReportFilterChip(
                  label: 'الكل',
                  count: totalReports,
                  selected: selectedFilter == SpecialistReportFilter.all,
                  onTap: () => onFilterChanged(SpecialistReportFilter.all),
                ),
                const SizedBox(width: 8),
                ReportFilterChip(
                  label: 'تقارير تقدم',
                  count: progressCount,
                  selected: selectedFilter == SpecialistReportFilter.progress,
                  onTap: () => onFilterChanged(SpecialistReportFilter.progress),
                ),
                const SizedBox(width: 8),
                ReportFilterChip(
                  label: 'تقارير طبية',
                  count: medicalCount,
                  selected: selectedFilter == SpecialistReportFilter.medical,
                  onTap: () => onFilterChanged(SpecialistReportFilter.medical),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SpecialistReportList extends StatelessWidget {
  const SpecialistReportList({
    required this.reports,
    required this.onReportTap,
    super.key,
  });

  final List<UnifiedReport> reports;
  final void Function(UnifiedReport report) onReportTap;

  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) {
      return const AppEmptyState(
        title: 'لا توجد تقارير',
        subtitle: 'ابدأ بتوليد تقرير تقدم أو رفع تقرير طبي جديد.',
      );
    }

    return Column(
      children: reports.asMap().entries.map((entry) {
        final index = entry.key;
        final report = entry.value;

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(
              milliseconds: 220 + (index * 45).clamp(0, 420),
            ),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, (1 - value) * 18),
                  child: child,
                ),
              );
            },
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: () => onReportTap(report),
              child: PremiumReportCard(report: report),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class SpecialistAddReportSheet extends StatelessWidget {
  const SpecialistAddReportSheet({
    required this.onCreateProgress,
    required this.onUploadMedical,
    super.key,
  });

  final VoidCallback onCreateProgress;
  final VoidCallback onUploadMedical;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SpecialistSurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: context.adaptiveStroke,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'إضافة تقرير جديد',
              style: TextStyle(
                color: context.adaptiveTextPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'اختر نوع التقرير الذي تريد إضافته لهذا القسم.',
              textAlign: TextAlign.right,
              style: TextStyle(color: context.adaptiveTextSecondary),
            ),
            const SizedBox(height: 18),
            SheetActionTile(
              title: 'تقرير تقدم علاجي',
              subtitle: 'توليد ملخص تلقائي من الجلسات المسجلة خلال فترة محددة.',
              icon: Icons.trending_up_rounded,
              tintColor: AppColor.primaryColor,
              onTap: onCreateProgress,
            ),
            const SizedBox(height: 10),
            SheetActionTile(
              title: 'رفع تقرير طبي',
              subtitle: 'إرفاق ملف PDF وربطه مباشرة بملف الطفل.',
              icon: Icons.file_upload_outlined,
              tintColor: const Color(0xFFE8B547),
              onTap: onUploadMedical,
            ),
          ],
        ),
      ),
    );
  }
}

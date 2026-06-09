import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_report_form_helpers.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistReportPeriodSummaryCard extends StatelessWidget {
  const SpecialistReportPeriodSummaryCard({
    super.key,
    required this.fromDate,
    required this.toDate,
  });

  final DateTime fromDate;
  final DateTime toDate;

  @override
  Widget build(BuildContext context) {
    final fromDateLabel = SpecialistReportFormHelpers.formatDate(fromDate);
    final toDateLabel = SpecialistReportFormHelpers.formatDate(toDate);
    final periodDays = SpecialistReportFormHelpers.periodDays(
      fromDate: fromDate,
      toDate: toDate,
    );

    return SpecialistSurfaceCard(
      border: Border.all(
        color: AppColor.primaryColor.withValues(alpha: 0.12),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColor.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.query_stats_rounded,
              color: AppColor.primaryColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$fromDateLabel ← $toDateLabel',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'سيتم تحليل $periodDays يومًا من البيانات المسجلة.',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SpecialistReportFormInfoCard extends StatelessWidget {
  const SpecialistReportFormInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SpecialistSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF7F6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: AppColor.primaryColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'يعتمد التقرير على الجلسات والتحليلات المسجلة فعليًا داخل الفترة المحددة، لذلك قد تظهر قيم صفرية إذا لم تكن هناك بيانات كافية.',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: context.adaptiveTextSecondary,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

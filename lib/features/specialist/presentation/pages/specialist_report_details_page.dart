import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_report_details_helpers.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_report_details_widgets.dart';

class SpecialistReportDetailsPage extends StatelessWidget {
  const SpecialistReportDetailsPage({
    super.key,
    required this.report,
  });

  final SpecialistReportViewData report;

  @override
  Widget build(BuildContext context) {
    final details = SpecialistReportDetailsData.fromReport(report);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('تفاصيل التقرير'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SpecialistReportDetailsHeroCard(data: details),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SpecialistReportMetricBox(
                  title: 'عدد الجلسات',
                  value: '${details.report.sessionFrequency}',
                  subtitle: 'جلسات محللة',
                  icon: Icons.calendar_today_outlined,
                  color: const Color(0xFF1177CC),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SpecialistReportMetricBox(
                  title: 'نسبة التحسن',
                  value: '${details.report.score}%',
                  subtitle: 'النتيجة الحالية',
                  icon: Icons.show_chart_rounded,
                  color: AppColor.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SpecialistReportMetricBox(
            title: 'متوسط الدقة',
            value: details.averageAccuracy == null
                ? '--'
                : '${details.averageAccuracy}%',
            subtitle: details.hasTrend
                ? 'أعلى ${details.highestAccuracy}% • أقل ${details.lowestAccuracy}%'
                : 'لا توجد بيانات تحليلية',
            icon: Icons.analytics_outlined,
            color: const Color(0xFF7A5AF8),
          ),
          const SizedBox(height: 16),
          SpecialistReportInfoCard(data: details),
          const SizedBox(height: 16),
          SpecialistReportSummaryCard(summary: details.report.summary),
          const SizedBox(height: 16),
          SpecialistReportTrendCard(trend: details.trend),
        ],
      ),
    );
  }
}

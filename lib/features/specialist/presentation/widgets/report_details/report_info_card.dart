import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_report_details_helpers.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/report_details/report_info_row.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistReportInfoCard extends StatelessWidget {
  const SpecialistReportInfoCard({
    super.key,
    required this.data,
  });

  final SpecialistReportDetailsData data;

  @override
  Widget build(BuildContext context) {
    return SpecialistSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'بطاقة التقرير',
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          SpecialistReportInfoRow(
            label: 'رقم التقرير',
            value: data.report.reportId,
          ),
          SpecialistReportInfoRow(
            label: 'الفترة',
            value: data.periodLabel,
          ),
          SpecialistReportInfoRow(
            label: 'تاريخ الإنشاء',
            value: data.reportDateLabel,
          ),
        ],
      ),
    );
  }
}

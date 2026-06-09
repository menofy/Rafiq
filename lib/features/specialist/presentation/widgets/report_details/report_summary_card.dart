import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistReportSummaryCard extends StatelessWidget {
  const SpecialistReportSummaryCard({
    super.key,
    required this.summary,
  });

  final String summary;

  @override
  Widget build(BuildContext context) {
    return SpecialistSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF7F6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.subject_rounded,
                  color: AppColor.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'الملخص العلاجي',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            summary,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextSecondary,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}

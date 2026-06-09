import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class SpecialistReportFormSteps extends StatelessWidget {
  const SpecialistReportFormSteps({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: [
        SpecialistReportFormStepPill(
          step: '1',
          label: 'اختر الطفل',
          icon: Icons.child_care_rounded,
        ),
        SpecialistReportFormStepPill(
          step: '2',
          label: 'حدد الفترة',
          icon: Icons.date_range_rounded,
        ),
        SpecialistReportFormStepPill(
          step: '3',
          label: 'ولّد التقرير',
          icon: Icons.auto_awesome_rounded,
        ),
      ],
    );
  }
}

class SpecialistReportFormStepPill extends StatelessWidget {
  const SpecialistReportFormStepPill({
    super.key,
    required this.step,
    required this.label,
    required this.icon,
  });

  final String step;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: context.adaptiveStroke.withValues(alpha: 0.75),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppColor.primaryColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                step,
                style: const TextStyle(
                  color: AppColor.primaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 6),
          Icon(icon, size: 15, color: AppColor.primaryColor),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_medical_report_details_helpers.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class MedicalReportDetailsHeroCard extends StatelessWidget {
  const MedicalReportDetailsHeroCard({
    super.key,
    required this.data,
  });

  final SpecialistMedicalReportDetailsData data;

  @override
  Widget build(BuildContext context) {
    return SpecialistGradientCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.description_rounded,
              color: Colors.white,
              size: 38,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'تقرير طبي مرفق',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  data.childName,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  data.reportDateLabel,
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class MedicalReportHeaderCard extends StatelessWidget {
  const MedicalReportHeaderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SpecialistGradientCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.file_upload_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'رفع تقرير طبي',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'أرفق ملف PDF للحالة، وأضف ملاحظات مختصرة إذا احتجت، ثم ارفعه مباشرة إلى ملف الطفل.',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.55,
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

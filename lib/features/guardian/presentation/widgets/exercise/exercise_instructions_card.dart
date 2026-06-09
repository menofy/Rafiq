import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';

class ExerciseInstructionsCard extends StatelessWidget {
  const ExerciseInstructionsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: const [
          Text(
            'قبل البدء',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12),
          _InstructionLine(
            text: 'ضع الطفل في إضاءة جيدة ويظهر الجسم كاملًا داخل الكادر.',
          ),
          _InstructionLine(
            text: 'ثبت الهاتف على سطح ثابت وتجنب اهتزاز الكاميرا.',
          ),
          _InstructionLine(
            text: 'ابدأ التمرين بعد سماع التعليمات الصوتية.',
          ),
        ],
      ),
    );
  }
}

class _InstructionLine extends StatelessWidget {
  const _InstructionLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.grey,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const CircleAvatar(
            radius: 5,
            backgroundColor: AppColor.primaryColor,
          ),
        ],
      ),
    );
  }
}

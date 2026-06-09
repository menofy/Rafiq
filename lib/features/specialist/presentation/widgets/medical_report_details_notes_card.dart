import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class MedicalReportDetailsNotesCard extends StatelessWidget {
  const MedicalReportDetailsNotesCard({
    super.key,
    required this.notes,
  });

  final String notes;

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
                  color: const Color(0xFFFFF7E8),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.sticky_note_2_outlined,
                  color: Color(0xFFE8B547),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'ملاحظات التقرير',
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
            notes,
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

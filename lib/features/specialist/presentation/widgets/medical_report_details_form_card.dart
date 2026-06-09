import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/medical_report_form_fields.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class MedicalReportDetailsFormCard extends StatelessWidget {
  const MedicalReportDetailsFormCard({
    super.key,
    required this.children,
    required this.selectedChildId,
    required this.notesController,
    required this.onChildChanged,
  });

  final List<ChildOption> children;
  final String? selectedChildId;
  final TextEditingController notesController;
  final ValueChanged<String?> onChildChanged;

  @override
  Widget build(BuildContext context) {
    return SpecialistSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'بيانات التقرير',
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'اختر الطفل المستهدف وأضف أي ملاحظات تريد ظهورها مع التقرير.',
            textAlign: TextAlign.right,
            style: TextStyle(color: context.adaptiveTextSecondary),
          ),
          const SizedBox(height: 16),
          MedicalFieldShell(
            label: 'الحالة',
            icon: Icons.child_care_rounded,
            child: DropdownButtonFormField<String>(
              key: ValueKey(selectedChildId),
              initialValue: selectedChildId,
              isExpanded: true,
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              items: children
                  .map(
                    (child) => DropdownMenuItem(
                      value: child.id,
                      child: Text(child.name),
                    ),
                  )
                  .toList(growable: false),
              onChanged: onChildChanged,
            ),
          ),
          const SizedBox(height: 14),
          MedicalFieldShell(
            label: 'ملاحظات التقرير',
            icon: Icons.edit_note_rounded,
            child: TextFormField(
              controller: notesController,
              minLines: 4,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'ملاحظات اختيارية عن التقرير الطبي',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

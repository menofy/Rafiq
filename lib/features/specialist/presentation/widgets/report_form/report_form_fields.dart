import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_report_form_helpers.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/report_form/report_form_date_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistReportFormFieldsSection extends StatelessWidget {
  const SpecialistReportFormFieldsSection({
    super.key,
    required this.children,
    required this.connectionState,
    required this.selectedChildId,
    required this.fromDate,
    required this.toDate,
    required this.onChildChanged,
    required this.onPickFromDate,
    required this.onPickToDate,
  });

  final List<ChildOption> children;
  final ConnectionState connectionState;
  final String? selectedChildId;
  final DateTime? fromDate;
  final DateTime? toDate;
  final ValueChanged<String?> onChildChanged;
  final VoidCallback onPickFromDate;
  final VoidCallback onPickToDate;

  @override
  Widget build(BuildContext context) {
    if (connectionState == ConnectionState.waiting) {
      return const SpecialistSurfaceCard(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (children.isEmpty) {
      return const SpecialistSurfaceCard(
        child: Text(
          'لا توجد حالات مسندة لك حاليًا لإنشاء تقرير تقدم.',
          textAlign: TextAlign.right,
        ),
      );
    }

    return SpecialistSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'إعداد التقرير',
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'حدّد الطفل أولًا، ثم اختر النطاق الزمني الذي تريد قياس التقدم خلاله.',
            textAlign: TextAlign.right,
            style: TextStyle(color: context.adaptiveTextSecondary),
          ),
          const SizedBox(height: 16),
          SpecialistReportFieldShell(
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
          Row(
            children: [
              Expanded(
                child: SpecialistReportDateSelectionCard(
                  title: 'نهاية الفترة',
                  icon: Icons.event_available_rounded,
                  value: _dateLabel(toDate),
                  placeholder: 'اختر التاريخ',
                  onTap: onPickToDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SpecialistReportDateSelectionCard(
                  title: 'بداية الفترة',
                  icon: Icons.event_rounded,
                  value: _dateLabel(fromDate),
                  placeholder: 'اختر التاريخ',
                  onTap: onPickFromDate,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _dateLabel(DateTime? date) {
    return date == null ? '' : SpecialistReportFormHelpers.formatDate(date);
  }
}

class SpecialistReportFieldShell extends StatelessWidget {
  const SpecialistReportFieldShell({
    super.key,
    required this.label,
    required this.icon,
    required this.child,
  });

  final String label;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppFieldShell(label: label, icon: icon, child: child);
  }
}

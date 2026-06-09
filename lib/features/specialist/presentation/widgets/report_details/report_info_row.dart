import 'package:flutter/material.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistReportInfoRow extends StatelessWidget {
  const SpecialistReportInfoRow({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppInfoRow(label: label, value: value);
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class MedicalReportDetailsMetricCard extends StatelessWidget {
  const MedicalReportDetailsMetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppMetricCard(
      title: title,
      value: value,
      subtitle: subtitle,
      icon: icon,
      color: color,
      valueFontSize: 20,
      valueMaxLines: 1,
      valueOverflow: TextOverflow.ellipsis,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class DashboardMetricCard extends StatelessWidget {
  const DashboardMetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.color = AppColor.primaryColor,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppMetricCard(
      title: title,
      value: value,
      icon: icon,
      color: color,
      layout: AppMetricCardLayout.trailingIcon,
      useSurfaceCard: false,
      showCardShadow: true,
      showProgressIndicator: true,
      padding: const EdgeInsets.all(12),
      borderRadius: 20,
      iconBorderRadius: 12,
      iconSize: 18,
      titleFontSize: 12,
      valueFontSize: 26,
      valueHeight: 1.1,
    );
  }
}

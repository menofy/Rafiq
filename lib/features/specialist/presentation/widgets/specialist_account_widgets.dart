import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistAccountStat extends StatelessWidget {
  const SpecialistAccountStat({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppMetricCard(
      title: label,
      value: value,
      icon: icon,
      color: color,
      layout: AppMetricCardLayout.centeredIcon,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      iconContainerSize: 36,
      iconSize: 18,
      valueFontSize: 24,
      valueFontWeight: FontWeight.w700,
      titleFontSize: 12,
    );
  }
}

class SpecialistAccountMenuTile extends StatelessWidget {
  const SpecialistAccountMenuTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        Icons.chevron_left_rounded,
        color: context.adaptiveTextSecondary,
      ),
      trailing: CircleAvatar(
        radius: 20,
        backgroundColor: context.isDarkMode
            ? const Color(0xFF254041)
            : const Color(0xFFEAF4F3),
        child: Icon(icon, color: AppColor.primaryColor, size: 20),
      ),
      title: Text(title, textAlign: TextAlign.right),
      onTap: onTap,
    );
  }
}

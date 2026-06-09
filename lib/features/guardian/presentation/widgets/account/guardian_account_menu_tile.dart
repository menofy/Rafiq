import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class GuardianAccountMenuTile extends StatelessWidget {
  const GuardianAccountMenuTile({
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
      onTap: onTap,
      leading: Icon(Icons.chevron_left_rounded,
          color: context.adaptiveTextSecondary),
      trailing: CircleAvatar(
        radius: 20,
        backgroundColor: const Color(0xFFE9F4F3),
        child: Icon(icon, color: AppColor.primaryColor, size: 20),
      ),
      title: Text(
        title,
        textAlign: TextAlign.right,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
    );
  }
}

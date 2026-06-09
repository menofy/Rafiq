import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class SpecialistReportDateSelectionCard extends StatelessWidget {
  const SpecialistReportDateSelectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
    required this.placeholder,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final String value;
  final String placeholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasValue = value.trim().isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.adaptiveInputFill,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border:
              Border.all(color: context.adaptiveStroke.withValues(alpha: 0.65)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: AppColor.primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              hasValue ? value : placeholder,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: hasValue
                    ? context.adaptiveTextPrimary
                    : context.adaptiveTextSecondary,
                fontSize: 15,
                fontWeight: hasValue ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: context.adaptiveTextSecondary,
                ),
                const Spacer(),
                Text(
                  'اختر التاريخ',
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

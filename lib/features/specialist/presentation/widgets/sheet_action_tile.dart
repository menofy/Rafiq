import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class SheetActionTile extends StatelessWidget {
  const SheetActionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tintColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color tintColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.adaptiveInputFill,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: tintColor.withValues(alpha: 0.12)),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: tintColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: tintColor, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: context.adaptiveTextSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: context.adaptiveTextSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

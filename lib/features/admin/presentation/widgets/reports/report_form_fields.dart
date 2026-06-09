import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class InlineReportField extends StatelessWidget {
  const InlineReportField({
    super.key,
    required this.label,
    required this.child,
    this.helper,
    this.icon,
  });

  final String label;
  final Widget child;
  final String? helper;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              label,
              style: TextStyle(
                color: context.adaptiveTextPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Icon(
                icon,
                size: 18,
                color: AppColor.primaryColor,
              ),
            ],
          ],
        ),
        if (helper != null) ...[
          const SizedBox(height: 6),
          Text(
            helper!,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextSecondary.withValues(alpha: 0.72),
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: context.adaptiveInputFill.withValues(
              alpha: context.isDarkMode ? 1 : 0.84,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: context.adaptiveStroke.withValues(alpha: 0.42),
            ),
          ),
          child: child,
        ),
      ],
    );
  }
}

class InlineSectionHeading extends StatelessWidget {
  const InlineSectionHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: context.adaptiveTextPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: context.adaptiveTextSecondary.withValues(alpha: 0.74),
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

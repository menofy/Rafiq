import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class OverviewSectionHeading extends StatelessWidget {
  const OverviewSectionHeading({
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
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: context.adaptiveTextSecondary.withValues(alpha: 0.78),
            fontSize: 12,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

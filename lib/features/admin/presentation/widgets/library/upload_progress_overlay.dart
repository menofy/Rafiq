import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class UploadProgressOverlay extends StatelessWidget {
  const UploadProgressOverlay({
    super.key,
    required this.progress,
  });

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: AppSpacing.md,
      left: AppSpacing.md,
      bottom: AppSpacing.md,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: context.adaptiveSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppShadows.card(context.isDarkMode),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'جارٍ الرفع: ${(progress * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                color: context.adaptiveTextPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            LinearProgressIndicator(value: progress),
          ],
        ),
      ),
    );
  }
}

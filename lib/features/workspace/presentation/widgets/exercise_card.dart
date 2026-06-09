import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/exercises/exercise.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.typeLabel,
    required this.showAdminActions,
    required this.actionsEnabled,
    required this.onEdit,
    required this.onDeactivate,
    required this.onPlayDemo,
  });

  final Exercise exercise;
  final String typeLabel;
  final bool showAdminActions;
  final bool actionsEnabled;
  final VoidCallback onEdit;
  final VoidCallback onDeactivate;
  final VoidCallback onPlayDemo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColor.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.play_circle_outline_rounded,
                  color: AppColor.primaryColor,
                  size: 30,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      exercise.name,
                      style: TextStyle(
                        color: context.adaptiveTextPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      typeLabel,
                      style: TextStyle(
                        color: context.adaptiveTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: exercise.isActive
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(
                    AppRadius.pill,
                  ),
                ),
                child: Text(
                  exercise.isActive ? 'نشط' : 'غير نشط',
                  style: TextStyle(
                    color: exercise.isActive
                        ? const Color(0xFF166534)
                        : const Color(0xFFB91C1C),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            exercise.description?.trim().isNotEmpty == true
                ? exercise.description!
                : 'لا يوجد وصف.',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onPlayDemo,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('عرض الديمو'),
                ),
              ),
              if (showAdminActions) ...[
                const SizedBox(width: AppSpacing.xs),
                IconButton.outlined(
                  onPressed: actionsEnabled ? onEdit : null,
                  icon: const Icon(Icons.edit_outlined),
                  color: AppColor.primaryColor,
                ),
                const SizedBox(width: AppSpacing.xxs),
                IconButton.outlined(
                  onPressed: actionsEnabled ? onDeactivate : null,
                  icon: const Icon(Icons.block_rounded),
                  color: AppColor.error,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

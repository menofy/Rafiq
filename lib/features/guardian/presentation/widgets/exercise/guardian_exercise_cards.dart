import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_models_export.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_base_widgets.dart';

class GuardianHomeExerciseCard extends StatelessWidget {
  const GuardianHomeExerciseCard({
    super.key,
    required this.item,
  });

  final GuardianExerciseItem item;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFE9F4F3),
            child: Icon(item.icon, color: AppColor.primaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 18)),
                const SizedBox(height: 4),
                Text(item.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.adaptiveTextSecondary)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    GuardianStatusPill(
                        label: item.actionLabel,
                        color: item.actionColor,
                        textColor: AppColor.white),
                    const Spacer(),
                    GuardianInfoLine(
                        text: item.duration, icon: Icons.schedule_rounded),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GuardianExerciseLibraryCard extends StatelessWidget {
  const GuardianExerciseLibraryCard({
    super.key,
    required this.item,
    required this.onPressed,
  });

  final GuardianExerciseItem item;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4F3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(item.icon, color: AppColor.primaryColor, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 18)),
                    const SizedBox(height: 4),
                    Text(item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.adaptiveTextSecondary)),
                    const SizedBox(height: 8),
                    Text(
                      '${item.rating} / 5',
                      style: const TextStyle(
                          color: Color(0xFFF0A72E),
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: item.progress,
              minHeight: 7,
              backgroundColor: AppColor.stroke,
              valueColor: AlwaysStoppedAnimation<Color>(item.actionColor),
            ),
          ),
          const SizedBox(height: 12),
          GuardianPrimaryButton(
              label: '${item.actionLabel} التمرين', onPressed: onPressed),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_models_export.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_base_widgets.dart';

class GuardianProgressStatCard extends StatelessWidget {
  const GuardianProgressStatCard({
    super.key,
    required this.item,
  });

  final GuardianProgressStatItem item;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: item.color.withValues(alpha: 0.12),
                child: Icon(item.icon, color: item.color, size: 18),
              ),
              const Spacer(),
              Flexible(
                child: Text(item.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.adaptiveTextSecondary)),
        ],
      ),
    );
  }
}

class GuardianAchievementCard extends StatelessWidget {
  const GuardianAchievementCard({
    super.key,
    required this.item,
  });

  final GuardianAchievementItem item;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: item.color.withValues(alpha: 0.12),
            child: Icon(item.icon, color: item.color),
          ),
          const SizedBox(height: 14),
          Text(item.title,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          const SizedBox(height: 8),
          Text(item.subtitle,
              style: TextStyle(
                  color: context.adaptiveTextSecondary,
                  fontSize: 12,
                  height: 1.5)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_models_export.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_base_widgets.dart';

class GuardianNotificationCard extends StatelessWidget {
  const GuardianNotificationCard({
    super.key,
    required this.item,
  });

  final GuardianNotificationItem item;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      border: Border(right: BorderSide(color: item.accent, width: 3)),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: item.accent.withValues(alpha: 0.12),
            child: Icon(item.icon, color: item.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(item.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 17)),
                const SizedBox(height: 4),
                Text(item.subtitle,
                    style: TextStyle(
                        color: context.adaptiveTextSecondary, height: 1.6)),
                const SizedBox(height: 8),
                Text(item.time,
                    style: TextStyle(
                        color: context.adaptiveTextSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

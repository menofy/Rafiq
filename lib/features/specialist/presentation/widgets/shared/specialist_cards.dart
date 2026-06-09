import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';

typedef SpecialistPageFrame = AppPageFrame;

typedef SpecialistGradientCard = AppGradientCard;

typedef SpecialistSurfaceCard = AppSurfaceCard;

class SpecialistStatCard extends StatelessWidget {
  const SpecialistStatCard({
    super.key,
    required this.item,
  });

  final SpecialistStatItem item;

  @override
  Widget build(BuildContext context) {
    return SpecialistSurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      child: Column(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: item.color.withValues(alpha: 0.12),
            child: Icon(item.icon, color: item.color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            item.value,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            style:
                TextStyle(color: context.adaptiveTextSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

typedef SpecialistSectionHeader = AppSectionHeader;

class SpecialistInfoLine extends StatelessWidget {
  const SpecialistInfoLine({
    super.key,
    required this.text,
    required this.icon,
    this.color,
  });

  final String text;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? context.adaptiveTextSecondary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: resolvedColor),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: resolvedColor, fontSize: 12)),
      ],
    );
  }
}

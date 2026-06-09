import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_models_export.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_base_widgets.dart';

class GuardianReportCard extends StatelessWidget {
  const GuardianReportCard({
    super.key,
    required this.item,
    required this.onOpen,
    required this.onShare,
    required this.onDownload,
  });

  final GuardianReportItem item;
  final VoidCallback onOpen;
  final VoidCallback onShare;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFE9F4F3),
                child: const Icon(Icons.description_outlined,
                    color: AppColor.primaryColor),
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
                    Text(item.type,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.adaptiveTextSecondary)),
                    const SizedBox(height: 4),
                    Text(item.date,
                        style: TextStyle(
                            color: context.adaptiveTextSecondary,
                            fontSize: 12)),
                  ],
                ),
              ),
              GuardianStatusPill(
                label: item.status,
                color: item.statusColor.withValues(alpha: 0.12),
                textColor: item.statusColor,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              GuardianIconActionButton(
                icon: Icons.share_outlined,
                onPressed: onShare,
              ),
              const SizedBox(width: 8),
              GuardianIconActionButton(
                icon: Icons.download_rounded,
                onPressed: onDownload,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GuardianPrimaryButton(
                  label: 'عرض التقرير',
                  onPressed: onOpen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

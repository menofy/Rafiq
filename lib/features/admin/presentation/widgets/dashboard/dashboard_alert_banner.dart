import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/data/models/dashboard/dashboard_models.dart';

class DashboardAlertBanner extends StatelessWidget {
  const DashboardAlertBanner({
    super.key,
    required this.data,
    required this.tone,
  });

  final DashboardViewModel data;
  final DashboardTone tone;

  @override
  Widget build(BuildContext context) {
    final toneColor = _toneColor(tone);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: toneColor.withValues(alpha: 0.08),
        border: Border.all(color: toneColor.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_rounded, color: toneColor, size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'تنبيه تشغيلي',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: toneColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'هناك تنبيهات تتطلب انتباهك الفوري',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.adaptiveTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _toneColor(DashboardTone tone) {
    switch (tone) {
      case DashboardTone.healthy:
        return const Color(0xFF12B76A);
      case DashboardTone.warning:
        return const Color(0xFFF59E0B);
      case DashboardTone.critical:
        return AppColor.error;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/data/models/dashboard/dashboard_models.dart';
import 'package:rafiq_app/features/admin/presentation/utils/dashboard_status_helper.dart';

class DashboardStatusBlock extends StatelessWidget {
  const DashboardStatusBlock({super.key, required this.data});

  final DashboardViewModel data;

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
        children: [
          DashboardStatusTile(
            title: 'API Health',
            value: data.apiHealth,
            icon: Icons.cloud_done_outlined,
          ),
          const SizedBox(height: AppSpacing.sm),
          DashboardStatusTile(
            title: 'SignalR Hub',
            value: data.signalRState,
            icon: Icons.hub_outlined,
          ),
          const SizedBox(height: AppSpacing.sm),
          DashboardStatusTile(
            title: 'Queue Jobs',
            value: data.queueJobs,
            icon: Icons.inventory_2_outlined,
          ),
        ],
      ),
    );
  }
}

class DashboardStatusTile extends StatelessWidget {
  const DashboardStatusTile({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = dashboardStatusColor(value);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: color.withValues(alpha: 0.25)),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'حالة مباشرة',
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

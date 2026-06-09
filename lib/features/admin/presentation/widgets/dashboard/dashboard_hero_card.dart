import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/features/admin/data/models/dashboard/dashboard_models.dart';
import 'package:rafiq_app/features/admin/presentation/utils/dashboard_date_helper.dart';
import 'package:rafiq_app/features/admin/presentation/pages/admin_account_settings_page.dart';

class DashboardHeroCard extends StatelessWidget {
  const DashboardHeroCard({
    super.key,
    required this.data,
    required this.tone,
    required this.onRefresh,
  });

  final DashboardViewModel data;
  final DashboardTone tone;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final toneColor = _toneColor(tone);
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColor.primaryDark,
            AppColor.primaryColor,
            const Color(0xFFEE6B6B),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryColor.withValues(alpha: 0.22),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                InkWell(
                  onTap: onRefresh,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.refresh_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AdminAccountSettingsPage(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: const Icon(Icons.settings,
                        color: Colors.white, size: 18),
                  ),
                ),
                const Spacer(),
                DashboardPill(
                  text: toneLabel(tone),
                  icon: Icons.bolt_rounded,
                  color: toneColor,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Admin Ops Dashboard',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'لوحة الإدارة',
              style: TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w900,
                shadows: [
                  Shadow(
                      blurRadius: 6,
                      color: Colors.black26,
                      offset: Offset(0, 2)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'مركز متابعة بصري سريع لصحة النظام والعمليات الحيوية.',
              textAlign: TextAlign.right,
              style:
                  TextStyle(color: Colors.white70, height: 1.55, fontSize: 13),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.end,
              children: [
                DashboardHeroBadge(
                    label: 'API',
                    value: data.apiHealth,
                    icon: Icons.cloud_done_outlined),
                DashboardHeroBadge(
                    label: 'SignalR',
                    value: data.signalRState,
                    icon: Icons.hub_outlined),
                DashboardHeroBadge(
                    label: 'آخر تحديث',
                    value: dashboardClock(data.loadedAt),
                    icon: Icons.access_time_rounded),
              ],
            ),
          ],
        ),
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

class DashboardHeroBadge extends StatelessWidget {
  const DashboardHeroBadge({
    super.key,
    required this.label,
    required this.value,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white70, size: 14),
            const SizedBox(width: AppSpacing.xs),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                label,
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w700),
              ),
              Text(
                value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DashboardPill extends StatelessWidget {
  const DashboardPill({
    super.key,
    required this.text,
    required this.color,
    this.icon,
  });

  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 13),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

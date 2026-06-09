import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_helpers.dart';
// DashboardHeroMetaPill moved into this file to keep session card content together.

class DashboardHeroSessionCard extends StatelessWidget {
  const DashboardHeroSessionCard({
    super.key,
    required this.item,
  });

  final MiniAppointment item;

  @override
  Widget build(BuildContext context) {
    final status = item.status?.displayName ?? 'مجدولة';
    final accent = _statusColor(item.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              const Text(
                'أقرب جلسة اليوم',
                style: TextStyle(
                  color: AppColor.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.childName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          if ((item.diagnosis ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              item.diagnosis!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColor.textSecondary,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              DashboardHeroMetaPill(
                icon: Icons.calendar_today_rounded,
                label: SpecialistHelpers.weekdayLabel(item.date),
              ),
              DashboardHeroMetaPill(
                icon: Icons.access_time_rounded,
                label: _formatTime12Hour(item.date),
              ),
              if (item.durationMinutes != null && item.durationMinutes! > 0)
                DashboardHeroMetaPill(
                  icon: Icons.timelapse_rounded,
                  label: '${item.durationMinutes} دقيقة',
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _statusColor(AppointmentStatus? status) {
    return switch (status) {
      AppointmentStatus.completed => const Color(0xFF12B76A),
      AppointmentStatus.cancelled || AppointmentStatus.missed => AppColor.error,
      AppointmentStatus.rescheduled => const Color(0xFFF59E0B),
      _ => AppColor.primaryColor,
    };
  }

  String _formatTime12Hour(DateTime value) {
    final local = value.toLocal();
    final period = local.hour >= 12 ? 'م' : 'ص';
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }
}

class DashboardHeroMetaPill extends StatelessWidget {
  const DashboardHeroMetaPill({
    super.key,
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7F8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColor.textSecondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColor.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

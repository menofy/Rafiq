import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_helpers.dart';

class DashboardRealSessionCard extends StatelessWidget {
  const DashboardRealSessionCard({super.key, required this.item});

  final MiniAppointment item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border(
          right: BorderSide(
            color: _statusColor(item.status),
            width: 3,
          ),
        ),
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
                  color: _statusColor(item.status).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  _statusIcon(item.status),
                  color: _statusColor(item.status),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        _QuickInfoPill(
                          icon: Icons.schedule_rounded,
                          label: _formatTime12Hour(item.date),
                          backgroundColor:
                              AppColor.primaryColor.withValues(alpha: 0.08),
                          foregroundColor: AppColor.primaryColor,
                        ),
                        const Spacer(),
                        Flexible(
                          child: Text(
                            item.childName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: context.adaptiveTextPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if ((item.diagnosis ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Text(
                        item.diagnosis!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.adaptiveTextSecondary,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuickInfoPill(
                icon: Icons.calendar_today_outlined,
                label: SpecialistHelpers.weekdayLabel(item.date),
              ),
              if (item.durationMinutes != null && item.durationMinutes! > 0)
                _QuickInfoPill(
                  icon: Icons.timelapse_rounded,
                  label: '${item.durationMinutes} دقيقة',
                ),
              if (item.status != null)
                _QuickInfoPill(
                  icon: _statusIcon(item.status),
                  label: item.status!.displayName,
                  backgroundColor: _statusColor(item.status)
                      .withValues(alpha: context.isDarkMode ? 0.20 : 0.12),
                  foregroundColor: _statusColor(item.status),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime12Hour(DateTime value) {
    final local = value.toLocal();
    final period = local.hour >= 12 ? 'م' : 'ص';
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  Color _statusColor(AppointmentStatus? status) {
    return switch (status) {
      AppointmentStatus.completed => const Color(0xFF12B76A),
      AppointmentStatus.cancelled ||
      AppointmentStatus.missed =>
        const Color(0xFFD65A5A),
      AppointmentStatus.rescheduled => const Color(0xFFF59E0B),
      _ => AppColor.primaryColor,
    };
  }

  IconData _statusIcon(AppointmentStatus? status) {
    return switch (status) {
      AppointmentStatus.completed => Icons.check_circle_rounded,
      AppointmentStatus.cancelled => Icons.cancel_rounded,
      AppointmentStatus.missed => Icons.event_busy_rounded,
      AppointmentStatus.rescheduled => Icons.update_rounded,
      _ => Icons.videocam_rounded,
    };
  }
}

class DashboardSessionPlaceholderCard extends StatelessWidget {
  const DashboardSessionPlaceholderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColor.primaryColor.withValues(alpha: 0.10),
            child: const Icon(
              Icons.event_available_rounded,
              color: AppColor.primaryColor,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'لا توجد جلسات مجدولة اليوم',
              textAlign: TextAlign.right,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickInfoPill extends StatelessWidget {
  const _QuickInfoPill({
    required this.icon,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final resolvedForeground = foregroundColor ?? context.adaptiveTextSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor ?? context.adaptiveInputFill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: resolvedForeground),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: resolvedForeground,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

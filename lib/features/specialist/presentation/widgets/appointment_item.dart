import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_helpers.dart';
import 'shared/shared.dart';

class AppointmentItem extends StatelessWidget {
  const AppointmentItem({
    super.key,
    required this.session,
    required this.onJoin,
  });

  final ScheduleViewData session;
  final VoidCallback onJoin;

  String _formatTime24Hour(DateTime value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final time = _formatTime24Hour(session.scheduledAt);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4F3),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Center(
                  child: Text('🧒', style: TextStyle(fontSize: 22)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F3F6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            session.status == AppointmentStatus.completed
                                ? 'مكتمل'
                                : 'قادم',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          session.childName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      session.diagnosis,
                      style: TextStyle(
                        color: context.adaptiveTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              const _SessionMetaPill(
                icon: Icons.videocam_outlined,
                label: 'أونلاين',
                backgroundColor: Color(0xFFE8F8EE),
                foregroundColor: Color(0xFF12B76A),
              ),
              _SessionMetaPill(
                icon: Icons.access_time,
                label: '$time - ${session.durationMinutes} د',
                backgroundColor: AppColor.primarySoft,
                foregroundColor: AppColor.primaryColor,
              ),
              _SessionMetaPill(
                icon: Icons.calendar_today_outlined,
                label: SpecialistHelpers.weekdayLabel(session.scheduledAt),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: Colors.grey.withValues(alpha: 0.15)),
          const SizedBox(height: 12),
          SpecialistPrimaryButton(
            label: 'عرض ملف الطفل',
            onPressed: onJoin,
            icon: Icons.folder_open_rounded,
          ),
        ],
      ),
    );
  }
}

class _SessionMetaPill extends StatelessWidget {
  const _SessionMetaPill({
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

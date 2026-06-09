import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_models_export.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_base_widgets.dart';

class GuardianCompactAppointmentCard extends StatelessWidget {
  const GuardianCompactAppointmentCard({
    super.key,
    required this.item,
  });

  final GuardianAppointmentItem item;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: item.accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(item.icon, color: item.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        if ((item.timelineLabel ?? '').trim().isNotEmpty)
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: item.accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                item.timelineLabel!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: item.accent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        const Spacer(),
                        Flexible(
                          child: Text(
                            item.name,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 19,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.medical_services_outlined,
                          size: 16,
                          color: item.accent,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.specialistName ?? 'الأخصائي المتابع',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: context.adaptiveTextPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if ((item.subtitle).trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        item.subtitle,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.adaptiveTextSecondary,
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
              _GuardianAppointmentMetaChip(
                icon: Icons.calendar_today_rounded,
                label: item.date,
              ),
              _GuardianAppointmentMetaChip(
                icon: Icons.access_time_rounded,
                label: item.time,
              ),
              _GuardianAppointmentMetaChip(
                icon: Icons.workspace_premium_outlined,
                label: item.mode,
                foreground: item.accent,
                background: item.accent.withValues(alpha: 0.10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GuardianAppointmentActionCard extends StatelessWidget {
  const GuardianAppointmentActionCard({
    super.key,
    required this.item,
    required this.onDetails,
    required this.onJoin,
  });

  final GuardianAppointmentItem item;
  final VoidCallback onDetails;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      padding: const EdgeInsets.all(16),
      border: Border(right: BorderSide(color: item.accent, width: 3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: item.accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(item.icon, color: item.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 19,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.person_rounded,
                          size: 16,
                          color: item.accent,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.specialistName ?? 'الأخصائي المتابع',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: context.adaptiveTextPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (item.subtitle.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        item.subtitle,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.adaptiveTextSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: item.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  (item.timelineLabel ?? item.status).trim().isEmpty
                      ? item.status
                      : item.timelineLabel ?? item.status,
                  style: TextStyle(
                    color: item.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if ((item.note ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.adaptiveInputFill,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                item.note!,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: context.adaptiveTextSecondary,
                  height: 1.55,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              _GuardianAppointmentMetaChip(
                icon: Icons.calendar_today_rounded,
                label: item.date,
              ),
              _GuardianAppointmentMetaChip(
                icon: Icons.access_time_rounded,
                label: item.time,
              ),
              _GuardianAppointmentMetaChip(
                icon: Icons.workspace_premium_outlined,
                label: item.mode,
                foreground: item.accent,
                background: item.accent.withValues(alpha: 0.10),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GuardianOutlineButton(
                  label: 'تفاصيل',
                  icon: Icons.visibility_outlined,
                  onPressed: onDetails,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GuardianPrimaryButton(
                  label: 'فتح الملف',
                  icon: Icons.arrow_outward_rounded,
                  onPressed: onJoin,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GuardianAppointmentMetaChip extends StatelessWidget {
  const _GuardianAppointmentMetaChip({
    required this.icon,
    required this.label,
    this.foreground,
    this.background,
  });

  final IconData icon;
  final String label;
  final Color? foreground;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final resolvedForeground = foreground ?? context.adaptiveTextSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: background ?? context.adaptiveInputFill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: resolvedForeground),
          const SizedBox(width: 6),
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

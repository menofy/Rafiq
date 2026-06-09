import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/data/models/reports/report_models.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_date_helper.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_report_status_helper.dart';

class AdminReportCard extends StatelessWidget {
  const AdminReportCard({
    super.key,
    required this.item,
    required this.onOpen,
  });

  final AdminReportViewModel item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          /// header row
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF7F6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColor.primaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item.type,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _ReportBadge(
                          label: AdminReportStatusHelper.reportTypeShortLabel(
                              item.type),
                          background: AdminReportStatusHelper.reportTypeColor(
                              item.type),
                          foreground:
                              AdminReportStatusHelper.reportTypeTextColor(
                                  item.type),
                        ),
                        const SizedBox(width: 6),
                        _ReportBadge(
                          label: item.status,
                          background: AdminReportStatusHelper.reportStatusColor(
                                  item.status)
                              .withValues(alpha: .12),
                          foreground: AdminReportStatusHelper.reportStatusColor(
                              item.status),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          /// child + specialist row
          Row(
            children: [
              Expanded(
                child: Text(
                  item.specialistName,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ),
              Icon(Icons.person_outline,
                  size: 14, color: context.adaptiveTextSecondary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  item.childName,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              const Text("👶", style: TextStyle(fontSize: 15)),
            ],
          ),

          const SizedBox(height: 10),

          /// date row
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                AdminDateHelper.formatDate(item.report.createdAtUtc),
                style: TextStyle(
                  color: context.adaptiveTextSecondary,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.calendar_month_outlined,
                  size: 13, color: context.adaptiveTextSecondary),
            ],
          ),

          const SizedBox(height: 14),
          Divider(color: context.adaptiveStroke, height: 1),
          const SizedBox(height: 14),

          /// notes preview
          Text(
            item.report.notes ?? 'لا يوجد وصف',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextSecondary,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 14),

          /// actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.remove_red_eye_outlined, size: 17),
                  label: const Text(
                    'عرض',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
              if (item.showQuickActions) ...[
                const SizedBox(width: 8),
                _ReportQuickIconButton(
                  icon: Icons.edit_outlined,
                  color: AppColor.primaryColor,
                  onTap: onOpen,
                ),
                const SizedBox(width: 8),
                _ReportQuickIconButton(
                  icon: Icons.delete_outline,
                  color: Colors.redAccent,
                  onTap: () {},
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ReportBadge extends StatelessWidget {
  const _ReportBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ReportQuickIconButton extends StatelessWidget {
  const _ReportQuickIconButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: context.adaptiveSurface,
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

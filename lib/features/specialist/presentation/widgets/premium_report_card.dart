import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'shared/shared.dart';

class PremiumReportCard extends StatelessWidget {
  const PremiumReportCard({
    super.key,
    required this.report,
  });

  final UnifiedReport report;

  @override
  Widget build(BuildContext context) {
    final toneColor =
        report.isProgress ? AppColor.primaryColor : const Color(0xFFE8B547);
    final toneBackground =
        report.isProgress ? const Color(0xFFEAF7F6) : const Color(0xFFFFF7E8);

    return SpecialistSurfaceCard(
      border: Border.all(color: toneColor.withValues(alpha: 0.12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: toneBackground,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  report.isProgress
                      ? Icons.trending_up_rounded
                      : Icons.description_outlined,
                  color: toneColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: toneBackground,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            report.typeLabel,
                            style: TextStyle(
                              color: toneColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: context.adaptiveInputFill,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: context.adaptiveTextSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      report.childName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.adaptiveTextPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      report.dateLabel,
                      style: TextStyle(
                        color: context.adaptiveTextSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            report.summary,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextSecondary,
              fontSize: 13,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (report.isProgress && report.periodLabel.isNotEmpty)
                _ReportMetaPill(
                  icon: Icons.date_range_rounded,
                  label: report.periodLabel,
                  color: AppColor.primaryColor,
                ),
              if (report.isProgress)
                _ReportMetaPill(
                  icon: Icons.calendar_month_rounded,
                  label: '${report.sessionFrequency} جلسات',
                  color: const Color(0xFF1177CC),
                ),
              if (report.isMedical)
                _ReportMetaPill(
                  icon: Icons.file_present_rounded,
                  label: 'ملف جاهز للعرض',
                  color: const Color(0xFFE8B547),
                ),
              _ReportMetaPill(
                icon: report.isProgress
                    ? Icons.insights_rounded
                    : Icons.verified_rounded,
                label: report.score == null ? 'مرفق' : '${report.score}%',
                color: toneColor,
              ),
            ],
          ),
          if (report.score != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'مؤشر التحسن',
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '${report.score}%',
                  style: TextStyle(
                    color: toneColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                minHeight: 9,
                value: report.score! / 100,
                backgroundColor: toneBackground,
                color: toneColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReportMetaPill extends StatelessWidget {
  const _ReportMetaPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/data/models/dashboard/dashboard_models.dart';

class DashboardMetricsGrid extends StatelessWidget {
  const DashboardMetricsGrid({super.key, required this.data});

  final DashboardViewModel data;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.08,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        DashboardMetricCard(
          title: 'إجمالي المستخدمين',
          value: '${data.totalUsers}',
          note: 'المستخدمون النشطون',
          status: data.totalUsers >= 1000 ? 'نمو ثابت' : 'قيد التوسع',
          icon: Icons.people_alt_outlined,
          color: AppColor.primaryColor,
        ),
        DashboardMetricCard(
          title: 'جلسات اليوم',
          value: '${data.todaySessions}',
          note: 'الحركة اليومية',
          status: data.todaySessions > 50 ? 'نشاط مرتفع' : 'نشاط طبيعي',
          icon: Icons.calendar_month_outlined,
          color: const Color(0xFF2E90FA),
        ),
        DashboardMetricCard(
          title: 'تقارير معلقة',
          value: '${data.pendingReports}',
          note: 'تنتظر المراجعة',
          status: data.pendingReports > 10 ? 'تحتاج إجراء' : 'آمنة',
          icon: Icons.description_outlined,
          color: const Color(0xFFF59E0B),
        ),
        DashboardMetricCard(
          title: 'مشاكل نشطة',
          value: '${data.activeIssues}',
          note: 'تنبيهات حالية',
          status: data.activeIssues > 0 ? 'حساسة' : 'آمنة',
          icon: Icons.warning_amber_rounded,
          color: AppColor.error,
        ),
      ],
    );
  }
}

class DashboardMetricCard extends StatelessWidget {
  const DashboardMetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.note,
    required this.status,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String note;
  final String status;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.adaptiveSurface,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border:
                            Border.all(color: color.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, color: color, size: 13),
                          const SizedBox(width: 4),
                          Text(
                            status,
                            style: TextStyle(
                              color: color,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: color.withValues(alpha: 0.2)),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  value,
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(AppRadius.lg),
                  bottomRight: Radius.circular(AppRadius.lg),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class SpecialistDashboardWeekPerformanceCard extends StatelessWidget {
  const SpecialistDashboardWeekPerformanceCard({
    super.key,
    required this.rate,
  });

  final String rate;

  @override
  Widget build(BuildContext context) {
    final numericRate = int.tryParse(rate.replaceAll('%', '').trim());
    final progress =
        numericRate == null ? 0.0 : numericRate.clamp(0, 100) / 100;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor:
                    const Color(0xFF22C55E).withValues(alpha: 0.12),
                child: const Icon(
                  Icons.show_chart_rounded,
                  color: Color(0xFF22C55E),
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    rate,
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'أداء الأسبوع',
                    style: TextStyle(
                      color: context.adaptiveTextSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFF22C55E).withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF22C55E),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            numericRate == null
                ? 'سيظهر معدل الإكمال بعد مزامنة بيانات الجلسات.'
                : 'معدل الإكمال الحالي $rate بناءً على آخر نشاط مسجل.',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

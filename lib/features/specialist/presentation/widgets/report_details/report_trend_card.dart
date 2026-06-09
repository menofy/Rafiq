import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistReportTrendCard extends StatelessWidget {
  const SpecialistReportTrendCard({
    super.key,
    required this.trend,
  });

  final List<double> trend;

  @override
  Widget build(BuildContext context) {
    return SpecialistSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'تدرج الدقة عبر الجلسات',
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            trend.isEmpty
                ? 'لا توجد جلسات محللة داخل هذه الفترة.'
                : 'عرض تفصيلي لأداء كل جلسة داخل التقرير.',
            textAlign: TextAlign.right,
            style: TextStyle(color: context.adaptiveTextSecondary),
          ),
          const SizedBox(height: 16),
          if (trend.isEmpty)
            const SpecialistReportTrendEmptyState()
          else
            ...trend.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SpecialistTrendSessionCard(
                      index: entry.key + 1,
                      value: entry.value,
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class SpecialistReportTrendEmptyState extends StatelessWidget {
  const SpecialistReportTrendEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.adaptiveInputFill,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        'لا توجد بيانات تحليلية متاحة لهذا التقرير حتى الآن.',
        textAlign: TextAlign.right,
        style: TextStyle(color: context.adaptiveTextSecondary),
      ),
    );
  }
}

class SpecialistTrendSessionCard extends StatelessWidget {
  const SpecialistTrendSessionCard({
    super.key,
    required this.index,
    required this.value,
  });

  final int index;
  final double value;

  @override
  Widget build(BuildContext context) {
    final normalized = value.clamp(0, 100).toDouble();
    final highlight = normalized >= 70
        ? const Color(0xFF12B76A)
        : normalized >= 40
            ? AppColor.primaryColor
            : const Color(0xFFF79009);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.adaptiveInputFill,
        borderRadius: BorderRadius.circular(AppRadius.md),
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
                  color: highlight.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '${normalized.toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: highlight,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'جلسة $index',
                style: TextStyle(
                  color: context.adaptiveTextPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: SizedBox(
              height: 10,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(
                      color: context.adaptiveBackground.withValues(
                        alpha: context.isDarkMode ? 0.65 : 0.9,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: normalized),
                      duration: context.accessibleDuration(
                        AppMotionDurations.emphasized,
                      ),
                      curve: AppMotionCurves.emphasized,
                      builder: (context, value, _) {
                        return Align(
                          alignment: Alignment.centerRight,
                          child: FractionallySizedBox(
                            alignment: Alignment.centerRight,
                            widthFactor: value,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerRight,
                                  end: Alignment.centerLeft,
                                  colors: [
                                    highlight,
                                    highlight.withValues(alpha: 0.74),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_helpers.dart';

class PatientProgressPanel extends StatelessWidget {
  const PatientProgressPanel({
    super.key,
    required this.progress,
  });

  final double progress;

  @override
  Widget build(BuildContext context) {
    final progressColor = SpecialistHelpers.getProgressColor(context, progress);
    final progressIcon = SpecialistHelpers.getProgressIcon(progress);
    final progressLabel = SpecialistHelpers.getProgressLabel(progress);

    return AnimatedContainer(
      duration: context.accessibleDuration(AppMotionDurations.normal),
      curve: AppMotionCurves.standard,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: progressColor.withValues(
          alpha: context.isDarkMode ? 0.14 : 0.07,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: progressColor.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: progressColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  progressIcon,
                  color: progressColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'التقدم العلاجي',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: context.adaptiveTextPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      progressLabel,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: progressColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration:
                    context.accessibleDuration(AppMotionDurations.emphasized),
                curve: AppMotionCurves.emphasized,
                builder: (context, value, _) {
                  return Text(
                    '${value.round()}%',
                    style: TextStyle(
                      color: progressColor,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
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
                      tween: Tween<double>(
                        begin: 0,
                        end: (progress / 100).clamp(0.0, 1.0),
                      ),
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
                                    progressColor,
                                    progressColor.withValues(alpha: 0.74),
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

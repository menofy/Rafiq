import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/treatment/treatment_plan.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/workspace/presentation/utils/workspace_helpers.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/plan_detail_metric_tile.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/plan_detail_info_pill.dart';

Future<void> showTreatmentPlanDetailsSheet(
  BuildContext context,
  TreatmentPlan plan,
) async {
  final durationLabel = resolvePlanDurationLabel(
    plan.startDate,
    plan.endDate,
  );
  final totalDailyLoad = plan.exercises.fold<int>(
    0,
    (sum, exercise) => sum + exercise.dailyFrequency,
  );
  final statusColor =
      plan.isActive ? const Color(0xFF0E9F6E) : const Color(0xFFF59E0B);

  await showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: FractionallySizedBox(
          heightFactor: 0.92,
          child: Container(
            decoration: BoxDecoration(
              color: context.adaptiveSurface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Center(
                    child: Container(
                      width: 52,
                      height: 5,
                      decoration: BoxDecoration(
                        color: context.adaptiveStroke.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          AppColor.primaryColor,
                          AppColor.primaryDark,
                          statusColor,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.primaryDark.withValues(alpha: 0.22),
                          blurRadius: 24,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: -30,
                          left: -8,
                          child: Container(
                            width: 104,
                            height: 104,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -38,
                          right: -22,
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.12),
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        plan.isActive
                                            ? Icons.check_circle_rounded
                                            : Icons.pause_circle_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        plan.isActive
                                            ? 'خطة نشطة'
                                            : 'خطة غير نشطة',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              plan.title,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                height: 1.05,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${plan.startDate} ← ${plan.endDate}',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.86),
                                fontSize: 13,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: PlanDetailMetricTile(
                                    label: 'تمارين',
                                    value: plan.exercises.length.toString(),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: PlanDetailMetricTile(
                                    label: 'مدة الخطة',
                                    value: durationLabel,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: PlanDetailMetricTile(
                                    label: 'جرعة يومية',
                                    value: totalDailyLoad.toString(),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (plan.notes != null && plan.notes!.trim().isNotEmpty) ...[
                    Text(
                      'ملاحظات الخطة',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: context.adaptiveTextPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Text(
                        plan.notes!.trim(),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.adaptiveTextSecondary,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  Text(
                    'التمارين داخل الخطة',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...plan.exercises.asMap().entries.map((entry) {
                    final index = entry.key;
                    final exercise = entry.value;
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.adaptiveSurface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: context.adaptiveStroke.withValues(alpha: 0.5),
                        ),
                        boxShadow: AppShadows.card(context.isDarkMode),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Expanded(
                                flex: 4,
                                child: Text(
                                  exercise.exerciseName.trim().isEmpty
                                      ? exercise.exerciseId
                                      : exercise.exerciseName,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: context.adaptiveTextPrimary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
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
                              PlanDetailInfoPill(
                                icon: Icons.repeat_rounded,
                                label: '${exercise.expectedReps} عدة',
                                accent: statusColor,
                              ),
                              PlanDetailInfoPill(
                                icon: Icons.layers_rounded,
                                label: '${exercise.sets} مجموعات',
                                accent: statusColor,
                              ),
                              PlanDetailInfoPill(
                                icon: Icons.calendar_month_rounded,
                                label: '${exercise.dailyFrequency} يوميًا',
                                accent: statusColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

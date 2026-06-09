import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/models/treatment/treatment_plan.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';

import 'package:rafiq_app/features/workspace/presentation/widgets/overview_section_heading.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/plans_hero_metric.dart';

class WorkspacePlansTab extends StatelessWidget {
  const WorkspacePlansTab({
    super.key,
    required this.items,
    this.onCreate,
    this.onToggle,
    this.onDelete,
    this.onView,
  });

  final List<TreatmentPlan> items;
  final Future<void> Function()? onCreate;
  final Future<void> Function(TreatmentPlan plan)? onToggle;
  final Future<void> Function(String id)? onDelete;
  final Future<void> Function(TreatmentPlan plan)? onView;
  @override
  Widget build(BuildContext context) {
    final activePlans = items.where((item) => item.isActive).length;
    final totalExercises = items.fold<int>(
      0,
      (sum, item) => sum + item.exercises.length,
    );
    final highlightedPlan = _resolveNearestPlan(items);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          WorkspacePlansHero(
            totalPlans: items.length,
            activePlans: activePlans,
            totalExercises: totalExercises,
            highlightedPlan: highlightedPlan,
            onCreate: onCreate,
          ),
          const SizedBox(height: AppSpacing.lg),
          OverviewSectionHeading(
            title: items.isEmpty ? 'ابدأ المسار العلاجي' : 'الخطط الحالية',
            subtitle: items.isEmpty
                ? 'صمّم أول خطة منظمة للطفل من هنا.'
                : 'كل خطة تعرض حالتها وفترتها وتمارينها الأساسية في لقطة واحدة.',
          ),
          const SizedBox(height: AppSpacing.sm),
          if (items.isEmpty)
            WorkspacePlansEmptyState(onCreate: onCreate)
          else
            ...items.map(
              (item) => WorkspaceTreatmentPlanCard(
                plan: item,
                onView: onView,
                onDelete: onDelete,
                onToggle: onToggle,
              ),
            ),
        ],
      ),
    );
  }
}

class WorkspacePlansHero extends StatelessWidget {
  const WorkspacePlansHero({
    required this.totalPlans,
    required this.activePlans,
    required this.totalExercises,
    required this.highlightedPlan,
    required this.onCreate,
  });

  final int totalPlans;
  final int activePlans;
  final int totalExercises;
  final TreatmentPlan? highlightedPlan;
  final Future<void> Function()? onCreate;

  @override
  Widget build(BuildContext context) {
    final surfaceTint = Colors.white.withValues(
      alpha: context.isDarkMode ? 0.10 : 0.16,
    );
    final highlightLabel = highlightedPlan == null
        ? 'أضف خطة أولى حتى يبدأ المسار العلاجي بشكل واضح ومنظم.'
        : '${highlightedPlan!.title} • ${_formatPlanDateRange(highlightedPlan!)}';

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF0F7F81),
            Color(0xFF169B9D),
            Color(0xFF215A7A),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryDark.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -34,
            left: -18,
            child: Container(
              width: 116,
              height: 116,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -48,
            right: -16,
            child: Container(
              width: 150,
              height: 150,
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
                  if (onCreate != null)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: surfaceTint,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => onCreate!(),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'خطة جديدة',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const Spacer(),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: surfaceTint,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: const Icon(
                      Icons.route_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'خطط العلاج',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _resolvePlansHeroBody(
                  totalPlans: totalPlans,
                  activePlans: activePlans,
                ),
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontSize: 13,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: surfaceTint,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'الخطة الأبرز الآن',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.90),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      highlightLabel,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: PlansHeroMetric(
                      label: 'إجمالي الخطط',
                      value: totalPlans.toString(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PlansHeroMetric(
                      label: 'الخطط النشطة',
                      value: activePlans.toString(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PlansHeroMetric(
                      label: 'التمارين',
                      value: totalExercises.toString(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WorkspacePlansEmptyState extends StatelessWidget {
  const WorkspacePlansEmptyState({
    required this.onCreate,
  });

  final Future<void> Function()? onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: context.adaptiveStroke.withValues(alpha: 0.55),
        ),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColor.primaryColor.withValues(alpha: 0.18),
                  AppColor.primaryColor.withValues(alpha: 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.timeline_rounded,
              color: AppColor.primaryColor,
              size: 30,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'لا توجد خطط علاجية بعد',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ابنِ خطة واضحة فيها أهداف وفترة وتمارين محسوبة حتى تتحول مساحة الطفل لمسار علاجي متكامل.',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextSecondary.withValues(alpha: 0.84),
              height: 1.6,
            ),
          ),
          if (onCreate != null) ...[
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => onCreate!(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.add_circle_outline_rounded),
                label: const Text(
                  'أنشئ أول خطة الآن',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class WorkspaceTreatmentPlanCard extends StatelessWidget {
  const WorkspaceTreatmentPlanCard({
    required this.plan,
    required this.onView,
    required this.onDelete,
    required this.onToggle,
  });

  final TreatmentPlan plan;
  final Future<void> Function(String id)? onDelete;
  final Future<void> Function(TreatmentPlan plan)? onToggle;
  final Future<void> Function(TreatmentPlan plan)? onView;

  @override
  Widget build(BuildContext context) {
    final accent =
        plan.isActive ? const Color(0xFF0E9F6E) : const Color(0xFFF59E0B);
    final note = plan.notes?.trim();
    final displayNames = plan.exercises
        .map(
          (exercise) => exercise.exerciseName.trim().isEmpty
              ? 'تمرين علاجي'
              : exercise.exerciseName.trim(),
        )
        .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            context.adaptiveSurface,
            context.isDarkMode
                ? const Color(0xFF182628)
                : const Color(0xFFFDFEFE),
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: 0.20),
        ),
        boxShadow: [
          ...AppShadows.card(context.isDarkMode),
          BoxShadow(
            color: accent.withValues(alpha: context.isDarkMode ? 0.12 : 0.10),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        plan.isActive
                            ? Icons.check_circle_rounded
                            : Icons.pause_circle_rounded,
                        color: accent,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        plan.isActive ? 'نشطة الآن' : 'غير مفعلة',
                        style: TextStyle(
                          color: accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        plan.title,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.adaptiveTextPrimary,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatPlanDateRange(plan),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.adaptiveTextSecondary
                              .withValues(alpha: 0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                PlanInfoPill(
                  icon: Icons.fitness_center_rounded,
                  label: '${plan.exercises.length} تمارين',
                  accent: accent,
                ),
                PlanInfoPill(
                  icon: Icons.event_repeat_rounded,
                  label: _resolvePlanDurationLabel(plan),
                  accent: accent,
                ),
                PlanInfoPill(
                  icon: Icons.bolt_rounded,
                  label: _resolvePlanCadenceLabel(plan),
                  accent: accent,
                ),
              ],
            ),
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  note,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                    height: 1.55,
                  ),
                ),
              ),
            ],
            if (displayNames.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                'تمارين الخطة',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: context.adaptiveTextPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: displayNames
                    .take(4)
                    .map(
                      (name) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: context.isDarkMode
                              ? Colors.white.withValues(alpha: 0.06)
                              : const Color(0xFFF1F7F7),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color:
                                context.adaptiveStroke.withValues(alpha: 0.34),
                          ),
                        ),
                        child: Text(
                          name,
                          style: TextStyle(
                            color: context.adaptiveTextSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                TextButton.icon(
                  onPressed: onView == null ? null : () => onView!(plan),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColor.primaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: AppColor.primaryColor.withValues(alpha: 0.20),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.visibility_rounded, size: 18),
                  label: const Text(
                    'عرض',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton.icon(
                  onPressed: onDelete == null ? null : () => onDelete!(plan.id),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColor.error,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: AppColor.error.withValues(alpha: 0.24),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text(
                    'حذف',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onToggle == null ? null : () => onToggle!(plan),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: Icon(
                    plan.isActive
                        ? Icons.pause_circle_outline_rounded
                        : Icons.play_circle_fill_rounded,
                    size: 18,
                  ),
                  label: Text(
                    plan.isActive ? 'تعطيل' : 'تفعيل',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PlanInfoPill extends StatelessWidget {
  const PlanInfoPill({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

TreatmentPlan? _resolveNearestPlan(List<TreatmentPlan> items) {
  if (items.isEmpty) {
    return null;
  }

  final sorted = [...items];
  sorted.sort((first, second) {
    final firstDate = _tryParsePlanDate(first.endDate) ?? DateTime(9999);
    final secondDate = _tryParsePlanDate(second.endDate) ?? DateTime(9999);
    return firstDate.compareTo(secondDate);
  });
  return sorted.first;
}

String _resolvePlansHeroBody({
  required int totalPlans,
  required int activePlans,
}) {
  if (totalPlans == 0) {
    return 'أنشئ رحلة علاج واضحة بتوقيت وتمارين وملاحظات دقيقة من أول يوم.';
  }
  if (activePlans == 0) {
    return 'لديك خطط جاهزة، وتفعيل واحدة منها سيجعل المتابعة اليومية أوضح وأسهل.';
  }
  if (activePlans == 1) {
    return 'هناك خطة نشطة تقود المتابعة الحالية، وباقي الخطط متاحة للتوسع أو التبديل لاحقًا.';
  }
  return 'المسار العلاجي غني ومتنوع، وهناك أكثر من خطة نشطة تدعم المتابعة الحالية.';
}

String _formatPlanDateRange(TreatmentPlan plan) {
  return '${plan.startDate} ← ${plan.endDate}';
}

String _resolvePlanDurationLabel(TreatmentPlan plan) {
  final startDate = _tryParsePlanDate(plan.startDate);
  final endDate = _tryParsePlanDate(plan.endDate);
  if (startDate == null || endDate == null) {
    return 'فترة غير واضحة';
  }

  final days = endDate.difference(startDate).inDays + 1;
  if (days <= 0) {
    return 'راجع التواريخ';
  }
  if (days == 1) {
    return 'يوم واحد';
  }
  return '$days يومًا';
}

String _resolvePlanCadenceLabel(TreatmentPlan plan) {
  if (plan.exercises.isEmpty) {
    return 'بانتظار تمارين';
  }

  final totalDailyFrequency = plan.exercises.fold<int>(
    0,
    (sum, exercise) => sum + exercise.dailyFrequency,
  );
  final average = totalDailyFrequency / plan.exercises.length;
  final displayValue = average == average.roundToDouble()
      ? average.toStringAsFixed(0)
      : average.toStringAsFixed(1);
  return '${displayValue}x يوميًا';
}

DateTime? _tryParsePlanDate(String rawDate) {
  try {
    return DateTime.parse(rawDate);
  } catch (_) {
    return null;
  }
}

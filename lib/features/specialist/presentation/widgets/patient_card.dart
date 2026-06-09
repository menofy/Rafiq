import 'package:flutter/material.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';
import 'patient_progress_panel.dart';

class PatientCard extends StatelessWidget {
  const PatientCard({
    super.key,
    required this.patient,
  });

  final SpecialistPatient patient;

  @override
  Widget build(BuildContext context) {
    final progressValue =
        patient.progress.toDouble().clamp(0.0, 100.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: context.adaptiveStroke.withValues(
            alpha: context.isDarkMode ? 0.45 : 0.7,
          ),
        ),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              ChildProfileAvatar(
                childId: patient.id,
                childName: patient.name,
                size: 56,
                circular: false,
                borderRadius: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: context.semanticColors.success.withValues(
                              alpha: context.isDarkMode ? 0.18 : 0.10,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            'نشط',
                            style: TextStyle(
                              color: context.semanticColors.success,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            patient.name,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: context.adaptiveTextPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      patient.diagnosis,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: context.adaptiveTextPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'العمر: ${patient.age}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: context.adaptiveTextSecondary.withValues(
                          alpha: 0.82,
                        ),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          PatientProgressPanel(progress: progressValue),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppMetricCard(
                  title: 'الجلسات',
                  value: '${patient.sessionsCount}',
                  icon: Icons.calendar_today_outlined,
                  color: AppColor.primaryColor,
                  layout: AppMetricCardLayout.plainIcon,
                  useSurfaceCard: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  backgroundColor: context.adaptiveInputFill.withValues(
                    alpha: context.isDarkMode ? 0.92 : 0.82,
                  ),
                  borderRadius: 16,
                  iconSize: 18,
                  titleFontSize: 11,
                  valueFontSize: 18,
                  valueFontWeight: FontWeight.w800,
                  valueMaxLines: 1,
                  valueOverflow: TextOverflow.ellipsis,
                  titleColor:
                      context.adaptiveTextSecondary.withValues(alpha: 0.86),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppMetricCard(
                  title: 'التقارير',
                  value: '${patient.reportsCount}',
                  icon: Icons.description_outlined,
                  color: AppColor.primaryColor,
                  layout: AppMetricCardLayout.plainIcon,
                  useSurfaceCard: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  backgroundColor: context.adaptiveInputFill.withValues(
                    alpha: context.isDarkMode ? 0.92 : 0.82,
                  ),
                  borderRadius: 16,
                  iconSize: 18,
                  titleFontSize: 11,
                  valueFontSize: 18,
                  valueFontWeight: FontWeight.w800,
                  valueMaxLines: 1,
                  valueOverflow: TextOverflow.ellipsis,
                  titleColor:
                      context.adaptiveTextSecondary.withValues(alpha: 0.86),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: context.adaptiveInputFill,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    patient.nextSession,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  Icons.schedule_rounded,
                  size: 18,
                  color: context.adaptiveTextSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'الجلسة القادمة',
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        Routes.childWorkspaceScreen,
                        arguments: {
                          'childId': patient.id,
                          'childName': patient.name
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Text('عرض الملف'),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              InkWell(
                onTap: null,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: context.adaptiveSurface,
                    border: Border.all(
                      color: AppColor.primaryColor.withValues(alpha: 0.35),
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.description_outlined,
                      color: AppColor.primaryColor, size: 20),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              InkWell(
                onTap: null,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: context.adaptiveSurface,
                    border: Border.all(
                      color: AppColor.primaryColor.withValues(alpha: 0.35),
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.chat_bubble_outline_rounded,
                      color: AppColor.primaryColor, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

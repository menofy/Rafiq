import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';
import 'package:rafiq_app/features/guardian/presentation/mappers/appointment_item_mapper.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_assigned_exercise.dart';
import 'package:rafiq_app/features/guardian/data/helpers/guardian_scope_resolver.dart';

class GuardianHomeHeroSection extends StatelessWidget {
  const GuardianHomeHeroSection({
    super.key,
    required this.children,
    required this.appointments,
    required this.exercises,
    required this.directory,
    required this.selectedChildId,
    required this.onOpenReports,
    required this.onOpenNotifications,
    required this.onSelectChild,
    required this.onOpenSelectedChildWorkspace,
  });

  final List<Child> children;
  final List<Appointment> appointments;
  final List<GuardianAssignedExercise> exercises;
  final GuardianSpecialistDirectory directory;
  final String? selectedChildId;
  final VoidCallback onOpenReports;
  final VoidCallback onOpenNotifications;
  final ValueChanged<String?> onSelectChild;
  final ValueChanged<Child?> onOpenSelectedChildWorkspace;

  Child? _findChildById(List<Child> children, String childId) {
    for (final child in children) {
      if (child.id == childId) {
        return child;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    Child? getSelectedChild(String? id) {
      final selectedId = id?.trim();
      if (selectedId != null && selectedId.isNotEmpty) {
        return _findChildById(children, selectedId) ??
            (children.isEmpty ? null : children.first);
      }
      return children.isEmpty ? null : children.first;
    }

    final selectedChild = getSelectedChild(selectedChildId);
    final authState = context.read<AuthCubit>().state;
    final guardianName = (authState.session?.fullName ?? '').trim().isNotEmpty
        ? authState.session!.fullName.trim()
        : 'ولي الأمر';
    final nextAppointment = appointments.isNotEmpty
        ? AppointmentItemMapper.map(appointments.first, children, directory)
        : null;
    final todaySessions = appointments.where((appointment) {
      final local = appointment.scheduledAtUtc.toLocal();
      final now = DateTime.now();
      return local.year == now.year &&
          local.month == now.month &&
          local.day == now.day;
    }).length;

    return GuardianGradientCard(
      radius: 32,
      padding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            left: -16,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -58,
            right: -24,
            child: Container(
              width: 168,
              height: 168,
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
                  GuardianRoundIconButton(
                    icon: Icons.description_outlined,
                    onTap: onOpenReports,
                  ),
                  const SizedBox(width: 8),
                  GuardianRoundIconButton(
                    icon: Icons.notifications_none_rounded,
                    onTap: onOpenNotifications,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'لوحة المتابعة',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'صباح المتابعة',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                guardianName,
                style: const TextStyle(
                  color: AppColor.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'المواعيد القادمة، التقارير، والخطة اليومية كلها قدامك بشكل أوضح وأسرع.',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white70,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _HeroInfoPill(
                    icon: Icons.groups_rounded,
                    label: '${children.length} أطفال',
                  ),
                  _HeroInfoPill(
                    icon: Icons.event_available_rounded,
                    label: '$todaySessions جلسات اليوم',
                  ),
                  _HeroInfoPill(
                    icon: Icons.fitness_center_rounded,
                    label: '${exercises.length} تمارين نشطة',
                  ),
                ],
              ),
              if (children.length > 1) ...[
                const SizedBox(height: 16),
                GuardianChildSelector(
                  children: children,
                  selectedChildId: selectedChild?.id,
                  onSelected: onSelectChild,
                ),
              ],
              const SizedBox(height: 18),
              InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: children.isEmpty
                    ? null
                    : () => onOpenSelectedChildWorkspace(selectedChild),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          ChildProfileAvatar(
                            childId: selectedChild?.id ?? '',
                            childName: selectedChild?.fullName ?? 'الطفل',
                            size: 56,
                            circular: false,
                            borderRadius: 18,
                          ),
                          Positioned(
                            left: -4,
                            bottom: -4,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F766E),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 1.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.arrow_outward_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'ملف المتابعة الرئيسي',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              selectedChild?.fullName ??
                                  'لا يوجد أطفال مرتبطون',
                              style: const TextStyle(
                                color: AppColor.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              selectedChild?.diagnosis ??
                                  'سيظهر التشخيص هنا بعد الربط',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (nextAppointment != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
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
                              color: nextAppointment.accent
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              nextAppointment.timelineLabel ?? 'قريبًا',
                              style: TextStyle(
                                color: nextAppointment.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'أقرب جلسة',
                            style: TextStyle(
                              color: AppColor.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        nextAppointment.specialistName ?? 'الأخصائي المتابع',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${nextAppointment.name} • ${nextAppointment.mode}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: AppColor.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _LightMetaPill(
                            icon: Icons.calendar_today_rounded,
                            label: nextAppointment.date,
                          ),
                          _LightMetaPill(
                            icon: Icons.access_time_rounded,
                            label: nextAppointment.time,
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: const Text(
                    'لا توجد جلسات قادمة الآن. أول ما الأخصائي يضيف موعد جديد، هتلاقيه ظاهر هنا بشكل مباشر.',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Colors.white,
                      height: 1.6,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroInfoPill extends StatelessWidget {
  const _HeroInfoPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LightMetaPill extends StatelessWidget {
  const _LightMetaPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7F8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColor.textSecondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColor.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

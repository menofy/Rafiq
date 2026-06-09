import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/home/guardian_home_cubit.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/home/guardian_home_state.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_assigned_exercise.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_stat_item.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_exercise_session_page.dart';
import 'package:rafiq_app/features/workspace/presentation/pages/child_workspace_page.dart';

// New Architecture Refactored Components
import 'package:rafiq_app/features/guardian/presentation/widgets/home/guardian_home_hero_section.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/home/guardian_home_appointments_section.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/home/guardian_home_exercises_section.dart';

class GuardianHomeTab extends StatefulWidget {
  const GuardianHomeTab({
    super.key,
    required this.onOpenNotifications,
    required this.onOpenReports,
    required this.onSelectTab,
  });

  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenReports;
  final ValueChanged<int> onSelectTab;

  @override
  State<GuardianHomeTab> createState() => _GuardianHomeTabState();
}

class _GuardianHomeTabState extends State<GuardianHomeTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  void _selectChild(String? childId, GuardianHomeCubit cubit) {
    cubit.selectChild(childId);
  }

  List<GuardianStatItem> _buildStats(
    int childrenCount,
    int appointmentsCount,
    int exercisesCount,
    bool backendConnected,
  ) {
    return [
      GuardianStatItem(
        label: 'الأطفال',
        value: backendConnected ? childrenCount.toString() : '--',
        icon: Icons.groups_rounded,
        color: const Color(0xFF169B9D),
      ),
      GuardianStatItem(
        label: 'الجلسات القادمة',
        value: backendConnected ? appointmentsCount.toString() : '--',
        icon: Icons.event_available_rounded,
        color: const Color(0xFFF59E0B),
      ),
      GuardianStatItem(
        label: 'تمارين اليوم',
        value: backendConnected ? exercisesCount.toString() : '--',
        icon: Icons.auto_awesome_motion_rounded,
        color: const Color(0xFF22C55E),
      ),
    ];
  }

  void _openExerciseSession(
    BuildContext context,
    GuardianAssignedExercise exercise,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GuardianExerciseSessionPage(
          exercise: exercise,
        ),
      ),
    );
  }

  void _openSelectedChildWorkspace(BuildContext context, Child? selectedChild) {
    if (selectedChild == null) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChildWorkspacePage(
          childId: selectedChild.id,
          childName: selectedChild.fullName,
        ),
      ),
    );
  }

  List<Widget> _buildLoadedSections(
    BuildContext context,
    GuardianHomeLoaded state,
    GuardianHomeCubit cubit,
  ) {
    final stats = _buildStats(
      state.children.length,
      state.appointments.length,
      state.exercises.length,
      true,
    );

    return [
      GuardianHomeHeroSection(
        children: state.children,
        appointments: state.appointments,
        exercises: state.exercises,
        directory: state.directory,
        selectedChildId: state.selectedChildId,
        onOpenReports: widget.onOpenReports,
        onOpenNotifications: widget.onOpenNotifications,
        onSelectChild: (id) => _selectChild(id, cubit),
        onOpenSelectedChildWorkspace: (child) =>
            _openSelectedChildWorkspace(context, child),
      ),
      const SizedBox(height: AppSpacing.md),
      Row(
        children: stats.map((item) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GuardianStatCard(item: item),
            ),
          );
        }).toList(growable: false),
      ),
      const SizedBox(height: AppSpacing.xl),
      GuardianSectionHeader(
        title: 'المواعيد القادمة',
        actionLabel: 'عرض الكل',
        onTap: () => widget.onSelectTab(1),
      ),
      const SizedBox(height: 12),
      GuardianHomeAppointmentsSection(
        children: state.children,
        appointments: state.appointments,
        directory: state.directory,
        selectedChildId: state.selectedChildId,
        backendConnected: true,
      ),
      const SizedBox(height: 20),
      GuardianSectionHeader(
        title: 'التمارين اليومية',
        actionLabel: 'عرض الكل',
        onTap: () => widget.onSelectTab(2),
      ),
      const SizedBox(height: 12),
      GuardianHomeExercisesSection(
        children: state.children,
        exercises: state.exercises,
        selectedChildId: state.selectedChildId,
        backendConnected: true,
        onExerciseTap: (exercise) => _openExerciseSession(context, exercise),
      ),
      const SizedBox(height: 18),
      Row(
        children: [
          Expanded(
            child: GuardianQuickLinkTile(
              title: 'التقارير',
              subtitle: 'اطمن على آخر التقارير الطبية وتقدم الحالة',
              icon: Icons.description_outlined,
              iconColor: const Color(0xFFF59E0B),
              onTap: widget.onOpenReports,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GuardianQuickLinkTile(
              title: 'الدردشة',
              subtitle: 'تواصل مباشر مع الأخصائي المتابع في أي وقت',
              icon: Icons.chat_bubble_outline_rounded,
              iconColor: AppColor.primaryColor,
              onTap: () => widget.onSelectTab(3),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
    ];
  }

  List<Widget> _buildSkeletonSections() {
    return const [
      AppSkeletonCard(),
      SizedBox(height: AppSpacing.sm),
      AppSkeletonList(count: 2),
      SizedBox(height: AppSpacing.sm),
      AppSkeletonList(count: 2),
    ];
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocProvider<GuardianHomeCubit>(
      create: (_) => sl<GuardianHomeCubit>()..loadData(),
      child: BlocBuilder<GuardianHomeCubit, GuardianHomeState>(
        builder: (context, state) {
          final cubit = context.read<GuardianHomeCubit>();

          if (state is GuardianHomeInitial || state is GuardianHomeLoading) {
            return SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                children: _buildSkeletonSections(),
              ),
            );
          }

          if (state is GuardianHomeError) {
            return SafeArea(
              child: RefreshIndicator(
                onRefresh: () async => cubit.loadData(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                  children: [
                    GuardianErrorStateWidget(
                      title: 'حدث خطأ أثناء تحميل البيانات',
                      subtitle: 'يرجى التحقق من اتصالك والمحاولة مرة أخرى.',
                      onRetry: () => cubit.loadData(),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is GuardianHomeLoaded) {
            final sections = _buildLoadedSections(context, state, cubit);

            return SafeArea(
              child: RefreshIndicator(
                onRefresh: () async => cubit.loadData(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                  children: sections,
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';

import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_chats_page.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/dashboard/specialist_dashboard_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/dashboard/specialist_dashboard_state.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/dashboard_metric_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/dashboard_recent_patients_list.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/dashboard_upcoming_sessions.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_dashboard_hero_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_dashboard_quick_link_tile.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_dashboard_week_performance_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistDashboardPage extends StatefulWidget {
  const SpecialistDashboardPage({
    super.key,
    required this.onSelectTab,
  });

  final ValueChanged<int> onSelectTab;

  @override
  State<SpecialistDashboardPage> createState() =>
      _SpecialistDashboardPageState();
}

class _SpecialistDashboardPageState extends State<SpecialistDashboardPage> {
  void _openChats() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SpecialistChatsPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SpecialistDashboardCubit>(
      create: (_) => sl<SpecialistDashboardCubit>()..loadDashboard(),
      child: Builder(
        builder: (context) {
          return BlocBuilder<SpecialistDashboardCubit,
              SpecialistDashboardState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const SpecialistDashboardLoadingState();
              }

              if (state.hasError) {
                return SpecialistDashboardErrorState(
                  onRetry: () => context
                      .read<SpecialistDashboardCubit>()
                      .refreshDashboard(),
                );
              }

              final data = state.data;

              return SafeArea(
                child: RefreshIndicator(
                  onRefresh: () => context
                      .read<SpecialistDashboardCubit>()
                      .refreshDashboard(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
                    children: [
                      // Header Dashboard Hero Card
                      SpecialistDashboardHeroCard(
                        data: data,
                        onOpenChats: _openChats,
                        onRefresh: () => context
                            .read<SpecialistDashboardCubit>()
                            .refreshDashboard(),
                      ),
                      const SizedBox(height: 14),

                      // Metrics Cards Section
                      Row(
                        children: [
                          Expanded(
                            child: DashboardMetricCard(
                              title: 'الأطفال',
                              value: data.assignedChildrenLabel,
                              icon: Icons.groups_rounded,
                              color: AppColor.primaryColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DashboardMetricCard(
                              title: 'الجلسات اليوم',
                              value: data.sessionsTodayLabel,
                              icon: Icons.calendar_today_outlined,
                              color: const Color(0xFFF59E0B),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DashboardMetricCard(
                              title: 'التقارير',
                              value: data.reportsCountLabel,
                              icon: Icons.description_outlined,
                              color: const Color(0xFF2563EB),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // Today Sessions Section
                      SpecialistSectionHeader(
                        title: 'جلسات اليوم',
                        actionLabel: 'عرض الكل',
                        onTap: () => widget.onSelectTab(2),
                      ),
                      const SizedBox(height: 10),
                      ...data.todayAppointments.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: DashboardRealSessionCard(item: item),
                        ),
                      ),
                      if (data.todayAppointments.isEmpty)
                        const DashboardSessionPlaceholderCard(),
                      const SizedBox(height: 18),

                      // Recent Patients Section
                      SpecialistSectionHeader(
                        title: 'المرضى الأخيرون',
                        actionLabel: 'عرض الكل',
                        onTap: () => widget.onSelectTab(1),
                      ),
                      const SizedBox(height: 10),
                      ...data.latestChildren.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: DashboardRealPatientCard(item: item),
                        ),
                      ),
                      if (data.latestChildren.isEmpty)
                        const DashboardPatientPlaceholderCard(),
                      const SizedBox(height: 16),

                      // Weekly Performance Card
                      SpecialistDashboardWeekPerformanceCard(
                        rate: data.completionRateLabel,
                      ),
                      const SizedBox(height: 16),

                      // Quick Action Links
                      Row(
                        children: [
                          Expanded(
                            child: SpecialistDashboardQuickLinkTile(
                              title: 'الجدول',
                              subtitle: 'رتب جلساتك وشوف اليوم كله بنظرة واحدة',
                              icon: Icons.calendar_month_rounded,
                              iconColor: const Color(0xFFF59E0B),
                              onTap: () => widget.onSelectTab(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SpecialistDashboardQuickLinkTile(
                              title: 'التقارير',
                              subtitle: 'راجع واكتب التقارير الطبية بسرعة',
                              icon: Icons.edit_note_rounded,
                              iconColor: const Color(0xFF2563EB),
                              onTap: () => widget.onSelectTab(3),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class SpecialistDashboardLoadingState extends StatelessWidget {
  const SpecialistDashboardLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: AppSkeletonList(count: 4),
      ),
    );
  }
}

class SpecialistDashboardErrorState extends StatelessWidget {
  const SpecialistDashboardErrorState({
    super.key,
    required this.onRetry,
  });

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: AppErrorState(
          title: 'تعذر تحميل لوحة الأخصائي',
          subtitle: 'تحقق من الاتصال أو إعدادات الخادم ثم أعد المحاولة.',
          onAction: onRetry,
        ),
      ),
    );
  }
}

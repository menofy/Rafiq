import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_state.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_shared_widgets.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/add_session_modal.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistScheduleTab extends StatefulWidget {
  const SpecialistScheduleTab({super.key});

  @override
  State<SpecialistScheduleTab> createState() => _SpecialistScheduleTabState();
}

class _SpecialistScheduleTabState extends State<SpecialistScheduleTab> {
  int _selectedDayIndex = 0;

  void _showAddSessionModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<SpecialistSessionsCubit>(),
        child: AddSessionModal(
          onSessionAdded: () {
            context.read<SpecialistSessionsCubit>().refreshSessions();
          },
        ),
      ),
    );
  }

  void _handleSessionJoin(ScheduleViewData session) {
    Navigator.of(context).pushNamed(
      Routes.childWorkspaceScreen,
      arguments: {
        'childId': session.childId,
        'childName': session.childName,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SpecialistSessionsCubit>(
      create: (_) => sl<SpecialistSessionsCubit>()..loadSchedule(),
      child: Builder(
        builder: (context) {
          return BlocBuilder<SpecialistSessionsCubit, SpecialistSessionsState>(
            builder: (context, state) {
              if (state.isLoading && state.sessions.isEmpty) {
                return const SafeArea(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              // Map raw state appointments & children to ScheduleViewData
              final List<ScheduleViewData> scheduleViewItems = [];
              for (final item in state.sessions) {
                final child = state.children.firstWhere(
                  (c) => c.id == item.childId,
                  orElse: () => Child(
                    id: item.childId,
                    parentProfileId: '',
                    specialistProfileId: null,
                    fullName: 'طفلة/طفل مجهول',
                    dateOfBirth: '',
                    gender: ChildGender.male,
                    diagnosis: 'جلسة علاجية',
                  ),
                );

                scheduleViewItems.add(
                  ScheduleViewData(
                    appointment: item,
                    appointmentId: item.id,
                    childId: item.childId,
                    childName: child.fullName,
                    diagnosis: (child.diagnosis ?? '').trim().isEmpty
                        ? 'جلسة علاجية'
                        : child.diagnosis!,
                    scheduledAt: item.scheduledAtUtc.toLocal(),
                    durationMinutes: item.durationMinutes,
                    status: item.status,
                    notes: item.notes,
                  ),
                );
              }

              final now = DateTime.now();
              final days = List.generate(6, (i) => now.add(Duration(days: i)));
              final selectedDate = days[_selectedDayIndex];

              return SafeArea(
                child: RefreshIndicator(
                  onRefresh: () =>
                      context.read<SpecialistSessionsCubit>().refreshSessions(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                    children: [
                      SpecialistTopBar(
                        title: 'الجدول',
                        leadingIcon: Icons.add,
                        onLeadingTap: () => _showAddSessionModal(context),
                      ),
                      SpecialistScheduleDaySelector(
                        days: days,
                        sessions: scheduleViewItems,
                        selectedIndex: _selectedDayIndex,
                        onSelected: (index) =>
                            setState(() => _selectedDayIndex = index),
                      ),
                      const SizedBox(height: 16),
                      SpecialistScheduleSessionSection(
                        selectedDate: selectedDate,
                        sessions: scheduleViewItems,
                        onJoin: _handleSessionJoin,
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

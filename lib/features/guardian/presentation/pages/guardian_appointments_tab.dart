import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/appointments/guardian_appointments_cubit.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/appointments/guardian_appointments_state.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/appointments/appointment_details_bottom_sheet.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/appointments/appointment_calendar_strip.dart';
import 'package:rafiq_app/features/guardian/presentation/mappers/appointment_item_mapper.dart';
import 'package:rafiq_app/features/guardian/presentation/utils/appointment_helper.dart';
import 'package:rafiq_app/features/workspace/presentation/pages/child_workspace_page.dart';

class GuardianAppointmentsTab extends StatelessWidget {
  const GuardianAppointmentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GuardianAppointmentsCubit>()..loadData(),
      child: const _GuardianAppointmentsView(),
    );
  }
}

class _GuardianAppointmentsView extends StatelessWidget {
  const _GuardianAppointmentsView();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          await context.read<GuardianAppointmentsCubit>().loadData();
        },
        child:
            BlocBuilder<GuardianAppointmentsCubit, GuardianAppointmentsState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
              children: [
                const GuardianTopBar(title: 'المواعيد'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.semanticColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    'المعروض هنا هو الجلسات القادمة أو الجارية فقط، مع اسم الأخصائي ووقت 12 ساعة لتبقى المتابعة أوضح.',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontWeight: FontWeight.w700, height: 1.6),
                  ),
                ),
                const SizedBox(height: 12),
                const GuardianSegmentedHeader(
                  first: 'القادمة',
                  second: 'التقويم',
                  firstSelected: true,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Icon(
                      Icons.chevron_right_rounded,
                      color: context.adaptiveTextSecondary,
                    ),
                    const Spacer(),
                    Text(
                      '${DateTime.now().month}/${DateTime.now().year}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.chevron_left_rounded,
                      color: context.adaptiveTextSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const AppointmentCalendarStrip(),
                const SizedBox(height: 24),
                const Text(
                  'المواعيد القادمة',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22),
                ),
                if (state is GuardianAppointmentsLoading)
                  const GuardianLoadingStateWidget()
                else if (state is GuardianAppointmentsError)
                  GuardianErrorStateWidget(
                    title: 'لا توجد مواعيد متصلة حاليًا',
                    subtitle: 'سيتم عرض جدول الجلسات فور عودة الاتصال بالخادم.',
                    onRetry: () =>
                        context.read<GuardianAppointmentsCubit>().loadData(),
                  )
                else if (state is GuardianAppointmentsLoaded)
                  ..._buildAppointmentsList(context, state),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildAppointmentsList(
    BuildContext context,
    GuardianAppointmentsLoaded state,
  ) {
    if (state.appointments.isEmpty) {
      return [
        const GuardianEmptyStateWidget(
          title: 'لا توجد مواعيد قادمة',
          subtitle:
              'كل المواعيد المنتهية تم إخفاؤها تلقائيًا، والجديد سيظهر هنا فور إضافته.',
          icon: Icons.calendar_today_rounded,
        ),
      ];
    }

    return state.appointments.map((item) {
      final mapped = AppointmentItemMapper.map(
        item,
        state.children,
        state.directory,
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: GuardianAppointmentActionCard(
          item: mapped,
          onDetails: () => AppointmentDetailsBottomSheet.show(
            context: context,
            item: mapped,
            appointment: item,
            onOpenWorkspace: () => _joinAppointment(context, item, state),
          ),
          onJoin: () => _joinAppointment(context, item, state),
        ),
      );
    }).toList(growable: false);
  }

  // ─── Navigation ────────────────────────────────────────────────────

  void _joinAppointment(
    BuildContext context,
    Appointment appointment,
    GuardianAppointmentsLoaded state,
  ) {
    final matchedChild = AppointmentHelper.findChildById(
      appointment.childId,
      state.children,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChildWorkspacePage(
          childId: appointment.childId,
          childName: matchedChild?.fullName ?? 'طفلي',
          initialTab: 4,
        ),
      ),
    );
  }
}

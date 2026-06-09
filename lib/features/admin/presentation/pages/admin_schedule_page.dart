import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/services/appointments_service.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/admin/presentation/mappers/schedule_mapper.dart';
import 'package:rafiq_app/features/admin/data/models/schedule/schedule_models.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/schedule/create_session_sheet.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/schedule/schedule_appointment_card.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/schedule/schedule_calendar_section.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:rafiq_app/features/admin/data/services/admin_data_loader.dart';

class AdminSchedulePage extends StatefulWidget {
  const AdminSchedulePage({super.key});

  @override
  State<AdminSchedulePage> createState() => _AdminSchedulePageState();
}

class _AdminSchedulePageState extends State<AdminSchedulePage> {
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;

  List<Child> _children = const [];
  List<AdminScheduleAppointmentViewModel> _appointments = const [];
  int _selectedDayOffset = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _children = const [];
        _appointments = const [];
      } else {
        final result = await AdminDataLoader.loadScheduleData();
        final children = result.children;

        final appointments = <AdminScheduleAppointmentViewModel>[];
        for (final child in children) {
          try {
            final appointmentsResult = await sl<AppointmentsService>()
                .getAppointmentsByChild(childId: child.id, pageSize: 100);
            for (final appointment in appointmentsResult.items) {
              appointments.add(
                ScheduleMapper.buildAppointmentViewModel(
                  childName: child.fullName,
                  appointment: appointment,
                ),
              );
            }
          } catch (_) {
            // Continue loading other children if one fails
            continue;
          }
        }

        appointments.sort(
          (a, b) => a.appointment.scheduledAtUtc
              .compareTo(b.appointment.scheduledAtUtc),
        );

        _children = children;
        _appointments = appointments;
      }
    } on ApiError catch (e) {
      _children = const [];
      _appointments = const [];
      _error = e.getDisplayMessage();
    } catch (_) {
      _children = const [];
      _appointments = const [];
      _error = 'تعذر تحميل جدول الجلسات حاليًا.';
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });
  }

  List<AdminScheduleAppointmentViewModel> get _visibleAppointments {
    final selectedDate = DateTime.now().add(Duration(days: _selectedDayOffset));
    return _appointments.where((entry) {
      final local = entry.appointment.scheduledAtUtc.toLocal();
      return local.year == selectedDate.year &&
          local.month == selectedDate.month &&
          local.day == selectedDate.day;
    }).toList();
  }

  Future<void> _openCreateSessionOverlay() async {
    if (_children.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يوجد أطفال متاحون لإنشاء جلسة.')),
      );
      return;
    }

    final selectedDate =
        DateTime.now().add(Duration(days: _selectedDayOffset, hours: 10));
    final draft = await CreateSessionSheet.show(
      context: context,
      children: _children,
      initialChild: _children.first,
      initialDate: selectedDate,
    );

    if (draft == null || !mounted) {
      return;
    }

    final location = draft.location;
    final title = draft.title;
    final notes = location.isEmpty ? title : '$title - $location';
    await _submitCreateSession(
      selectedChild: draft.selectedChild,
      scheduledAt: draft.selectedDate,
      durationMinutes: 60,
      notes: notes,
    );
  }

  Future<void> _submitCreateSession({
    required Child selectedChild,
    required DateTime scheduledAt,
    required int durationMinutes,
    String? notes,
  }) async {
    final cleanedNotes = notes?.trim();

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        throw Exception();
      } else {
        await sl<AppointmentsService>().createAppointment(
          childId: selectedChild.id,
          scheduledAtUtc: scheduledAt.toUtc(),
          durationMinutes: durationMinutes,
          notes: cleanedNotes == null || cleanedNotes.isEmpty
              ? null
              : cleanedNotes,
        );
        await _loadData();
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تمت إضافة الجلسة بنجاح.')),
      );
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر إنشاء الجلسة حاليًا.')),
        );
      }
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _isSubmitting = false;
    });
  }

  Future<void> _completeAppointment(
    AdminScheduleAppointmentViewModel item,
  ) async {
    await _updateAppointmentStatus(item, complete: true);
  }

  Future<void> _updateAppointmentStatus(
    AdminScheduleAppointmentViewModel item, {
    required bool complete,
  }) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        throw Exception();
      } else if (complete) {
        await sl<AppointmentsService>().completeAppointment(
          appointmentId: item.appointment.id,
          scheduledAtUtc: item.appointment.scheduledAtUtc,
          durationMinutes: item.appointment.durationMinutes,
        );
        await _loadData();
      } else {
        await sl<AppointmentsService>().cancelAppointment(
          appointmentId: item.appointment.id,
          scheduledAtUtc: item.appointment.scheduledAtUtc,
          durationMinutes: item.appointment.durationMinutes,
        );
        await _loadData();
      }
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              complete ? 'تعذر إنهاء الجلسة.' : 'تعذر إلغاء الجلسة.',
            ),
          ),
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final todayAppointments = _visibleAppointments;
    final selectedDate = DateTime.now().add(Duration(days: _selectedDayOffset));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppSkeletonList(count: 4),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppOfflineBanner(
                  message: _error!,
                  onRetry: _loadData,
                ),
              )
            else
              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 110),
                  children: [
                    AdminTopBar(
                      title: 'الجدول',
                      leadingIcon: Icons.add_rounded,
                      onLeadingTap: () => _openCreateSessionOverlay(),
                    ),
                    const SizedBox(height: 12),
                    ScheduleCalendarSection(
                      selectedDate: selectedDate,
                      selectedDayOffset: _selectedDayOffset,
                      appointmentsCount: todayAppointments.length,
                      onDayOffsetChanged: (offset) {
                        setState(() {
                          _selectedDayOffset = offset;
                        });
                      },
                    ),
                    if (todayAppointments.isEmpty)
                      const AppEmptyState(
                        title: 'لا توجد جلسات في هذا اليوم',
                        subtitle: 'اختر يومًا آخر أو أضف جلسة جديدة.',
                        icon: Icons.calendar_month_outlined,
                      )
                    else
                      ...todayAppointments.map(
                        (item) => ScheduleAppointmentCard(
                          item: item,
                          isSubmitting: _isSubmitting,
                          onComplete: () => _completeAppointment(item),
                          onRefresh: _loadData,
                        ),
                      ),
                    const SizedBox(height: 4),
                    AdminPrimaryButton(
                      label: 'إضافة جلسة جديدة',
                      icon: Icons.add_rounded,
                      onPressed: () => _openCreateSessionOverlay(),
                    ),
                  ],
                ),
              ),
            if (_isSubmitting)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.08),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

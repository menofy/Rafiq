import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_schedule_date_helper.dart';
import 'package:rafiq_app/features/admin/data/models/schedule/schedule_models.dart';

class ScheduleMapper {
  static AdminScheduleAppointmentViewModel buildAppointmentViewModel({
    required Appointment appointment,
    required String childName,
  }) {
    final endTime = appointment.scheduledAtUtc.add(
      Duration(minutes: appointment.durationMinutes),
    );
    final notes = appointment.notes?.trim();

    return AdminScheduleAppointmentViewModel(
      appointment: appointment,
      childName: childName,
      title: notes?.isNotEmpty == true ? appointment.notes! : 'جلسة علاجية',
      startTime: AdminScheduleDateHelper.timeOnly(appointment.scheduledAtUtc),
      endTime: AdminScheduleDateHelper.timeOnly(endTime),
      statusLabel: appointment.status.displayName,
      actionLabel: appointment.status.isActive ? 'تم' : 'تحديث',
      isActive: appointment.status.isActive,
    );
  }
}

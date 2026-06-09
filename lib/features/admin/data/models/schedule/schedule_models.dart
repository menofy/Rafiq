import 'package:rafiq_app/core/models/appointment.dart';

class AdminScheduleAppointmentViewModel {
  const AdminScheduleAppointmentViewModel({
    required this.appointment,
    required this.childName,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.statusLabel,
    required this.actionLabel,
    required this.isActive,
  });

  final Appointment appointment;
  final String childName;
  final String title;
  final String startTime;
  final String endTime;
  final String statusLabel;
  final String actionLabel;
  final bool isActive;
}

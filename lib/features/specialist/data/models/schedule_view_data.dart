import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';

class ScheduleViewData {
  const ScheduleViewData({
    required this.appointment,
    required this.appointmentId,
    required this.childId,
    required this.childName,
    required this.diagnosis,
    required this.scheduledAt,
    required this.durationMinutes,
    required this.status,
    required this.notes,
  });

  final Appointment appointment;
  final String appointmentId;
  final String childId;
  final String childName;
  final String diagnosis;
  final DateTime scheduledAt;
  final int durationMinutes;
  final AppointmentStatus status;
  final String? notes;
}

import 'package:rafiq_app/core/utils/enums/enums.dart';

class Appointment {
  final String id;
  final String childId;
  final String specialistUserId;
  final DateTime scheduledAtUtc;
  final int durationMinutes;
  final String? notes;
  final AppointmentStatus status;
  final DateTime createdAtUtc;
  final DateTime? updatedAtUtc;

  Appointment({
    required this.id,
    required this.childId,
    required this.specialistUserId,
    required this.scheduledAtUtc,
    required this.durationMinutes,
    required this.notes,
    required this.status,
    required this.createdAtUtc,
    required this.updatedAtUtc,
  });

  int get durationInMinutes => durationMinutes;

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id']?.toString() ?? '',
      childId: json['childId']?.toString() ?? '',
      specialistUserId: json['specialistUserId']?.toString() ?? '',
      scheduledAtUtc: DateTime.parse(
        json['scheduledAtUtc']?.toString() ??
            DateTime.now().toUtc().toIso8601String(),
      ),
      durationMinutes: json['durationMinutes'] as int? ??
          json['durationInMinutes'] as int? ??
          0,
      notes: json['notes']?.toString(),
      status: AppointmentStatus.fromValue(json['status'] as int? ?? 1) ??
          AppointmentStatus.scheduled,
      createdAtUtc: DateTime.parse(
        json['createdAtUtc']?.toString() ??
            DateTime.now().toUtc().toIso8601String(),
      ),
      updatedAtUtc: json['updatedAtUtc'] != null
          ? DateTime.parse(json['updatedAtUtc'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'childId': childId,
      'specialistUserId': specialistUserId,
      'scheduledAtUtc': scheduledAtUtc.toUtc().toIso8601String(),
      'durationMinutes': durationMinutes,
      'notes': notes,
      'status': status.value,
      'createdAtUtc': createdAtUtc.toUtc().toIso8601String(),
      'updatedAtUtc': updatedAtUtc?.toUtc().toIso8601String(),
    };
  }
}

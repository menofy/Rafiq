import 'package:rafiq_app/core/utils/enums/enums.dart';

class MiniAppointment {
  const MiniAppointment({
    required this.childName,
    required this.date,
    this.diagnosis,
    this.durationMinutes,
    this.status,
  });

  final String childName;
  final DateTime date;
  final String? diagnosis;
  final int? durationMinutes;
  final AppointmentStatus? status;

  static MiniAppointment? fromDashboardJson(Map<String, dynamic> json) {
    String? firstString(List<String> keys) {
      for (final key in keys) {
        final value = json[key]?.toString().trim();
        if (value != null && value.isNotEmpty) {
          return value;
        }
      }
      return null;
    }

    dynamic firstValue(List<String> keys) {
      for (final key in keys) {
        if (json.containsKey(key)) {
          return json[key];
        }
      }
      return null;
    }

    final childName = firstString(
          const ['childName', 'fullName', 'name', 'patientName'],
        ) ??
        '';
    final scheduledAtRaw = firstString(
      const [
        'scheduledAtUtc',
        'scheduledAt',
        'appointmentDate',
        'date',
        'startTime',
      ],
    );
    final scheduledAt =
        scheduledAtRaw == null ? null : DateTime.tryParse(scheduledAtRaw);
    final durationValue =
        firstValue(const ['durationMinutes', 'durationInMinutes']);
    final statusValue = firstValue(const ['status', 'appointmentStatus']);

    if (childName.isEmpty || scheduledAt == null) {
      return null;
    }

    return MiniAppointment(
      childName: childName,
      date: scheduledAt.toLocal(),
      diagnosis: firstString(const ['diagnosis', 'childDiagnosis']),
      durationMinutes: durationValue is int
          ? durationValue
          : durationValue is num
              ? durationValue.toInt()
              : int.tryParse(durationValue?.toString() ?? ''),
      status: statusValue is String
          ? AppointmentStatus.fromString(statusValue) ??
              AppointmentStatus.fromValue(int.tryParse(statusValue) ?? -1)
          : AppointmentStatus.fromValue(
              statusValue is int
                  ? statusValue
                  : statusValue is num
                      ? statusValue.toInt()
                      : int.tryParse(statusValue?.toString() ?? '') ?? -1,
            ),
    );
  }
}

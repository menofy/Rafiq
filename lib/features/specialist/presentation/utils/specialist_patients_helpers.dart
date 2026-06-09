import 'package:rafiq_app/core/models/appointment.dart';

class SpecialistPatientsHelpers {
  const SpecialistPatientsHelpers._();

  static String diagnosisLabel(String? diagnosis) {
    final value = diagnosis?.trim() ?? '';
    return value.isEmpty ? 'لا يوجد تشخيص' : value;
  }

  static String nextSessionLabel(List<Appointment> appointments) {
    final now = DateTime.now();
    final upcoming = appointments
        .where((appointment) => appointment.scheduledAtUtc.isAfter(now))
        .toList()
      ..sort((a, b) => a.scheduledAtUtc.compareTo(b.scheduledAtUtc));

    if (upcoming.isEmpty) {
      return 'لا يوجد';
    }

    final next = upcoming.first.scheduledAtUtc.toLocal();
    final hour = next.hour.toString().padLeft(2, '0');
    final minute = next.minute.toString().padLeft(2, '0');
    return '${next.day}/${next.month} $hour:$minute';
  }

  static int normalizeProgress(double rawValue) {
    final normalized = rawValue <= 1 ? rawValue * 100 : rawValue;
    return normalized.round().clamp(0, 100);
  }

  static double normalizeAccuracy(double rawValue) {
    final normalized = rawValue <= 1 ? rawValue * 100 : rawValue;
    return normalized.clamp(0, 100).toDouble();
  }
}

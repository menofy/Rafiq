import 'package:rafiq_app/core/models/child.dart';

class MiniChild {
  const MiniChild({
    required this.name,
    this.diagnosis,
    this.ageLabel,
  });

  final String name;
  final String? diagnosis;
  final String? ageLabel;

  factory MiniChild.fromChild(Child child) {
    return MiniChild(
      name: child.fullName,
      diagnosis: child.diagnosis,
      ageLabel: _ageLabelFromDate(child.dateOfBirth),
    );
  }

  static String? _ageLabelFromDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) {
      return null;
    }

    try {
      final birthDate = DateTime.parse(rawDate);
      final now = DateTime.now();
      var years = now.year - birthDate.year;

      if (now.month < birthDate.month ||
          (now.month == birthDate.month && now.day < birthDate.day)) {
        years--;
      }

      if (years < 0) {
        return null;
      }

      return '$years سنوات';
    } catch (_) {
      return null;
    }
  }
}

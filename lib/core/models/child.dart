import 'package:rafiq_app/core/utils/enums/enums.dart';

class Child {
  final String id;
  final String parentProfileId;
  final String? specialistProfileId;
  final String fullName;
  final String? dateOfBirth; // DateOnly
  final ChildGender gender;
  final String? diagnosis;

  Child({
    required this.id,
    required this.parentProfileId,
    required this.specialistProfileId,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    required this.diagnosis,
  });

  // Backward-compatible aliases used by older code paths.
  String get parentId => parentProfileId;
  String? get medicalHistory => diagnosis;
  String? get condition => diagnosis;

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      id: json['id']?.toString() ?? '',
      parentProfileId: json['parentProfileId']?.toString() ?? '',
      specialistProfileId: json['specialistProfileId']?.toString(),
      fullName: json['fullName']?.toString() ?? '',
      dateOfBirth: json['dateOfBirth']?.toString(),
      gender: ChildGender.fromValue(json['gender'] as int? ?? 1) ??
          ChildGender.male,
      diagnosis: json['diagnosis']?.toString() ?? json['condition']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parentProfileId': parentProfileId,
      'specialistProfileId': specialistProfileId,
      'fullName': fullName,
      'dateOfBirth': dateOfBirth,
      'gender': gender.value,
      'diagnosis': diagnosis,
    };
  }
}

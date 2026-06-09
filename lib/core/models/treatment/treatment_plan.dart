import 'package:rafiq_app/core/models/treatment/treatment_plan_exercise.dart';

class TreatmentPlan {
  final String id;
  final String childId;
  final String specialistProfileId;
  final String title;
  final String? notes;
  final String startDate; // DateOnly
  final String endDate; // DateOnly
  final bool isActive;
  final List<TreatmentPlanExercise> exercises;

  TreatmentPlan({
    required this.id,
    required this.childId,
    required this.specialistProfileId,
    required this.title,
    required this.notes,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.exercises,
  });

  factory TreatmentPlan.fromJson(Map<String, dynamic> json) {
    return TreatmentPlan(
      id: json['id']?.toString() ?? '',
      childId: json['childId']?.toString() ?? '',
      specialistProfileId: json['specialistProfileId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      notes: json['notes']?.toString(),
      startDate: json['startDate']?.toString() ?? '',
      endDate: json['endDate']?.toString() ?? '',
      isActive: json['isActive'] as bool? ?? false,
      exercises: (json['exercises'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(TreatmentPlanExercise.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'childId': childId,
      'specialistProfileId': specialistProfileId,
      'title': title,
      'notes': notes,
      'startDate': startDate,
      'endDate': endDate,
      'isActive': isActive,
      'exercises': exercises.map((e) => e.toJson()).toList(),
    };
  }
}

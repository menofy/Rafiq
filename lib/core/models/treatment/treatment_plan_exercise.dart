class TreatmentPlanExercise {
  final String id;
  final String exerciseId;
  final String exerciseName;
  final int expectedReps;
  final int sets;
  final int dailyFrequency;

  TreatmentPlanExercise({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.expectedReps,
    required this.sets,
    required this.dailyFrequency,
  });

  factory TreatmentPlanExercise.fromJson(Map<String, dynamic> json) {
    return TreatmentPlanExercise(
      id: json['id']?.toString() ?? '',
      exerciseId: json['exerciseId']?.toString() ?? '',
      exerciseName: json['exerciseName']?.toString() ?? '',
      expectedReps: json['expectedReps'] as int? ?? 0,
      sets: json['sets'] as int? ?? 0,
      dailyFrequency: json['dailyFrequency'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'expectedReps': expectedReps,
      'sets': sets,
      'dailyFrequency': dailyFrequency,
    };
  }
}

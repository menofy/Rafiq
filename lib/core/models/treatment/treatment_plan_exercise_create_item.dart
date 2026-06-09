class TreatmentPlanExerciseCreateItem {
  final String exerciseId;
  final int expectedReps;
  final int sets;
  final int dailyFrequency;

  const TreatmentPlanExerciseCreateItem({
    required this.exerciseId,
    required this.expectedReps,
    required this.sets,
    required this.dailyFrequency,
  });

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': int.tryParse(exerciseId) ?? 0,
      'expectedReps': expectedReps,
      'sets': sets,
      'dailyFrequency': dailyFrequency,
    };
  }
}

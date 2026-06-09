/// Represents a single exercise assigned to a child via a treatment plan.
/// Combines [TreatmentPlanExercise] metadata with full [Exercise] details.
class GuardianAssignedExercise {
  const GuardianAssignedExercise({
    required this.treatmentPlanExerciseId,
    required this.exerciseId,
    required this.name,
    required this.exerciseType,
    required this.description,
    required this.mediaId,
    required this.mediaUrl,
    required this.mediaThumbnailUrl,
    required this.expectedReps,
    required this.sets,
    required this.dailyFrequency,
    required this.isActive,
    required this.childId,
  });

  final String treatmentPlanExerciseId;
  final String exerciseId;
  final String name;
  final String exerciseType;
  final String description;
  final String? mediaId;
  final String? mediaUrl;
  final String? mediaThumbnailUrl;
  final int expectedReps;
  final int sets;
  final int dailyFrequency;
  final bool isActive;
  final String childId;
}

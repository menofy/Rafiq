import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_assigned_exercise.dart';

sealed class GuardianExercisesState {}

class GuardianExercisesInitial extends GuardianExercisesState {}

class GuardianExercisesLoading extends GuardianExercisesState {}

class GuardianExercisesLoaded extends GuardianExercisesState {
  final List<Child> children;
  final List<GuardianAssignedExercise> exercises;
  final String? selectedChildId;

  GuardianExercisesLoaded({
    required this.children,
    required this.exercises,
    this.selectedChildId,
  });

  GuardianExercisesLoaded copyWith({
    List<Child>? children,
    List<GuardianAssignedExercise>? exercises,
    String? selectedChildId,
    bool clearSelectedChild = false,
  }) {
    return GuardianExercisesLoaded(
      children: children ?? this.children,
      exercises: exercises ?? this.exercises,
      selectedChildId:
          clearSelectedChild ? null : selectedChildId ?? this.selectedChildId,
    );
  }
}

class GuardianExercisesError extends GuardianExercisesState {}

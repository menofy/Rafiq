import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/features/guardian/domain/repositories/guardian_repository.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/exercises/guardian_exercises_state.dart';

class GuardianExercisesCubit extends Cubit<GuardianExercisesState> {
  final GuardianRepository _repository;

  GuardianExercisesCubit({
    required GuardianRepository repository,
  })  : _repository = repository,
        super(GuardianExercisesInitial());

  Future<void> loadData() async {
    emit(GuardianExercisesLoading());
    try {
      final children = await _repository.getChildren();
      final exercises = await _repository.getAssignedExercises(children);

      final selectedChildId = children.length == 1 ? children.first.id : null;

      emit(GuardianExercisesLoaded(
        children: children,
        exercises: exercises,
        selectedChildId: selectedChildId,
      ));
    } catch (_) {
      emit(GuardianExercisesError());
    }
  }

  void selectChild(String? childId) {
    final current = state;
    if (current is! GuardianExercisesLoaded) return;
    emit(current.copyWith(
      selectedChildId: childId,
      clearSelectedChild: childId == null,
    ));
  }
}

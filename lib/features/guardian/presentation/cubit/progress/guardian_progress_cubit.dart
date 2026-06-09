import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/features/guardian/domain/repositories/guardian_repository.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/progress/guardian_progress_state.dart';

class GuardianProgressCubit extends Cubit<GuardianProgressState> {
  final GuardianRepository _repository;

  GuardianProgressCubit({
    required GuardianRepository repository,
  })  : _repository = repository,
        super(GuardianProgressInitial());

  Future<void> loadData({String? preferredChildId}) async {
    final previousSelectedId = state is GuardianProgressLoaded
        ? (state as GuardianProgressLoaded).selectedChildId
        : preferredChildId;

    emit(GuardianProgressLoading());
    try {
      final progressData = await _repository.getProgressData();
      final selectedChildId = _resolveSelectedChildId(
        progressData.children,
        previousSelectedId,
      );

      emit(GuardianProgressLoaded(
        children: progressData.children,
        reports: progressData.reports,
        selectedChildId: selectedChildId,
      ));
    } catch (_) {
      emit(GuardianProgressError());
    }
  }

  void selectChild(String? childId) {
    final current = state;
    if (current is! GuardianProgressLoaded) return;

    final normalizedChildId = childId?.trim();
    emit(current.copyWith(
      selectedChildId: normalizedChildId,
      clearSelectedChild:
          normalizedChildId == null || normalizedChildId.isEmpty,
    ));
  }

  String? _resolveSelectedChildId(List<Child> children, String? childId) {
    final selectedId = childId?.trim();
    if (selectedId != null &&
        selectedId.isNotEmpty &&
        children.any((child) => child.id.trim() == selectedId)) {
      return selectedId;
    }

    return children.length == 1 ? children.first.id : null;
  }
}

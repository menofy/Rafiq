import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/features/specialist/domain/repositories/specialist_repository.dart';
import 'specialist_sessions_state.dart';

mixin SpecialistSessionsPagination on Cubit<SpecialistSessionsState> {
  SpecialistRepository get specialistRepository;
  int get pageSize;

  /// Load more sessions (pagination)
  Future<void> loadMoreSessions() async {
    if (state.selectedChildId == null ||
        state.selectedChildId!.isEmpty ||
        !state.hasMoreSessions ||
        state.isLoadingMore) {
      return;
    }

    try {
      emit(state.copyWith(isLoadingMore: true));

      final nextPage = state.pageNumber + 1;
      final result = await specialistRepository.getAppointmentsByChild(
        childId: state.selectedChildId!,
        pageNumber: nextPage,
        pageSize: pageSize,
      );

      emit(state.copyWith(
        status: SpecialistSessionsStatus.sessionsLoaded,
        sessions: [...state.sessions, ...result.items],
        pageNumber: nextPage,
        hasMoreSessions: result.items.length >= pageSize,
        isLoadingMore: false,
      ));
    } on ApiError catch (e) {
      emit(state.copyWith(
        isLoadingMore: false,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingMore: false,
        errorMessage: 'Failed to load more sessions: ${e.toString()}',
      ));
    }
  }
}

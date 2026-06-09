import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/cubit/realtime/realtime_events_cubit.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/services/auth_service.dart';
import 'package:rafiq_app/features/specialist/domain/repositories/specialist_repository.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_state.dart';

class SpecialistSessionsCubit extends Cubit<SpecialistSessionsState> {
  final SpecialistRepository _specialistRepository;
  final AuthService _authService;

  StreamSubscription? _realTimeSubscription;
  static const int _pageSize = 20;

  SpecialistSessionsCubit({
    required SpecialistRepository specialistRepository,
    required AuthService authService,
  })  : _specialistRepository = specialistRepository,
        _authService = authService,
        super(const SpecialistSessionsState()) {
    _listenToRealTimeUpdates();
  }

  /// Load children assigned to the current specialist
  Future<void> loadAssignedChildren() async {
    try {
      if (isClosed) return;
      emit(state.copyWith(status: SpecialistSessionsStatus.loadingChildren));

      if (!_authService.hasActiveSession()) {
        if (isClosed) return;
        emit(state.copyWith(
          status: SpecialistSessionsStatus.failure,
          errorMessage: 'Specialist session not found',
        ));
        return;
      }

      final specialistProfileId =
          await _specialistRepository.resolveSpecialistProfileId();
      if (specialistProfileId == null || specialistProfileId.isEmpty) {
        if (isClosed) return;
        emit(state.copyWith(
          status: SpecialistSessionsStatus.failure,
          errorMessage: 'Specialist profile not found',
        ));
        return;
      }

      final children =
          await _specialistRepository.getAssignedChildren(pageSize: 100);

      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.childrenLoaded,
        children: children,
        clearError: true,
      ));
    } on ApiError catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'Failed to load children: ${e.toString()}',
      ));
    }
  }

  /// Select a child and load their sessions
  Future<void> selectChild(String childId) async {
    try {
      if (isClosed) return;
      emit(state.copyWith(
        selectedChildId: childId,
        pageNumber: 1,
        sessions: const [],
        clearError: true,
      ));

      await loadSessionsForChild();
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'Failed to select child: ${e.toString()}',
      ));
    }
  }

  /// Load sessions (appointments) for the selected child
  Future<void> loadSessionsForChild() async {
    if (state.selectedChildId == null || state.selectedChildId!.isEmpty) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'No child selected',
      ));
      return;
    }

    try {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.loadingSessions,
        clearError: true,
      ));

      final result = await _specialistRepository.getAppointmentsByChild(
        childId: state.selectedChildId!,
        pageNumber: 1,
        pageSize: _pageSize,
      );

      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.sessionsLoaded,
        sessions: result.items,
        pageNumber: 1,
        hasMoreSessions: result.items.length >= _pageSize,
      ));
    } on ApiError catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'Failed to load sessions: ${e.toString()}',
      ));
    }
  }

  /// Load more sessions (pagination)
  Future<void> loadMoreSessions() async {
    if (state.selectedChildId == null ||
        state.selectedChildId!.isEmpty ||
        !state.hasMoreSessions ||
        state.isLoadingMore) {
      return;
    }

    try {
      if (isClosed) return;
      emit(state.copyWith(isLoadingMore: true));

      final nextPage = state.pageNumber + 1;
      final result = await _specialistRepository.getAppointmentsByChild(
        childId: state.selectedChildId!,
        pageNumber: nextPage,
        pageSize: _pageSize,
      );

      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.sessionsLoaded,
        sessions: [...state.sessions, ...result.items],
        pageNumber: nextPage,
        hasMoreSessions: result.items.length >= _pageSize,
        isLoadingMore: false,
      ));
    } on ApiError catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        isLoadingMore: false,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        isLoadingMore: false,
        errorMessage: 'Failed to load more sessions: ${e.toString()}',
      ));
    }
  }

  /// Create a new session (appointment)
  Future<void> createSession({
    required DateTime scheduledAtUtc,
    required int durationMinutes,
    String? notes,
  }) async {
    if (state.selectedChildId == null || state.selectedChildId!.isEmpty) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'No child selected',
      ));
      return;
    }

    try {
      if (isClosed) return;
      emit(state.copyWith(status: SpecialistSessionsStatus.creatingSession));

      final newAppointment = await _specialistRepository.createAppointment(
        childId: state.selectedChildId!,
        scheduledAtUtc: scheduledAtUtc,
        durationMinutes: durationMinutes,
        notes: notes,
      );

      // Add the new appointment to the list (at beginning for most recent)
      final updatedSessions = [newAppointment, ...state.sessions];

      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.sessionCreated,
        sessions: updatedSessions,
        clearError: true,
      ));

      // Reset to loaded state after a short delay
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!isClosed &&
            state.status == SpecialistSessionsStatus.sessionCreated) {
          emit(state.copyWith(
            status: SpecialistSessionsStatus.sessionsLoaded,
          ));
        }
      });
    } on ApiError catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'Failed to create session: ${e.toString()}',
      ));
    }
  }

  /// Refresh the current sessions list
  Future<void> refreshSessions() async {
    await loadSessionsForChild();
  }

  /// Clear error message
  void clearError() {
    emit(state.copyWith(clearError: true));
  }

  /// Listen to real-time updates and auto-refresh sessions
  void _listenToRealTimeUpdates() {
    try {
      final realTimeEvents = sl<RealTimeEventsCubit>();
      _realTimeSubscription = realTimeEvents.stream.listen((realTimeState) {
        // Check if there's an appointment update and we have a selected child
        if (state.selectedChildId != null &&
            state.selectedChildId!.isNotEmpty &&
            (realTimeState.messageUpdated || realTimeState.sessionUpdated)) {
          // Auto-refresh sessions when real-time event is received
          refreshSessions();
        }
      });
    } catch (e) {
      // RealTimeEventsCubit might not be registered, silently skip
    }
  }

  @override
  Future<void> close() {
    _realTimeSubscription?.cancel();
    return super.close();
  }
}

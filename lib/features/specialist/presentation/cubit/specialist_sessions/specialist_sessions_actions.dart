import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/features/specialist/domain/repositories/specialist_repository.dart';
import 'package:rafiq_app/core/services/auth_service.dart';
import 'specialist_sessions_state.dart';
import 'specialist_sessions_helpers.dart';

mixin SpecialistSessionsActions on Cubit<SpecialistSessionsState> {
  SpecialistRepository get specialistRepository;
  AuthService get authService;
  SpecialistSessionsHelpers get helpers;

  int get pageSize;

  /// Load children assigned to the current specialist
  Future<void> loadAssignedChildren() async {
    try {
      emit(state.copyWith(status: SpecialistSessionsStatus.loadingChildren));

      if (!authService.hasActiveSession()) {
        emit(state.copyWith(
          status: SpecialistSessionsStatus.failure,
          errorMessage: 'Specialist session not found',
        ));
        return;
      }

      final specialistProfileId =
          await specialistRepository.resolveSpecialistProfileId();
      if (specialistProfileId == null || specialistProfileId.isEmpty) {
        emit(state.copyWith(
          status: SpecialistSessionsStatus.failure,
          errorMessage: 'Specialist profile not found',
        ));
        return;
      }

      final children =
          await specialistRepository.getAssignedChildren(pageSize: 100);

      emit(state.copyWith(
        status: SpecialistSessionsStatus.childrenLoaded,
        children: children,
        clearError: true,
      ));
    } on ApiError catch (e) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'Failed to load children: ${e.toString()}',
      ));
    }
  }

  /// Select a child and load their sessions
  Future<void> selectChild(String childId) async {
    try {
      emit(state.copyWith(
        selectedChildId: childId,
        pageNumber: 1,
        sessions: const [],
        clearError: true,
      ));

      await loadSessionsForChild();
    } catch (e) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'Failed to select child: ${e.toString()}',
      ));
    }
  }

  /// Load sessions (appointments) for the selected child
  Future<void> loadSessionsForChild() async {
    if (state.selectedChildId == null || state.selectedChildId!.isEmpty) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'No child selected',
      ));
      return;
    }

    try {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.loadingSessions,
        clearError: true,
      ));

      final result = await specialistRepository.getAppointmentsByChild(
        childId: state.selectedChildId!,
        pageNumber: 1,
        pageSize: pageSize,
      );

      emit(state.copyWith(
        status: SpecialistSessionsStatus.sessionsLoaded,
        sessions: result.items,
        pageNumber: 1,
        hasMoreSessions: result.items.length >= pageSize,
      ));
    } on ApiError catch (e) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'Failed to load sessions: ${e.toString()}',
      ));
    }
  }

  /// Load appointments for all assigned children (for the schedule tab)
  Future<void> loadSchedule() async {
    try {
      emit(state.copyWith(status: SpecialistSessionsStatus.loadingSessions));

      List<Child> children = state.children;
      if (children.isEmpty) {
        children =
            await specialistRepository.getAssignedChildren(pageSize: 100);
      }

      final List<Appointment> allAppointments = [];

      for (final child in children) {
        try {
          final result = await specialistRepository.getAppointmentsByChild(
            childId: child.id,
            pageSize: 30,
          );
          for (final item in result.items) {
            if (item.status == AppointmentStatus.cancelled) continue;
            // Show appointments even if specialistUserId is empty or doesn't match exactly
            // This ensures newly created appointments are visible immediately
            allAppointments.add(item);
          }
        } catch (_) {
          // Ignore failures for individual children to avoid blocking the schedule view
        }
      }

      allAppointments
          .sort((a, b) => a.scheduledAtUtc.compareTo(b.scheduledAtUtc));

      emit(state.copyWith(
        status: SpecialistSessionsStatus.sessionsLoaded,
        children: children,
        sessions: allAppointments,
        clearError: true,
      ));
    } on ApiError catch (e) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'Failed to load schedule: ${e.toString()}',
      ));
    }
  }

  /// Create a new session (appointment)
  Future<void> createSession({
    String? childId,
    required DateTime scheduledAtUtc,
    required int durationMinutes,
    String? notes,
  }) async {
    final effectiveChildId = childId ?? state.selectedChildId;
    if (effectiveChildId == null || effectiveChildId.isEmpty) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'No child selected',
      ));
      return;
    }

    if (!helpers.isValidSessionData(
      childId: effectiveChildId,
      scheduledAtUtc: scheduledAtUtc,
      durationMinutes: durationMinutes,
    )) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'Invalid session data',
      ));
      return;
    }

    try {
      // Client-side conflict detection to avoid server 400 (overlap) errors
      final currentUserId = authService.getCurrentUserId()?.trim() ?? '';
      final List<Appointment> existingAppointments = [];

      // Prefer using cached children if available
      List<Child> children = state.children;
      if (children.isEmpty) {
        try {
          children =
              await specialistRepository.getAssignedChildren(pageSize: 100);
        } catch (_) {
          children = [];
        }
      }

      if (currentUserId.isNotEmpty) {
        // Collect appointments for the current specialist across assigned children
        for (final c in children) {
          try {
            final res = await specialistRepository.getAppointmentsByChild(
              childId: c.id,
              pageSize: 50,
            );
            for (final ap in res.items) {
              if (ap.status == AppointmentStatus.cancelled) continue;
              if ((ap.specialistUserId ?? '').trim() == currentUserId) {
                existingAppointments.add(ap);
              }
            }
          } catch (_) {
            // ignore individual child failures
          }
        }
      } else {
        // Fallback: check appointments for the target child only
        try {
          final res = await specialistRepository.getAppointmentsByChild(
            childId: effectiveChildId,
            pageSize: 50,
          );
          for (final ap in res.items) {
            if (ap.status == AppointmentStatus.cancelled) continue;
            existingAppointments.add(ap);
          }
        } catch (_) {}
      }

      // Conflict check: new appointment interval
      final newStartUtc = scheduledAtUtc.toUtc();
      final newEndUtc = newStartUtc.add(Duration(minutes: durationMinutes));

      bool hasConflict = false;
      for (final ex in existingAppointments) {
        try {
          final exStart = ex.scheduledAtUtc.toUtc();
          final exEnd = exStart.add(Duration(minutes: ex.durationMinutes ?? 0));
          if (newStartUtc.isBefore(exEnd) && exStart.isBefore(newEndUtc)) {
            hasConflict = true;
            break;
          }
        } catch (_) {}
      }

      if (hasConflict) {
        emit(state.copyWith(
          status: SpecialistSessionsStatus.failure,
          errorMessage:
              'الوقت يتعارض مع جلسة أخرى للأخصائي، يرجى اختيار موعد مختلف.',
        ));
        return;
      }

      emit(state.copyWith(status: SpecialistSessionsStatus.creatingSession));

      final newAppointment = await specialistRepository.createAppointment(
        childId: effectiveChildId,
        scheduledAtUtc: scheduledAtUtc,
        durationMinutes: durationMinutes,
        notes: notes,
      );

      // Add the new appointment to the list
      final updatedSessions = [newAppointment, ...state.sessions];

      emit(state.copyWith(
        status: SpecialistSessionsStatus.sessionCreated,
        sessions: updatedSessions,
        clearError: true,
      ));
    } on ApiError catch (e) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SpecialistSessionsStatus.failure,
        errorMessage: 'Failed to create session: ${e.toString()}',
      ));
    }
  }

  /// Refresh sessions
  Future<void> refreshSessions() async {
    if (state.selectedChildId != null && state.selectedChildId!.isNotEmpty) {
      await loadSessionsForChild();
    } else {
      await loadSchedule();
    }
  }

  /// Clear error message
  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}

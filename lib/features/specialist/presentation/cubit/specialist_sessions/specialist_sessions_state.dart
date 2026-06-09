import 'package:equatable/equatable.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';

enum SpecialistSessionsStatus {
  initial,
  loadingChildren,
  childrenLoaded,
  loadingSessions,
  sessionsLoaded,
  loadingMoreSessions,
  creatingSession,
  sessionCreated,
  failure,
}

class SpecialistSessionsState extends Equatable {
  final SpecialistSessionsStatus status;
  final List<Child> children;
  final String? selectedChildId;
  final List<Appointment> sessions;
  final int pageNumber;
  final bool hasMoreSessions;
  final bool isLoadingMore;
  final String? errorMessage;

  const SpecialistSessionsState({
    this.status = SpecialistSessionsStatus.initial,
    this.children = const [],
    this.selectedChildId,
    this.sessions = const [],
    this.pageNumber = 1,
    this.hasMoreSessions = true,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  Child? get selectedChild {
    if (selectedChildId == null) return null;
    try {
      return children.firstWhere((child) => child.id == selectedChildId);
    } catch (e) {
      return null;
    }
  }

  bool get isLoading =>
      status == SpecialistSessionsStatus.loadingChildren ||
      status == SpecialistSessionsStatus.loadingSessions ||
      status == SpecialistSessionsStatus.creatingSession;

  bool get isInitial => status == SpecialistSessionsStatus.initial;

  bool get hasError => status == SpecialistSessionsStatus.failure;

  SpecialistSessionsState copyWith({
    SpecialistSessionsStatus? status,
    List<Child>? children,
    String? selectedChildId,
    List<Appointment>? sessions,
    int? pageNumber,
    bool? hasMoreSessions,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
    bool clearSelectedChild = false,
    bool appendSessions = false,
  }) {
    return SpecialistSessionsState(
      status: status ?? this.status,
      children: children ?? this.children,
      selectedChildId:
          clearSelectedChild ? null : (selectedChildId ?? this.selectedChildId),
      sessions: appendSessions
          ? [...this.sessions, ...(sessions ?? [])]
          : (sessions ?? this.sessions),
      pageNumber: pageNumber ?? this.pageNumber,
      hasMoreSessions: hasMoreSessions ?? this.hasMoreSessions,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        children,
        selectedChildId,
        sessions,
        pageNumber,
        hasMoreSessions,
        isLoadingMore,
        errorMessage,
      ];
}

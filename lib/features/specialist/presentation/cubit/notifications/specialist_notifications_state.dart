import 'package:equatable/equatable.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';

enum SpecialistNotificationsStatus {
  initial,
  loading,
  loaded,
  failure,
}

class SpecialistNotificationsState extends Equatable {
  final SpecialistNotificationsStatus status;
  final List<SpecialistNotificationItem> notifications;
  final String? errorMessage;

  const SpecialistNotificationsState({
    this.status = SpecialistNotificationsStatus.initial,
    this.notifications = const [],
    this.errorMessage,
  });

  bool get isLoading => status == SpecialistNotificationsStatus.loading;
  bool get isLoaded => status == SpecialistNotificationsStatus.loaded;
  bool get hasError => status == SpecialistNotificationsStatus.failure;

  SpecialistNotificationsState copyWith({
    SpecialistNotificationsStatus? status,
    List<SpecialistNotificationItem>? notifications,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SpecialistNotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, notifications, errorMessage];
}

import 'package:equatable/equatable.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';

enum SpecialistDashboardStatus {
  initial,
  loading,
  loaded,
  failure,
}

class SpecialistDashboardState extends Equatable {
  final SpecialistDashboardStatus status;
  final DashboardBundle data;
  final String? errorMessage;

  const SpecialistDashboardState({
    this.status = SpecialistDashboardStatus.initial,
    this.data = const DashboardBundle(
      specialistName: '',
      latestChildren: [],
      todayAppointments: [],
    ),
    this.errorMessage,
  });

  bool get isLoading => status == SpecialistDashboardStatus.loading;
  bool get isLoaded => status == SpecialistDashboardStatus.loaded;
  bool get hasError => status == SpecialistDashboardStatus.failure;

  SpecialistDashboardState copyWith({
    SpecialistDashboardStatus? status,
    DashboardBundle? data,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SpecialistDashboardState(
      status: status ?? this.status,
      data: data ?? this.data,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, data, errorMessage];
}

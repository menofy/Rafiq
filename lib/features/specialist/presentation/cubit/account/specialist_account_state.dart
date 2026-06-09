import 'package:equatable/equatable.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';

enum SpecialistAccountStatus {
  initial,
  loading,
  loaded,
  failure,
}

class SpecialistAccountState extends Equatable {
  final SpecialistAccountStatus status;
  final AccountMetrics metrics;
  final String? errorMessage;

  const SpecialistAccountState({
    this.status = SpecialistAccountStatus.initial,
    this.metrics = const AccountMetrics(),
    this.errorMessage,
  });

  bool get isLoading => status == SpecialistAccountStatus.loading;
  bool get isLoaded => status == SpecialistAccountStatus.loaded;
  bool get hasError => status == SpecialistAccountStatus.failure;

  SpecialistAccountState copyWith({
    SpecialistAccountStatus? status,
    AccountMetrics? metrics,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SpecialistAccountState(
      status: status ?? this.status,
      metrics: metrics ?? this.metrics,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, metrics, errorMessage];
}

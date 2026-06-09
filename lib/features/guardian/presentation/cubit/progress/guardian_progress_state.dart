import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/reports/progress_report.dart';

sealed class GuardianProgressState {}

class GuardianProgressInitial extends GuardianProgressState {}

class GuardianProgressLoading extends GuardianProgressState {}

class GuardianProgressLoaded extends GuardianProgressState {
  final List<Child> children;
  final List<ProgressReport> reports;
  final String? selectedChildId;

  GuardianProgressLoaded({
    required this.children,
    required this.reports,
    this.selectedChildId,
  });

  GuardianProgressLoaded copyWith({
    List<Child>? children,
    List<ProgressReport>? reports,
    String? selectedChildId,
    bool clearSelectedChild = false,
  }) {
    return GuardianProgressLoaded(
      children: children ?? this.children,
      reports: reports ?? this.reports,
      selectedChildId:
          clearSelectedChild ? null : selectedChildId ?? this.selectedChildId,
    );
  }
}

class GuardianProgressError extends GuardianProgressState {}

import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/features/guardian/data/helpers/guardian_scope_resolver.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_assigned_exercise.dart';

sealed class GuardianHomeState {}

class GuardianHomeInitial extends GuardianHomeState {}

class GuardianHomeLoading extends GuardianHomeState {}

class GuardianHomeLoaded extends GuardianHomeState {
  final List<Child> children;
  final List<Appointment> appointments;
  final List<GuardianAssignedExercise> exercises;
  final GuardianSpecialistDirectory directory;
  final String? selectedChildId;

  GuardianHomeLoaded({
    required this.children,
    required this.appointments,
    required this.exercises,
    required this.directory,
    this.selectedChildId,
  });

  GuardianHomeLoaded copyWith({
    List<Child>? children,
    List<Appointment>? appointments,
    List<GuardianAssignedExercise>? exercises,
    GuardianSpecialistDirectory? directory,
    String? selectedChildId,
    bool clearSelectedChild = false,
  }) {
    return GuardianHomeLoaded(
      children: children ?? this.children,
      appointments: appointments ?? this.appointments,
      exercises: exercises ?? this.exercises,
      directory: directory ?? this.directory,
      selectedChildId:
          clearSelectedChild ? null : selectedChildId ?? this.selectedChildId,
    );
  }
}

class GuardianHomeError extends GuardianHomeState {}

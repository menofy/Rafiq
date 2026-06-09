import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/features/guardian/data/helpers/guardian_scope_resolver.dart';

sealed class GuardianAppointmentsState {}

class GuardianAppointmentsInitial extends GuardianAppointmentsState {}

class GuardianAppointmentsLoading extends GuardianAppointmentsState {}

class GuardianAppointmentsLoaded extends GuardianAppointmentsState {
  final List<Child> children;
  final List<Appointment> appointments;
  final GuardianSpecialistDirectory directory;

  GuardianAppointmentsLoaded({
    required this.children,
    required this.appointments,
    required this.directory,
  });
}

class GuardianAppointmentsError extends GuardianAppointmentsState {}

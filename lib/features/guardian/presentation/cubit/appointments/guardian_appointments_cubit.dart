import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/features/guardian/domain/repositories/guardian_repository.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/appointments/guardian_appointments_state.dart';

class GuardianAppointmentsCubit extends Cubit<GuardianAppointmentsState> {
  final GuardianRepository _repository;

  GuardianAppointmentsCubit({required GuardianRepository repository})
      : _repository = repository,
        super(GuardianAppointmentsInitial());

  Future<void> loadData() async {
    emit(GuardianAppointmentsLoading());
    try {
      final children = await _repository.getChildren();
      final appointments = await _repository.getAppointments(children);
      final directory = await _repository.getSpecialistDirectory(children);

      emit(GuardianAppointmentsLoaded(
        children: children,
        appointments: appointments,
        directory: directory,
      ));
    } catch (e, stackTrace) {
      debugPrint('❌ خطأ في GuardianAppointmentsCubit.loadData(): $e');
      debugPrint('📋 Stack trace: $stackTrace');
      emit(GuardianAppointmentsError());
    }
  }
}

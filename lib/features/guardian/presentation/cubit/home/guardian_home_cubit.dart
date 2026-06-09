import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/features/guardian/domain/repositories/guardian_repository.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/home/guardian_home_state.dart';

class GuardianHomeCubit extends Cubit<GuardianHomeState> {
  final GuardianRepository _repository;

  GuardianHomeCubit({required GuardianRepository repository})
      : _repository = repository,
        super(GuardianHomeInitial());

  Future<void> loadData() async {
    emit(GuardianHomeLoading());
    try {
      print('📱 GuardianHomeCubit.loadData() - بدء تحميل البيانات...');

      final children = await _repository.getChildren();
      print('✅ تم تحميل الأطفال: ${children.length}');

      final appointments = await _repository.getAppointments(children);
      print('✅ تم تحميل المواعيد: ${appointments.length}');

      final exercises = await _repository.getAssignedExercises(children);
      print('✅ تم تحميل التمارين: ${exercises.length}');

      final directory = await _repository.getSpecialistDirectory(children);
      print('✅ تم تحميل دليل الأخصائيين');

      final selectedChildId = children.length == 1 ? children.first.id : null;

      emit(GuardianHomeLoaded(
        children: children,
        appointments: appointments,
        exercises: exercises,
        directory: directory,
        selectedChildId: selectedChildId,
      ));

      print('✅ GuardianHomeCubit - تم الانتهاء من تحميل البيانات بنجاح');
    } catch (e, stackTrace) {
      print('❌ خطأ في GuardianHomeCubit.loadData(): $e');
      print('📋 Stack trace: $stackTrace');
      emit(GuardianHomeError());
    }
  }

  void selectChild(String? childId) {
    final current = state;
    if (current is! GuardianHomeLoaded) return;

    emit(current.copyWith(
      selectedChildId: childId,
      clearSelectedChild: childId == null,
    ));
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/features/specialist/domain/repositories/specialist_repository.dart';
import 'specialist_dashboard_state.dart';

class SpecialistDashboardCubit extends Cubit<SpecialistDashboardState> {
  final SpecialistRepository _specialistRepository;

  SpecialistDashboardCubit({
    required SpecialistRepository specialistRepository,
  })  : _specialistRepository = specialistRepository,
        super(const SpecialistDashboardState());

  Future<void> loadDashboard() async {
    try {
      if (isClosed) return;
      emit(state.copyWith(status: SpecialistDashboardStatus.loading));

      final data = await _specialistRepository.getDashboardData();

      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistDashboardStatus.loaded,
        data: data,
        clearError: true,
      ));
    } on ApiError catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistDashboardStatus.failure,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistDashboardStatus.failure,
        errorMessage: 'تعذر تحميل لوحة الأخصائي: ${e.toString()}',
      ));
    }
  }

  Future<void> refreshDashboard() async {
    await loadDashboard();
  }
}

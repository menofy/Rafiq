import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/features/specialist/domain/repositories/specialist_repository.dart';
import 'specialist_account_state.dart';

class SpecialistAccountCubit extends Cubit<SpecialistAccountState> {
  final SpecialistRepository _specialistRepository;

  SpecialistAccountCubit({
    required SpecialistRepository specialistRepository,
  })  : _specialistRepository = specialistRepository,
        super(const SpecialistAccountState());

  Future<void> loadAccountStatistics() async {
    try {
      if (isClosed) return;
      emit(state.copyWith(status: SpecialistAccountStatus.loading));

      final metrics = await _specialistRepository.getAccountStatistics();

      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistAccountStatus.loaded,
        metrics: metrics,
        clearError: true,
      ));
    } on ApiError catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistAccountStatus.failure,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistAccountStatus.failure,
        errorMessage: 'تعذر تحميل إحصائيات الحساب: ${e.toString()}',
      ));
    }
  }
}

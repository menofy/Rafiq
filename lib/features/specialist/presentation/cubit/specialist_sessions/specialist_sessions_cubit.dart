import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/services/auth_service.dart';
import 'package:rafiq_app/features/specialist/domain/repositories/specialist_repository.dart';
import 'specialist_sessions_state.dart';
import 'specialist_sessions_helpers.dart';
import 'specialist_sessions_actions.dart';
import 'specialist_sessions_pagination.dart';
import 'specialist_sessions_realtime.dart';

class SpecialistSessionsCubit extends Cubit<SpecialistSessionsState>
    with
        SpecialistSessionsHelpers,
        SpecialistSessionsActions,
        SpecialistSessionsPagination,
        SpecialistSessionsRealtime {
  @override
  final SpecialistRepository specialistRepository;
  
  @override
  final AuthService authService;

  @override
  SpecialistSessionsHelpers get helpers => this;

  @override
  final int pageSize = 20;

  SpecialistSessionsCubit({
    required this.specialistRepository,
    required this.authService,
  }) : super(const SpecialistSessionsState()) {
    listenToRealTimeUpdates();
  }

  @override
  Future<void> close() {
    cancelRealTimeSubscription();
    return super.close();
  }
}

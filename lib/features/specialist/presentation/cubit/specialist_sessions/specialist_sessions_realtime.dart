import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/cubit/realtime/realtime_events_cubit.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'specialist_sessions_state.dart';

mixin SpecialistSessionsRealtime on Cubit<SpecialistSessionsState> {
  StreamSubscription? realTimeSubscription;
  bool _isRefreshing = false;

  /// Refresh sessions method to be implemented by other mixin/class
  Future<void> refreshSessions();

  /// Listen to real-time updates and auto-refresh sessions
  void listenToRealTimeUpdates() {
    try {
      final realTimeEvents = sl<RealTimeEventsCubit>();
      realTimeSubscription = realTimeEvents.stream.listen((realTimeState) async {
        if (_isRefreshing) return;

        // Check if there's an appointment update and we have a selected child or active sessions
        if ((state.selectedChildId != null && state.selectedChildId!.isNotEmpty) || state.sessions.isNotEmpty) {
          if (realTimeState.messageUpdated || realTimeState.sessionUpdated) {
            _isRefreshing = true;
            try {
              // Auto-refresh sessions when real-time event is received
              await refreshSessions();
            } finally {
              // Add a 2-second throttle delay
              await Future.delayed(const Duration(seconds: 2));
              _isRefreshing = false;
            }
          }
        }
      });
    } catch (_) {
      // RealTimeEventsCubit might not be registered, silently skip
    }
  }

  void cancelRealTimeSubscription() {
    realTimeSubscription?.cancel();
  }
}

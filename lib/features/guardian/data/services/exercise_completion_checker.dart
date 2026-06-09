import 'package:flutter/foundation.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/services/sessions_service.dart';

class ExerciseCompletionChecker {
  final SessionsService _sessionsService;

  ExerciseCompletionChecker({required SessionsService sessionsService})
      : _sessionsService = sessionsService;

  /// Get all exercise IDs that were completed today for a child.
  /// Completed = session with status == analyzed && createdAtUtc is today.
  Future<Set<String>> getCompletedExerciseIdsToday({
    required String childId,
  }) async {
    try {
      final result = await _sessionsService.getSessionsByChild(
        childId: childId,
        pageSize: 100,
      );

      final now = DateTime.now();
      final todayLocal = DateTime(now.year, now.month, now.day);
      final completedIds = <String>{};

      for (final session in result.items) {
        if (session.status != SessionStatus.analyzed) continue;

        final sessionLocal = session.createdAtUtc.toLocal();
        final sessionDay = DateTime(
          sessionLocal.year,
          sessionLocal.month,
          sessionLocal.day,
        );

        if (sessionDay == todayLocal) {
          completedIds.add(session.exerciseId);
        }
      }

      debugPrint(
          'COMPLETION_CHECK => ${completedIds.length} completed today');

      return completedIds;
    } catch (e) {
      debugPrint('COMPLETION_CHECK_ERROR => $e');
      return {};
    }
  }
}

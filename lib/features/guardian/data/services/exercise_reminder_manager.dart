import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rafiq_app/features/guardian/data/services/exercise_completion_checker.dart';
import 'package:rafiq_app/features/guardian/data/services/notification_service.dart';

class ExerciseReminderInfo {
  final String exerciseId;
  final String exerciseName;

  const ExerciseReminderInfo({
    required this.exerciseId,
    required this.exerciseName,
  });
}

class ExerciseReminderManager {
  final NotificationService _notificationService;
  final ExerciseCompletionChecker _completionChecker;

  static const int _slotsPerExercise = 3;
  static const String _keyPrefix = 'reminder_scheduled_';
  static const int _notificationIdMask = 0x7FFFFFFF;

  final Random _random = Random();

  ExerciseReminderManager({
    required NotificationService notificationService,
    required ExerciseCompletionChecker completionChecker,
  })  : _notificationService = notificationService,
        _completionChecker = completionChecker;

  String _reminderIdentity(String childId, String exerciseId) =>
      '$childId:$exerciseId';

  int _stableHash(String value) {
    var hash = 0;
    for (final codeUnit in value.codeUnits) {
      hash = ((hash * 31) + codeUnit) & _notificationIdMask;
    }
    return hash == 0 ? 1 : hash;
  }

  int _notificationId(String childId, String exerciseId, int slot) {
    final baseId = _stableHash(_reminderIdentity(childId, exerciseId));
    return (baseId * 10 + slot) & _notificationIdMask;
  }

  // ─── Per-exercise dedup helpers ───────────────────────────────

  String _exerciseKey(String childId, String exerciseId) =>
      '$_keyPrefix${_reminderIdentity(childId, exerciseId)}';

  Future<bool> _isScheduledToday(
    String childId,
    String exerciseId,
    SharedPreferences prefs,
  ) async {
    final stored = prefs.getString(_exerciseKey(childId, exerciseId)) ?? '';
    return stored == _todayString();
  }

  Future<void> _markScheduledToday(
    String childId,
    String exerciseId,
    SharedPreferences prefs,
  ) async {
    await prefs.setString(_exerciseKey(childId, exerciseId), _todayString());
  }

  Future<void> _clearScheduledMark(
    String childId,
    String exerciseId,
    SharedPreferences prefs,
  ) async {
    await prefs.remove(_exerciseKey(childId, exerciseId));
  }

  // ─── Main scheduling entry point ─────────────────────────────

  /// Schedule reminders for all incomplete exercises.
  /// Per-exercise dedup: skips exercises already scheduled today.
  /// Safe to call multiple times (app restart, tab reload, etc.).
  Future<void> scheduleRemindersForExercises({
    required String childId,
    required List<ExerciseReminderInfo> exercises,
  }) async {
    if (exercises.isEmpty) return;

    if (!_notificationService.hasPermission) {
      debugPrint('REMINDER_SKIP => no notification permission');
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();

      final completedIds =
          await _completionChecker.getCompletedExerciseIdsToday(
        childId: childId,
      );

      debugPrint(
          'REMINDER_EVAL => total=${exercises.length} completed=${completedIds.length}');

      int scheduledCount = 0;

      for (final exercise in exercises) {
        if (completedIds.contains(exercise.exerciseId)) {
          debugPrint(
              'REMINDER_SKIP_COMPLETED => ${exercise.exerciseName}');
          continue;
        }

        if (await _isScheduledToday(childId, exercise.exerciseId, prefs)) {
          debugPrint(
              'REMINDER_SKIP_ALREADY => ${exercise.exerciseName}');
          continue;
        }

        final times = _generateDistributedTimes();

        for (var slot = 0; slot < times.length; slot++) {
          final notifId = _notificationId(childId, exercise.exerciseId, slot);

          await _notificationService.scheduleNotification(
            id: notifId,
            title: _randomTitle(),
            body:
                'لم تكمل تمرين "${exercise.exerciseName}" اليوم. ابدأ الآن! 💪',
            scheduledTime: times[slot],
            payload: 'exercise:$childId:${exercise.exerciseId}',
          );
        }

        await _markScheduledToday(childId, exercise.exerciseId, prefs);
        scheduledCount++;

        debugPrint(
            'REMINDER_SCHEDULED => ${exercise.exerciseName} (${times.length} slots)');
      }

      debugPrint(
          'REMINDER_DONE => $scheduledCount exercises scheduled');
    } catch (e) {
      debugPrint('REMINDER_ERROR => $e');
    }
  }

  // ─── Cancel for a specific exercise ──────────────────────────

  /// Cancel all 3 notification slots for a specific exercise.
  /// Called when a session is analyzed (exercise completed).
  Future<void> cancelRemindersForExercise({
    required String childId,
    required String exerciseId,
  }) async {
    for (var slot = 0; slot < _slotsPerExercise; slot++) {
      await _notificationService.cancelNotification(
        _notificationId(childId, exerciseId, slot),
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await _clearScheduledMark(childId, exerciseId, prefs);

    debugPrint('REMINDER_CANCELLED => childId=$childId exerciseId=$exerciseId');
  }

  // ─── Time generation ─────────────────────────────────────────

  /// Generate 3 random times distributed across morning, afternoon, evening.
  /// Filters out past times automatically.
  List<DateTime> _generateDistributedTimes() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final times = <DateTime>[];

    times.add(_randomTimeInRange(today, 10, 12));
    times.add(_randomTimeInRange(today, 14, 17));
    times.add(_randomTimeInRange(today, 19, 22));

    return times.where((t) => t.isAfter(now)).toList();
  }

  DateTime _randomTimeInRange(DateTime today, int minHour, int maxHour) {
    final hour = minHour + _random.nextInt(maxHour - minHour);
    final minute = _random.nextInt(60);
    return DateTime(today.year, today.month, today.day, hour, minute);
  }

  String _randomTitle() {
    const titles = [
      'حان وقت التمرين 💪',
      'لا تنسَ تمرين طفلك 🏋️',
      'تذكير بالتمرين العلاجي 🔔',
      'وقت التمرين! ⏰',
      'هيا نبدأ التمرين 🌟',
    ];
    return titles[_random.nextInt(titles.length)];
  }

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}

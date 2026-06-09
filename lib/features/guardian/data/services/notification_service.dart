import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
void _onBackgroundNotificationTap(NotificationResponse response) {
  // Required top-level function for background notification handling.
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _permissionGranted = false;

  bool get isInitialized => _initialized;
  bool get hasPermission => _permissionGranted;

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Cairo'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        debugPrint('NOTIFICATION_TAPPED => ${response.payload}');
      },
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationTap,
    );

    _initialized = true;
    debugPrint('NOTIFICATION_SERVICE_INIT => OK');
  }

  Future<bool> requestPermissions() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission();
      _permissionGranted = granted ?? false;
      debugPrint('NOTIFICATION_PERMISSION => $_permissionGranted');
      return _permissionGranted;
    }

    _permissionGranted = true;
    return true;
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    if (!_initialized) await init();

    if (!_permissionGranted) {
      debugPrint('NOTIFICATION_SKIP => permission denied');
      return;
    }

    final now = DateTime.now();
    if (scheduledTime.isBefore(now)) {
      debugPrint('NOTIFICATION_SKIP_PAST => $scheduledTime');
      return;
    }

    final tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'exercise_reminders',
      'تذكيرات التمارين',
      channelDescription: 'تذكيرات لأداء التمارين العلاجية',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzScheduledTime,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );

    debugPrint('NOTIFICATION_SCHEDULED => #$id at $scheduledTime');
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
    debugPrint('NOTIFICATION_CANCELLED => #$id');
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return _plugin.pendingNotificationRequests();
  }
}

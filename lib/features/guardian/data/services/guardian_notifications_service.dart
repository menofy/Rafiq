import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/services/appointments_service.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/services/medical_reports_service.dart';
import 'package:rafiq_app/core/services/messages_service.dart';
import 'package:rafiq_app/core/services/progress_reports_service.dart';

class GuardianNotificationData {
  final String title;
  final String subtitle;
  final DateTime date;
  final bool unread;
  final GuardianNotificationType type;

  GuardianNotificationData({
    required this.title,
    required this.subtitle,
    required this.date,
    required this.type,
    this.unread = false,
  });
}

enum GuardianNotificationType {
  message,
  appointment,
  medicalReport,
  progressReport,
}

class GuardianNotificationsService {
  final ChildrenService _childrenService = ChildrenService();
  final MessagesService _messagesService = MessagesService();
  final AppointmentsService _appointmentsService = AppointmentsService();
  final MedicalReportsService _medicalReportsService = MedicalReportsService();
  final ProgressReportsService _progressReportsService =
      ProgressReportsService();

  Future<List<GuardianNotificationData>> loadNotifications({
    required String currentUserId,
  }) async {
    final List<GuardianNotificationData> notifications = [];

    final childrenResult = await _childrenService.getChildren();

    final myChildren = childrenResult.items
        .where((child) => child.parentProfileId == currentUserId)
        .toList();

    for (final child in myChildren) {
      await _collectMessages(child, currentUserId, notifications);
      await _collectAppointments(child, notifications);
      await _collectMedicalReports(child, notifications);
      await _collectProgressReports(child, notifications);
    }

    notifications.sort((a, b) => b.date.compareTo(a.date));

    return notifications;
  }

  Future<void> _collectMessages(
    Child child,
    String currentUserId,
    List<GuardianNotificationData> notifications,
  ) async {
    try {
      final result =
          await _messagesService.getMessagesByChild(childId: child.id);

      for (final msg in result.items) {
        notifications.add(
          GuardianNotificationData(
            title: 'رسالة جديدة بخصوص ${child.fullName}',
            subtitle: msg.content,
            date: msg.sentAtUtc,
            unread: !msg.isRead && msg.senderUserId != currentUserId,
            type: GuardianNotificationType.message,
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _collectAppointments(
    Child child,
    List<GuardianNotificationData> notifications,
  ) async {
    try {
      final result =
          await _appointmentsService.getAppointmentsByChild(childId: child.id);

      for (final item in result.items) {
        notifications.add(
          GuardianNotificationData(
            title: 'موعد جلسة قادم لـ ${child.fullName}',
            subtitle:
                '${item.scheduledAtUtc.day}/${item.scheduledAtUtc.month}/${item.scheduledAtUtc.year} - ${item.scheduledAtUtc.hour}:${item.scheduledAtUtc.minute.toString().padLeft(2, '0')}',
            date: item.scheduledAtUtc,
            type: GuardianNotificationType.appointment,
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _collectMedicalReports(
    Child child,
    List<GuardianNotificationData> notifications,
  ) async {
    try {
      final result = await _medicalReportsService.getMedicalReportsByChild(
          childId: child.id);

      for (final item in result.items) {
        notifications.add(
          GuardianNotificationData(
            title: 'تم إضافة تقرير طبي لـ ${child.fullName}',
            subtitle: item.notes?.isNotEmpty == true
                ? item.notes!
                : 'تقرير طبي جديد متاح للتحميل.',
            date: item.createdAtUtc,
            type: GuardianNotificationType.medicalReport,
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _collectProgressReports(
    Child child,
    List<GuardianNotificationData> notifications,
  ) async {
    try {
      final result = await _progressReportsService.getProgressReportsByChild(
          childId: child.id);

      for (final item in result.items) {
        notifications.add(
          GuardianNotificationData(
            title: 'تقرير تقدم جديد لـ ${child.fullName}',
            subtitle:
                'نسبة التحسن الحالية ${item.improvementPercentage.toStringAsFixed(0)}%',
            date: item.createdAtUtc,
            type: GuardianNotificationType.progressReport,
          ),
        );
      }
    } catch (_) {}
  }
}

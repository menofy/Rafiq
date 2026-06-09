import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/guardian/data/helpers/guardian_scope_resolver.dart';

class AppointmentHelper {
  static Color getAccent(Appointment appointment) {
    final timeline = GuardianScopeResolver.formatAppointmentTimeline(
      appointment.scheduledAtUtc,
    );

    if (timeline == 'جارية الآن') {
      return const Color(0xFF12B76A);
    }
    if (timeline == 'اليوم' || timeline.startsWith('خلال')) {
      return const Color(0xFFF59E0B);
    }
    return AppColor.primaryColor;
  }

  static IconData getIcon(Appointment appointment) {
    final timeline = GuardianScopeResolver.formatAppointmentTimeline(
      appointment.scheduledAtUtc,
    );

    if (timeline == 'جارية الآن') {
      return Icons.videocam_rounded;
    }
    if (timeline == 'اليوم' || timeline.startsWith('خلال')) {
      return Icons.notifications_active_rounded;
    }
    return Icons.calendar_today_rounded;
  }

  static Child? findChildById(String childId, List<Child> children) {
    for (final child in children) {
      if (child.id == childId) {
        return child;
      }
    }
    return null;
  }
}

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';

class AdminScheduleStatusHelper {
  static Color colorFor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.completed:
        return const Color(0xFF12B76A);
      case AppointmentStatus.cancelled:
        return AppColor.error;
      case AppointmentStatus.rescheduled:
        return const Color(0xFFF59E0B);
      case AppointmentStatus.missed:
        return const Color(0xFF475467);
      case AppointmentStatus.scheduled:
        return AppColor.primaryColor;
    }
  }
}

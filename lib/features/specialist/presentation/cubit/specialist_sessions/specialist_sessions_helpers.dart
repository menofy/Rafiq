import 'package:rafiq_app/core/api/api_error.dart';

mixin SpecialistSessionsHelpers {
  String mapErrorToString(dynamic error, String fallbackMessage) {
    if (error is ApiError) {
      return error.getDisplayMessage();
    }
    return '$fallbackMessage: ${error.toString()}';
  }

  bool isValidSessionData({
    required String? childId,
    required DateTime? scheduledAtUtc,
    required int durationMinutes,
  }) {
    if (childId == null || childId.trim().isEmpty) return false;
    if (scheduledAtUtc == null) return false;
    if (durationMinutes <= 0) return false;
    return true;
  }
}

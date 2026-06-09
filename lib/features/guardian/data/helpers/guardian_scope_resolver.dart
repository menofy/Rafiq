import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/services/admin_service.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/services/specialist_profile_service.dart';

class GuardianSpecialistDirectory {
  const GuardianSpecialistDirectory({
    required this.byUserId,
    required this.byProfileId,
  });

  final Map<String, SpecialistListItem> byUserId;
  final Map<String, SpecialistListItem> byProfileId;

  SpecialistListItem? resolveForAppointment({
    required Appointment appointment,
    Child? child,
  }) {
    final specialistUserId = appointment.specialistUserId.trim();
    if (specialistUserId.isNotEmpty && byUserId.containsKey(specialistUserId)) {
      return byUserId[specialistUserId];
    }

    final specialistProfileId = child?.specialistProfileId?.trim() ?? '';
    if (specialistProfileId.isNotEmpty &&
        byProfileId.containsKey(specialistProfileId)) {
      return byProfileId[specialistProfileId];
    }

    return null;
  }
}

class GuardianScopeResolver {
  const GuardianScopeResolver._();

  static Future<List<Child>> loadGuardianChildren({
    required ChildrenService childrenService,
    required AuthStorage authStorage,
  }) async {
    final childrenPage = await childrenService.getChildren(pageSize: 100);
    final storedParentProfileId =
        authStorage.getParentProfileId()?.trim() ?? '';

    if (storedParentProfileId.isNotEmpty) {
      return childrenPage.items
          .where(
              (child) => child.parentProfileId.trim() == storedParentProfileId)
          .toList(growable: false);
    }

    final inferredParentProfileIds = childrenPage.items
        .map((child) => child.parentProfileId.trim())
        .where((id) => id.isNotEmpty)
        .toSet();

    if (inferredParentProfileIds.length == 1) {
      final inferredParentProfileId = inferredParentProfileIds.first;
      await authStorage.saveParentProfileId(inferredParentProfileId);
      return childrenPage.items
          .where((child) =>
              child.parentProfileId.trim() == inferredParentProfileId)
          .toList(growable: false);
    }

    return const <Child>[];
  }

  static Future<GuardianSpecialistDirectory> loadSpecialistDirectory({
    required AdminService adminService,
    required SpecialistProfileService specialistProfileService,
    required List<Child> children,
  }) async {
    final byUserId = <String, SpecialistListItem>{};
    final byProfileId = <String, SpecialistListItem>{};

    try {
      final specialistsPage = await adminService.getSpecialists(
        pageNumber: 1,
        pageSize: 200,
        isActive: true,
      );

      for (final specialist in specialistsPage.items) {
        final userId = specialist.userId.trim();
        final profileId = specialist.specialistProfileId.trim();

        if (userId.isNotEmpty) {
          byUserId[userId] = specialist;
        }
        if (profileId.isNotEmpty) {
          byProfileId[profileId] = specialist;
        }
      }
    } catch (_) {}

    final missingProfileIds = children
        .map((child) => child.specialistProfileId?.trim() ?? '')
        .where((id) => id.isNotEmpty && !byProfileId.containsKey(id))
        .toSet();

    for (final profileId in missingProfileIds) {
      try {
        final specialist =
            await specialistProfileService.getSpecialistByProfileId(
          specialistProfileId: profileId,
        );
        final userId = specialist.userId.trim();

        byProfileId[profileId] = specialist;
        if (userId.isNotEmpty) {
          byUserId[userId] = specialist;
        }
      } catch (_) {}
    }

    return GuardianSpecialistDirectory(
      byUserId: byUserId,
      byProfileId: byProfileId,
    );
  }

  static bool isUpcomingOrOngoingAppointment(
    Appointment appointment, {
    DateTime? now,
  }) {
    if (!appointment.status.isActive) {
      return false;
    }

    final reference = now ?? DateTime.now();
    final localStart = appointment.scheduledAtUtc.toLocal();
    final durationMinutes =
        appointment.durationMinutes > 0 ? appointment.durationMinutes : 45;
    final localEnd = localStart.add(Duration(minutes: durationMinutes));

    return localEnd.isAfter(reference);
  }

  static String formatAppointmentDate(DateTime scheduledAtUtc) {
    final local = scheduledAtUtc.toLocal();
    return '${local.day}/${local.month}/${local.year}';
  }

  static String formatAppointmentTime12(DateTime scheduledAtUtc) {
    final local = scheduledAtUtc.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'م' : 'ص';
    return '$hour:$minute $period';
  }

  static String formatAppointmentTimeline(
    DateTime scheduledAtUtc, {
    DateTime? now,
  }) {
    final local = scheduledAtUtc.toLocal();
    final reference = now ?? DateTime.now();
    final localDate = DateTime(local.year, local.month, local.day);
    final referenceDate =
        DateTime(reference.year, reference.month, reference.day);
    final dayDifference = localDate.difference(referenceDate).inDays;

    if (dayDifference == 0) {
      final minutesDifference = local.difference(reference).inMinutes;
      if (minutesDifference <= 0) {
        return 'جارية الآن';
      }
      if (minutesDifference < 60) {
        return 'خلال $minutesDifference دقيقة';
      }
      return 'اليوم';
    }

    if (dayDifference == 1) {
      return 'غدًا';
    }

    if (dayDifference == 2) {
      return 'بعد غد';
    }

    if (dayDifference > 2 && dayDifference < 7) {
      return 'بعد $dayDifference أيام';
    }

    return '${local.day}/${local.month}';
  }
}

import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_appointment_item.dart';
import 'package:rafiq_app/features/guardian/data/helpers/guardian_scope_resolver.dart';
import 'package:rafiq_app/features/guardian/presentation/utils/appointment_helper.dart';

class AppointmentItemMapper {
  static GuardianAppointmentItem map(
    Appointment appointment,
    List<Child> children,
    GuardianSpecialistDirectory directory,
  ) {
    Child? findChildById(List<Child> children, String childId) {
      for (final child in children) {
        if (child.id == childId) {
          return child;
        }
      }
      return null;
    }

    final matchedChild = findChildById(children, appointment.childId);
    final specialist = directory.resolveForAppointment(
      appointment: appointment,
      child: matchedChild,
    );
    final specialistName = specialist?.fullName.trim() ?? '';
    final specialistRole = specialist?.specialization?.trim() ?? '';
    final rawNotes = appointment.notes?.trim() ?? '';

    return GuardianAppointmentItem(
      name: matchedChild?.fullName ?? 'طفلي',
      subtitle:
          specialistRole.isNotEmpty ? specialistRole : 'جلسة متابعة علاجية',
      date: GuardianScopeResolver.formatAppointmentDate(
        appointment.scheduledAtUtc,
      ),
      time: GuardianScopeResolver.formatAppointmentTime12(
        appointment.scheduledAtUtc,
      ),
      mode: specialistRole.isNotEmpty ? specialistRole : 'جلسة علاجية',
      modeColor: AppColor.primaryColor,
      accent: AppointmentHelper.getAccent(appointment),
      icon: AppointmentHelper.getIcon(appointment),
      status: appointment.status.displayName,
      specialistName:
          specialistName.isNotEmpty ? specialistName : 'الأخصائي المتابع',
      specialistRole: specialistRole.isNotEmpty ? specialistRole : null,
      note: rawNotes.isNotEmpty ? rawNotes : null,
      timelineLabel: GuardianScopeResolver.formatAppointmentTimeline(
        appointment.scheduledAtUtc,
      ),
    );
  }
}

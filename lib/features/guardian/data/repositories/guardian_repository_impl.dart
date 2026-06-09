import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/models/exercises/exercise.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/models/reports/progress_report.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/core/services/admin_service.dart';
import 'package:rafiq_app/core/services/appointments_service.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/services/exercises_service.dart';
import 'package:rafiq_app/core/services/medical_reports_service.dart';
import 'package:rafiq_app/core/services/messages_service.dart';
import 'package:rafiq_app/core/services/progress_reports_service.dart';
import 'package:rafiq_app/core/services/specialist_profile_service.dart';
import 'package:rafiq_app/core/services/treatment_plans_service.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_assigned_exercise.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_chat_data.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_progress_data.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_reports_data.dart';
import 'package:rafiq_app/features/guardian/domain/repositories/guardian_repository.dart';
import 'package:rafiq_app/features/guardian/data/helpers/guardian_scope_resolver.dart';

class GuardianRepositoryImpl implements GuardianRepository {
  final ChildrenService childrenService;
  final AppointmentsService appointmentsService;
  final ExercisesService exercisesService;
  final MedicalReportsService medicalReportsService;
  final MessagesService messagesService;
  final ProgressReportsService progressReportsService;
  final TreatmentPlansService treatmentPlansService;
  final AdminService adminService;
  final SpecialistProfileService specialistProfileService;
  final AuthStorage authStorage;

  GuardianRepositoryImpl({
    required this.childrenService,
    required this.appointmentsService,
    required this.exercisesService,
    required this.medicalReportsService,
    required this.messagesService,
    required this.progressReportsService,
    required this.treatmentPlansService,
    required this.adminService,
    required this.specialistProfileService,
    required this.authStorage,
  });

  @override
  Future<List<Child>> getChildren() async {
    try {
      print('📱 GuardianRepositoryImpl.getChildren() - بدء جلب الأطفال...');
      final childrenPage = await childrenService.getChildren(pageSize: 100);
      print(
          '📱 GuardianRepositoryImpl.getChildren() - تم جلب ${childrenPage.items.length} أطفال من الخدمة.');

      final storedParentProfileId =
          authStorage.getParentProfileId()?.trim() ?? '';
      print(
          '📱 GuardianRepositoryImpl.getChildren() - parentProfileId المخزن: "$storedParentProfileId"');

      if (storedParentProfileId.isNotEmpty) {
        final filtered = childrenPage.items
            .where((child) =>
                child.parentProfileId.trim() == storedParentProfileId)
            .toList(growable: false);
        print(
            '📱 GuardianRepositoryImpl.getChildren() - تم العثور على ${filtered.length} أطفال يطابقون المعرف المخزن.');
        return filtered;
      }

      final inferredParentProfileIds = childrenPage.items
          .map((child) => child.parentProfileId.trim())
          .where((id) => id.isNotEmpty)
          .toSet();
      print(
          '📱 GuardianRepositoryImpl.getChildren() - parentProfileIds المستنتجة: $inferredParentProfileIds');

      if (inferredParentProfileIds.length == 1) {
        final inferredParentProfileId = inferredParentProfileIds.first;
        await authStorage.saveParentProfileId(inferredParentProfileId);
        print(
            '📱 GuardianRepositoryImpl.getChildren() - تم حفظ parentProfileId المستنتج: "$inferredParentProfileId"');
        final filtered = childrenPage.items
            .where((child) =>
                child.parentProfileId.trim() == inferredParentProfileId)
            .toList(growable: false);
        return filtered;
      }

      print(
          '⚠️ GuardianRepositoryImpl.getChildren() - لم يتم العثور على parentProfileId فريد. قائمة فارغة.');
      return const <Child>[];
    } catch (e, stackTrace) {
      print('❌ خطأ في GuardianRepositoryImpl.getChildren(): $e');
      print('📋 Stack trace: $stackTrace');
      rethrow;
    }
  }

  @override
  Future<List<Appointment>> getAppointments(List<Child> children) async {
    final allAppointments = <Appointment>[];
    for (final child in children) {
      try {
        print(
            '📱 GuardianRepositoryImpl.getAppointments() - جلب مواعيد الطفل: ${child.id} (${child.fullName})...');
        final page = await appointmentsService.getAppointmentsByChild(
          childId: child.id,
          pageSize: 200,
        );
        print(
            '✅ GuardianRepositoryImpl.getAppointments() - تم العثور على ${page.items.length} مواعيد للطفل: ${child.id}');
        allAppointments.addAll(page.items);
      } catch (e, stackTrace) {
        print('❌ خطأ في جلب مواعيد الطفل ${child.id}: $e');
        print('📋 Stack trace: $stackTrace');
      }
    }

    // Deduplicate by appointment ID
    final now = DateTime.now();
    final deduplicated = <String, Appointment>{};
    for (final appointment in allAppointments) {
      final appointmentId = appointment.id.trim();
      if (appointmentId.isNotEmpty) {
        deduplicated[appointmentId] = appointment;
      }
    }

    // Filter upcoming/ongoing + sort by date ascending
    return deduplicated.values
        .where((appointment) =>
            GuardianScopeResolver.isUpcomingOrOngoingAppointment(
              appointment,
              now: now,
            ))
        .toList(growable: false)
      ..sort((a, b) => a.scheduledAtUtc.compareTo(b.scheduledAtUtc));
  }

  @override
  Future<List<GuardianAssignedExercise>> getAssignedExercises(
    List<Child> children,
  ) async {
    // 1. BATCH LOAD — single API call
    final exercisesLibrary = await exercisesService.getExercises(
      pageNumber: 1,
      pageSize: 100,
    );
    final exercisesById = <String, Exercise>{
      for (final e in exercisesLibrary.items) e.id.trim(): e,
    };

    // 2. CHILD NAME LOOKUP — for sorting
    final childNamesById = <String, String>{
      for (final c in children) c.id: c.fullName,
    };

    final result = <GuardianAssignedExercise>[];
    final seenKeys = <String>{};

    for (final child in children) {
      try {
        final plansPage = await treatmentPlansService.getTreatmentPlansByChild(
          childId: child.id,
          pageSize: 50,
        );

        for (final plan in plansPage.items) {
          if (!plan.isActive) continue;

          for (final planExercise in plan.exercises) {
            // 3. DEDUPLICATION — exact key from page
            final dedupKey =
                '${child.id}:${plan.id}:${planExercise.exerciseId}';
            if (!seenKeys.add(dedupKey)) continue;

            // 4. FALLBACK MAPPING — match page exactly
            final matched = exercisesById[planExercise.exerciseId.trim()];

            final name = planExercise.exerciseName.isNotEmpty
                ? planExercise.exerciseName
                : matched?.name.trim() ?? '';

            result.add(GuardianAssignedExercise(
              childId: child.id,
              treatmentPlanExerciseId: planExercise.id,
              exerciseId: planExercise.exerciseId,
              name: name,
              exerciseType: matched?.exerciseType.trim() ?? '',
              description: matched?.description?.trim() ?? '',
              mediaId: matched?.mediaId,
              mediaUrl: matched?.mediaUrl,
              mediaThumbnailUrl: matched?.mediaThumbnailUrl,
              expectedReps: planExercise.expectedReps,
              sets: planExercise.sets,
              dailyFrequency: planExercise.dailyFrequency,
              isActive: matched?.isActive ?? true,
            ));
          }
        }
      } catch (_) {
        // Skip children whose plans fail — same as before
      }
    }

    // 5. SORTING — match page exactly
    result.sort((a, b) {
      final childNameA = childNamesById[a.childId]?.trim() ?? '';
      final childNameB = childNamesById[b.childId]?.trim() ?? '';
      final childCmp = childNameA.compareTo(childNameB);
      if (childCmp != 0) return childCmp;
      final typeCmp = a.exerciseType.compareTo(b.exerciseType);
      if (typeCmp != 0) return typeCmp;
      return a.name.compareTo(b.name);
    });

    return result;
  }

  @override
  Future<GuardianSpecialistDirectory> getSpecialistDirectory(
      List<Child> children) async {
    final byUserId = <String, SpecialistListItem>{};
    final byProfileId = <String, SpecialistListItem>{};

    try {
      print(
          '📱 GuardianRepositoryImpl.getSpecialistDirectory() - جلب قائمة الأخصائيين...');
      final specialistsPage = await adminService.getSpecialists(
        pageNumber: 1,
        pageSize: 200,
        isActive: true,
      );
      print(
          '✅ GuardianRepositoryImpl.getSpecialistDirectory() - تم جلب ${specialistsPage.items.length} أخصائيين.');

      for (final specialist in specialistsPage.items) {
        final userId = specialist.userId.trim();
        final profileId = specialist.specialistProfileId.trim();

        if (userId.isNotEmpty) byUserId[userId] = specialist;
        if (profileId.isNotEmpty) byProfileId[profileId] = specialist;
      }
    } catch (e, stackTrace) {
      print('❌ خطأ في جلب قائمة الأخصائيين من الدليل: $e');
      print('📋 Stack trace: $stackTrace');
    }

    final missingProfileIds = children
        .map((child) => child.specialistProfileId?.trim() ?? '')
        .where((id) => id.isNotEmpty && !byProfileId.containsKey(id))
        .toSet();

    if (missingProfileIds.isNotEmpty) {
      print(
          '📱 GuardianRepositoryImpl.getSpecialistDirectory() - جلب ملفات الأخصائيين المفقودة لمعرفات: $missingProfileIds');
    }

    for (final profileId in missingProfileIds) {
      try {
        print(
            '📱 GuardianRepositoryImpl.getSpecialistDirectory() - جلب ملف الأخصائي: $profileId...');
        final specialist = await specialistProfileService
            .getSpecialistByProfileId(specialistProfileId: profileId);
        final userId = specialist.userId.trim();

        byProfileId[profileId] = specialist;
        if (userId.isNotEmpty) byUserId[userId] = specialist;
        print(
            '✅ GuardianRepositoryImpl.getSpecialistDirectory() - تم جلب ملف الأخصائي: ${specialist.fullName}');
      } catch (e, stackTrace) {
        print('❌ خطأ في جلب ملف الأخصائي $profileId: $e');
        print('📋 Stack trace: $stackTrace');
      }
    }

    return GuardianSpecialistDirectory(
      byUserId: byUserId,
      byProfileId: byProfileId,
    );
  }

  @override
  Future<GuardianChatData> getChatData(List<Child> children) async {
    final directory = await getSpecialistDirectory(children);

    final previews = <GuardianChatPreview>[];
    final resolvedSpecialistUserIds = <String, String>{};
    final currentUserId = authStorage.getUserId() ?? '';

    for (final child in children) {
      try {
        final messagesResult = await messagesService.getMessagesByChild(
          childId: child.id,
          pageSize: 1,
        );

        final lastMessage =
            messagesResult.items.isNotEmpty ? messagesResult.items.first : null;

        if (lastMessage != null) {
          final resolvedUserId = lastMessage.senderUserId != currentUserId
              ? lastMessage.senderUserId
              : lastMessage.receiverUserId;

          if ((child.specialistProfileId ?? '').isNotEmpty &&
              resolvedUserId.isNotEmpty) {
            resolvedSpecialistUserIds[child.specialistProfileId!] =
                resolvedUserId;
          }
        }

        previews.add(GuardianChatPreview(
          child: child,
          lastMessage: lastMessage,
        ));
      } catch (_) {
        // Skip children whose messages fail
        previews.add(GuardianChatPreview(child: child));
      }
    }

    return GuardianChatData(
      children: children,
      directory: directory,
      previews: previews,
      resolvedSpecialistUserIds: resolvedSpecialistUserIds,
    );
  }

  @override
  Future<GuardianProgressData> getProgressData() async {
    final children = await getChildren();

    final reports = <ProgressReport>[];

    for (final child in children) {
      try {
        final reportsResult =
            await progressReportsService.getProgressReportsByChild(
          childId: child.id,
        );
        reports.addAll(reportsResult.items);
      } catch (_) {
        // Skip children whose reports fail
      }
    }

    reports.sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));

    return GuardianProgressData(
      children: children,
      reports: reports,
    );
  }

  @override
  Future<GuardianReportsData> getReportsData() async {
    final children = await getChildren();

    final reports = <MedicalReport>[];

    for (final child in children) {
      try {
        final reportsResult =
            await medicalReportsService.getMedicalReportsByChild(
          childId: child.id,
        );
        reports.addAll(reportsResult.items);
      } catch (_) {
        // Skip children whose reports fail
      }
    }

    reports.sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));

    return GuardianReportsData(
      children: children,
      reports: reports,
    );
  }
}

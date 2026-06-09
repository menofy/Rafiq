import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/models/reports/progress_report.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/features/specialist/data/services/services.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_helpers.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_patients_helpers.dart';
import 'package:rafiq_app/features/specialist/data/helpers/specialist_scope_resolver.dart';

class SpecialistPatientsLoader {
  SpecialistPatientsLoader({
    AppointmentsService? appointmentsService,
    ProgressReportsService? progressReportsService,
    MedicalReportsService? medicalReportsService,
    SessionsService? sessionsService,
    AuthStorage? authStorage,
  })  : _appointmentsService = appointmentsService ?? AppointmentsService(),
        _progressReportsService =
            progressReportsService ?? ProgressReportsService(),
        _medicalReportsService =
            medicalReportsService ?? MedicalReportsService(),
        _sessionsService = sessionsService ?? SessionsService(),
        _authStorage = authStorage ?? AuthStorage();

  final AppointmentsService _appointmentsService;
  final ProgressReportsService _progressReportsService;
  final MedicalReportsService _medicalReportsService;
  final SessionsService _sessionsService;
  final AuthStorage _authStorage;

  Future<List<SpecialistPatient>> loadPatients() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return const [];
    }

    try {
      final scope = await SpecialistScopeResolver.loadAssignedChildrenScope(
          pageSize: 200);
      final currentUserId = _authStorage.getUserId()?.trim() ?? '';
      final items = await Future.wait(
        scope.children.map(
          (child) => _buildPatientData(
            child: child,
            currentUserId: currentUserId,
          ),
        ),
      );

      items.sort((a, b) => a.name.compareTo(b.name));
      return items;
    } on ApiError {
      return const [];
    } catch (_) {
      return const [];
    }
  }

  Future<SpecialistPatient> _buildPatientData({
    required Child child,
    required String currentUserId,
  }) async {
    final appointmentsFuture = _safeLoadAppointments(
      childId: child.id,
      currentUserId: currentUserId,
    );
    final progressReportsFuture = _safeLoadProgressReports(childId: child.id);
    final medicalReportsFuture = _safeLoadMedicalReports(childId: child.id);

    final appointments = await appointmentsFuture;
    final progressReports = await progressReportsFuture;
    final medicalReports = await medicalReportsFuture;

    return SpecialistPatient(
      id: child.id,
      name: child.fullName,
      age: SpecialistHelpers.calculateAge(child.dateOfBirth),
      diagnosis: SpecialistPatientsHelpers.diagnosisLabel(child.diagnosis),
      sessionsCount: appointments.length,
      nextSession: SpecialistPatientsHelpers.nextSessionLabel(appointments),
      progress: await _resolveProgressValue(
        childId: child.id,
        progressReports: progressReports,
      ),
      reportsCount: medicalReports.length,
    );
  }

  Future<List<Appointment>> _safeLoadAppointments({
    required String childId,
    required String currentUserId,
  }) async {
    try {
      final appointments = await _appointmentsService.getAppointmentsByChild(
        childId: childId,
        pageSize: 50,
      );

      return appointments.items
          .where(
            (appointment) =>
                currentUserId.isEmpty ||
                appointment.specialistUserId.trim() == currentUserId,
          )
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<List<ProgressReport>> _safeLoadProgressReports({
    required String childId,
  }) async {
    try {
      final result = await _progressReportsService.getProgressReportsByChild(
        childId: childId,
        pageSize: 20,
      );
      final reports = [...result.items]
        ..sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));

      return reports;
    } catch (_) {
      return const [];
    }
  }

  Future<List<MedicalReport>> _safeLoadMedicalReports({
    required String childId,
  }) async {
    try {
      final reports = await _medicalReportsService.getMedicalReportsByChild(
        childId: childId,
        pageSize: 50,
      );

      return reports.items;
    } catch (_) {
      return const [];
    }
  }

  Future<int> _resolveProgressValue({
    required String childId,
    required List<ProgressReport> progressReports,
  }) async {
    if (progressReports.isNotEmpty) {
      return SpecialistPatientsHelpers.normalizeProgress(
        progressReports.first.improvementPercentage,
      );
    }

    try {
      final sessions = await _sessionsService.getSessionsByChild(
        childId: childId,
        pageNumber: 1,
        pageSize: 50,
      );
      final analyzedAccuracies = sessions.items
          .map((item) => item.result?.accuracyScore)
          .whereType<double>()
          .map(SpecialistPatientsHelpers.normalizeAccuracy)
          .where((value) => value > 0)
          .toList(growable: false);

      if (analyzedAccuracies.isEmpty) {
        return 0;
      }

      final average = analyzedAccuracies.reduce((sum, value) => sum + value) /
          analyzedAccuracies.length;
      return average.round().clamp(0, 100);
    } catch (_) {
      return 0;
    }
  }
}

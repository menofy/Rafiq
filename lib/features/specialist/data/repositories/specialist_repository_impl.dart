import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/models/paged_result.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/dashboards_service.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/data/services/services.dart';
import 'package:rafiq_app/features/specialist/domain/repositories/specialist_repository.dart';
import 'package:rafiq_app/features/specialist/data/helpers/specialist_scope_resolver.dart';

class SpecialistRepositoryImpl implements SpecialistRepository {
  SpecialistRepositoryImpl({
    required AppointmentsService appointmentsService,
    required DashboardsService dashboardsService,
    required ProgressReportsService progressReportsService,
    required MedicalReportsService medicalReportsService,
  })  : _appointmentsService = appointmentsService,
        _dashboardsService = dashboardsService,
        _progressReportsService = progressReportsService,
        _medicalReportsService = medicalReportsService;

  final AppointmentsService _appointmentsService;
  final DashboardsService _dashboardsService;
  final ProgressReportsService _progressReportsService;
  final MedicalReportsService _medicalReportsService;
  final AuthStorage _authStorage = AuthStorage();

  @override
  Future<String?> resolveSpecialistProfileId() {
    return SpecialistScopeResolver.resolveCurrentSpecialistProfileId();
  }

  @override
  Future<List<Child>> getAssignedChildren({int pageSize = 50}) {
    return SpecialistScopeResolver.loadAssignedChildren(pageSize: pageSize);
  }

  @override
  Future<PagedResult<Appointment>> getAppointmentsByChild({
    required String childId,
    int pageNumber = 1,
    int pageSize = 20,
  }) {
    return _appointmentsService.getAppointmentsByChild(
      childId: childId,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
  }

  @override
  Future<Appointment> createAppointment({
    required String childId,
    required DateTime scheduledAtUtc,
    required int durationMinutes,
    String? notes,
  }) {
    return _appointmentsService.createAppointment(
      childId: childId,
      scheduledAtUtc: scheduledAtUtc,
      durationMinutes: durationMinutes,
      notes: notes,
    );
  }

  @override
  Future<Map<String, dynamic>> getDashboard() {
    return _dashboardsService.getSpecialistDashboard();
  }

  @override
  Future<int> getReportsCount(List<Child> children) async {
    final counts = await Future.wait(
      children.map((child) async {
        final results = await Future.wait<int>([
          _safeCount(() async {
            final progress =
                await _progressReportsService.getProgressReportsByChild(
              childId: child.id,
              pageSize: 50,
            );
            return progress.items.length;
          }),
          _safeCount(() async {
            final medical =
                await _medicalReportsService.getMedicalReportsByChild(
              childId: child.id,
              pageSize: 50,
            );
            return medical.items.length;
          }),
        ]);

        return results.fold<int>(0, (sum, value) => sum + value);
      }),
    );

    return counts.fold<int>(0, (sum, value) => sum + value);
  }

  @override
  Future<DashboardBundle> getDashboardData() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return DashboardBundle.placeholder();
    }

    Map<String, dynamic> dashboardRoot;
    try {
      dashboardRoot = await getDashboard();
    } catch (_) {
      dashboardRoot = {};
    }

    List<Child> assignedChildren;
    try {
      assignedChildren = await getAssignedChildren(pageSize: 100);
    } catch (_) {
      assignedChildren = [];
    }

    if (dashboardRoot.isEmpty && assignedChildren.isEmpty) {
      throw ApiError(
        title: 'تعذر تحميل لوحة الأخصائي',
        status: 0,
        errors: const ['تعذر تحميل بيانات لوحة الأخصائي.'],
      );
    }

    final payload = dashboardRoot['data'] ??
        dashboardRoot['payload'] ??
        dashboardRoot['result'] ??
        dashboardRoot;
    final overview = payload['overview'] ??
        payload['summary'] ??
        payload['stats'] ??
        payload;

    final List<MiniAppointment> localAppointments = [];

    if (assignedChildren.isNotEmpty) {
      final appointmentChunks = await Future.wait<List<MiniAppointment>>(
        assignedChildren.map((child) async {
          try {
            final appointments = await getAppointmentsByChild(
              childId: child.id,
              pageSize: 50,
            );

            return appointments.items
                .where(
                  (item) => item.status != AppointmentStatus.cancelled,
                )
                .map(
                  (item) => MiniAppointment(
                    childName: child.fullName,
                    date: item.scheduledAtUtc.toLocal(),
                    diagnosis: child.diagnosis,
                    durationMinutes: item.durationMinutes,
                    status: item.status,
                  ),
                )
                .toList();
          } catch (_) {
            return const <MiniAppointment>[];
          }
        }),
      );
      localAppointments.addAll(appointmentChunks.expand((items) => items));
      localAppointments.sort((a, b) => a.date.compareTo(b.date));
    }

    final now = DateTime.now();
    final todayAppointments = localAppointments
        .where((item) => _isSameDay(item.date, now))
        .take(3)
        .toList();

    final latestChildren = assignedChildren
        .map((child) => MiniChild.fromChild(child))
        .take(3)
        .toList();

    int? reportsCount;
    try {
      if (assignedChildren.isNotEmpty) {
        reportsCount = await getReportsCount(assignedChildren);
      }
    } catch (_) {}

    String specialistName = overview['specialistName']?.toString() ??
        overview['fullName']?.toString() ??
        overview['name']?.toString() ??
        overview['displayName']?.toString() ??
        '';
    if (specialistName.trim().isEmpty) {
      final email = _authStorage.getEmail()?.trim() ?? '';
      specialistName = email.isNotEmpty && email.contains('@')
          ? email.split('@').first
          : 'الأخصائي';
    }

    final rawRate = payload['averageChildAccuracy'] ??
        payload['completionRate'] ??
        payload['averageAccuracy'] ??
        payload['progressRate'] ??
        overview['averageChildAccuracy'] ??
        overview['completionRate'] ??
        overview['averageAccuracy'] ??
        overview['progressRate'];

    int? completionRate;
    if (rawRate is num) {
      final rateVal = rawRate.toDouble();
      completionRate =
          (rateVal <= 1 ? rateVal * 100 : rateVal).round().clamp(0, 100);
    }

    return DashboardBundle(
      specialistName: specialistName,
      sessionsToday:
          localAppointments.where((item) => _isSameDay(item.date, now)).length,
      assignedChildren: assignedChildren.length,
      reportsCount: reportsCount,
      completionRate: completionRate,
      latestChildren: latestChildren,
      todayAppointments: todayAppointments,
    );
  }

  @override
  Future<NotificationSummaryData> getNotificationsSummary() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return const NotificationSummaryData.disconnected();
    }

    final children = await getAssignedChildren(pageSize: 20);

    int appointmentsCount = 0;
    int reportsCount = 0;

    for (final child in children) {
      try {
        final appointments = await getAppointmentsByChild(
          childId: child.id,
          pageSize: 10,
        );

        appointmentsCount += appointments.items.length;

        final reports = await _progressReportsService.getProgressReportsByChild(
          childId: child.id,
          pageSize: 10,
        );

        reportsCount += reports.items.length;
      } catch (_) {}
    }

    return NotificationSummaryData(
      childrenCount: children.length,
      appointmentsCount: appointmentsCount,
      reportsCount: reportsCount,
      isServerConnected: true,
    );
  }

  @override
  Future<AccountMetrics> getAccountStatistics() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return const AccountMetrics();
    }

    final children = await getAssignedChildren(pageSize: 30);

    int appointmentsCount = 0;

    for (final child in children) {
      try {
        final appointments = await getAppointmentsByChild(
          childId: child.id,
          pageSize: 20,
        );
        appointmentsCount += appointments.items.length;
      } catch (_) {}
    }

    return AccountMetrics(
      childrenCount: children.length,
      appointmentsCount: appointmentsCount,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<int> _safeCount(Future<int> Function() loader) async {
    try {
      return await loader();
    } catch (_) {
      return 0;
    }
  }
}

import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/models/paged_result.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';

/// Repository interface for specialist feature.
///
/// Abstracts the data sources (core services) behind a clean contract
/// that the presentation layer (cubits/pages) can depend on.
abstract class SpecialistRepository {
  /// Resolves the current specialist's profile ID from auth context.
  Future<String?> resolveSpecialistProfileId();

  /// Loads children assigned to the current specialist.
  Future<List<Child>> getAssignedChildren({int pageSize = 50});

  /// Loads appointments for a specific child.
  Future<PagedResult<Appointment>> getAppointmentsByChild({
    required String childId,
    int pageNumber = 1,
    int pageSize = 20,
  });

  /// Creates a new appointment for a child.
  Future<Appointment> createAppointment({
    required String childId,
    required DateTime scheduledAtUtc,
    required int durationMinutes,
    String? notes,
  });

  /// Loads the specialist dashboard data.
  Future<Map<String, dynamic>> getDashboard();

  /// Loads progress reports count for assigned children.
  Future<int> getReportsCount(List<Child> children);

  /// Loads optimized aggregated dashboard data.
  Future<DashboardBundle> getDashboardData();

  /// Loads notifications summary/activity.
  Future<NotificationSummaryData> getNotificationsSummary();

  /// Loads aggregated account statistics.
  Future<AccountMetrics> getAccountStatistics();
}

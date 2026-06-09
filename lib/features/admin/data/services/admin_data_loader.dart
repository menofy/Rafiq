import 'package:flutter/foundation.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_item.dart';
import 'package:rafiq_app/core/models/users/parent_profile_list_item.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/models/paged_result.dart';
import 'package:rafiq_app/core/services/admin_service.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/services/dashboards_service.dart';

/// Data structure for dashboard loading results
class DashboardLoadResult {
  final Map<String, dynamic> dashboardData;
  final Map<String, dynamic> monitoringData;
  final PagedResult<UserManagementItem> usersPage;
  final PagedResult<ParentProfileListItem> parentProfilesPage;
  final PagedResult<SpecialistListItem> specialistsPage;
  final PagedResult<Child> childrenPage;

  DashboardLoadResult({
    required this.dashboardData,
    required this.monitoringData,
    required this.usersPage,
    required this.parentProfilesPage,
    required this.specialistsPage,
    required this.childrenPage,
  });
}

/// Data structure for user management loading results
class UserManagementLoadResult {
  final PagedResult<UserManagementItem> usersPage;
  final PagedResult<ParentProfileListItem> parentProfilesPage;
  final PagedResult<SpecialistListItem> specialistsPage;
  final PagedResult<Child> childrenPage;
  final ApiError? initialError;

  UserManagementLoadResult({
    required this.usersPage,
    required this.parentProfilesPage,
    required this.specialistsPage,
    required this.childrenPage,
    this.initialError,
  });
}

/// Data structure for reports loading results
class ReportsLoadResult {
  final List<Child> children;
  final List<SpecialistListItem> specialists;

  ReportsLoadResult({
    required this.children,
    required this.specialists,
  });
}

/// Data structure for schedule loading results
class ScheduleLoadResult {
  final List<Child> children;

  ScheduleLoadResult({
    required this.children,
  });
}

/// Centralizes duplicated parallel data loading patterns across admin pages
class AdminDataLoader {
  /// Load data for dashboard
  /// Returns partial failures gracefully with fallback empty values
  static Future<DashboardLoadResult> loadDashboardData() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return DashboardLoadResult(
        dashboardData: const {},
        monitoringData: const {},
        usersPage: PagedResult<UserManagementItem>.empty(),
        parentProfilesPage: PagedResult<ParentProfileListItem>.empty(),
        specialistsPage: PagedResult<SpecialistListItem>.empty(),
        childrenPage: PagedResult<Child>.empty(),
      );
    }

    var dashboardData = const <String, dynamic>{};
    var monitoringData = const <String, dynamic>{};
    var usersPage = PagedResult<UserManagementItem>.empty();
    var parentProfilesPage = PagedResult<ParentProfileListItem>.empty();
    var specialistsPage = PagedResult<SpecialistListItem>.empty();
    var childrenPage = PagedResult<Child>.empty();

    await Future.wait<void>([
      _safeLoad(() async {
        dashboardData = await sl<DashboardsService>().getAdminDashboard();
      }),
      _safeLoad(() async {
        usersPage =
            await sl<AdminService>().getUsers(pageNumber: 1, pageSize: 1);
      }),
      _safeLoad(() async {
        monitoringData = await sl<AdminService>().getSystemMonitoring();
      }),
      _safeLoad(() async {
        parentProfilesPage = await sl<AdminService>().getParentProfiles(
          pageNumber: 1,
          pageSize: 1,
        );
      }),
      _safeLoad(() async {
        specialistsPage = await sl<AdminService>().getSpecialists(
          pageNumber: 1,
          pageSize: 1,
        );
      }),
      _safeLoad(() async {
        childrenPage = await sl<ChildrenService>().getChildren(
          pageNumber: 1,
          pageSize: 1,
        );
      }),
    ]);

    return DashboardLoadResult(
      dashboardData: dashboardData,
      monitoringData: monitoringData,
      usersPage: usersPage,
      parentProfilesPage: parentProfilesPage,
      specialistsPage: specialistsPage,
      childrenPage: childrenPage,
    );
  }

  /// Load data for user management page
  /// Returns initial error for status display
  static Future<UserManagementLoadResult> loadUserManagementData() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return UserManagementLoadResult(
        usersPage: PagedResult<UserManagementItem>.empty(),
        parentProfilesPage: PagedResult<ParentProfileListItem>.empty(),
        specialistsPage: PagedResult<SpecialistListItem>.empty(),
        childrenPage: PagedResult<Child>.empty(),
      );
    }

    var usersPage = PagedResult<UserManagementItem>.empty();
    var parentProfilesPage = PagedResult<ParentProfileListItem>.empty();
    var specialistsPage = PagedResult<SpecialistListItem>.empty();
    var childrenPage = PagedResult<Child>.empty();
    ApiError? usersError;

    await Future.wait<void>([
      _safeApiLoad(() async {
        usersPage = await sl<AdminService>().getUsers(
          pageNumber: 1,
          pageSize: 100,
        );
      }, onError: (error) => usersError = error),
      _safeLoad(() async {
        parentProfilesPage = await sl<AdminService>().getParentProfiles(
          pageNumber: 1,
          pageSize: 100,
        );
      }),
      _safeLoad(() async {
        specialistsPage = await sl<AdminService>().getSpecialists(
          pageNumber: 1,
          pageSize: 100,
        );
      }),
      _safeLoad(() async {
        childrenPage = await sl<ChildrenService>().getChildren(
          pageNumber: 1,
          pageSize: 200,
        );
      }),
    ]);

    return UserManagementLoadResult(
      usersPage: usersPage,
      parentProfilesPage: parentProfilesPage,
      specialistsPage: specialistsPage,
      childrenPage: childrenPage,
      initialError: usersError,
    );
  }

  /// Load data for reports page
  static Future<ReportsLoadResult> loadReportsData() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return ReportsLoadResult(
        children: const [],
        specialists: const [],
      );
    }

    var childrenPage = PagedResult<Child>.empty();
    var specialistsPage = PagedResult<SpecialistListItem>.empty();

    await Future.wait<void>([
      _safeLoad(() async {
        childrenPage = await sl<ChildrenService>().getChildren(
          pageNumber: 1,
          pageSize: 50,
        );
      }),
      _safeLoad(() async {
        specialistsPage = await sl<AdminService>().getSpecialists(
          pageNumber: 1,
          pageSize: 50,
        );
      }),
    ]);

    return ReportsLoadResult(
      children: childrenPage.items.take(20).toList(),
      specialists: specialistsPage.items.take(20).toList(),
    );
  }

  /// Load data for schedule page
  static Future<ScheduleLoadResult> loadScheduleData() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return ScheduleLoadResult(children: const []);
    }

    var childrenPage = PagedResult<Child>.empty();

    await _safeLoad(() async {
      childrenPage = await sl<ChildrenService>().getChildren(pageSize: 100);
    });

    return ScheduleLoadResult(children: childrenPage.items);
  }

  /// Safe wrapper for async operations with exception handling
  static Future<void> _safeLoad(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Silently catch exceptions to allow partial data loading
    }
  }

  /// Safe wrapper for async operations with specific API error handling
  static Future<void> _safeApiLoad(
    Future<void> Function() action, {
    required ValueChanged<ApiError> onError,
  }) async {
    try {
      await action();
    } on ApiError catch (error) {
      onError(error);
    } catch (_) {
      // Silently catch generic exceptions
    }
  }
}

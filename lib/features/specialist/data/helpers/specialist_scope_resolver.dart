import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/services/admin_service.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/services/dashboards_service.dart';

class SpecialistScopeResolver {
  const SpecialistScopeResolver._();

  static Future<String?> resolveCurrentSpecialistProfileId() async {
    final currentUserId = AuthStorage().getUserId()?.trim() ?? '';
    final currentEmail = AuthStorage().getEmail()?.trim().toLowerCase() ?? '';
    if (currentUserId.isEmpty && currentEmail.isEmpty) {
      return null;
    }

    try {
      final specialistsPage = await sl<AdminService>().getSpecialists(
        pageNumber: 1,
        pageSize: 200,
        isActive: true,
      );

      for (final specialist in specialistsPage.items) {
        final specialistProfileId = specialist.specialistProfileId.trim();
        if (specialistProfileId.isEmpty) {
          continue;
        }

        final matchesUserId = currentUserId.isNotEmpty &&
            specialist.userId.trim() == currentUserId;
        final matchesEmail = currentEmail.isNotEmpty &&
            specialist.email.trim().toLowerCase() == currentEmail;

        if (matchesUserId || matchesEmail) {
          return specialistProfileId;
        }
      }

      final specialistsWithProfileId = specialistsPage.items
          .where((item) => item.specialistProfileId.trim().isNotEmpty)
          .toList(growable: false);
      if (specialistsWithProfileId.length == 1) {
        return specialistsWithProfileId.first.specialistProfileId.trim();
      }
    } catch (_) {}

    return null;
  }

  static Future<SpecialistAssignedChildrenScope> loadAssignedChildrenScope({
    int pageSize = 50,
  }) async {
    final profileId = await resolveCurrentSpecialistProfileId();
    if (profileId == null || profileId.isEmpty) {
      try {
        return await _loadFromDashboard();
      } catch (_) {
        return const SpecialistAssignedChildrenScope(children: []);
      }
    }

    try {
      final children = await _loadAllAssignedChildren(
        profileId: profileId,
        pageSize: pageSize,
      );
      return SpecialistAssignedChildrenScope(
        children: _uniqueChildren(children),
      );
    } catch (_) {
      try {
        return await _loadFromDashboard();
      } catch (_) {
        return const SpecialistAssignedChildrenScope(children: []);
      }
    }
  }

  static Future<SpecialistAssignedChildrenScope> _loadFromDashboard() async {
    try {
      final dashboard = await sl<DashboardsService>().getSpecialistDashboard();
      final rawChildren =
          dashboard['children'] ?? dashboard['childrenSnapshot'];

      if (rawChildren == null || rawChildren is! List || rawChildren.isEmpty) {
        return const SpecialistAssignedChildrenScope(children: []);
      }

      final children = <Child>[];
      for (final item in rawChildren) {
        String childId = '';
        if (item is String) {
          childId = item;
        } else if (item is Map<String, dynamic>) {
          childId = item['childId']?.toString() ?? item['id']?.toString() ?? '';
        }

        if (childId.trim().isEmpty) {
          continue;
        }

        try {
          final child =
              await sl<ChildrenService>().getChildById(childId: childId);
          children.add(child);
        } catch (_) {}
      }

      return SpecialistAssignedChildrenScope(
        children: _uniqueChildren(children),
      );
    } catch (_) {
      rethrow;
    }
  }

  static Future<List<Child>> loadAssignedChildren({
    int pageSize = 50,
  }) async {
    final scope = await loadAssignedChildrenScope(pageSize: pageSize);
    return scope.children;
  }

  static Future<List<Child>> _loadAllAssignedChildren({
    required String profileId,
    required int pageSize,
  }) async {
    final childrenService = sl<ChildrenService>();
    final effectivePageSize = pageSize < 1 ? 50 : pageSize;
    final collected = <Child>[];

    for (var pageNumber = 1; pageNumber <= 100; pageNumber++) {
      final page = await childrenService.getChildren(
        pageNumber: pageNumber,
        pageSize: effectivePageSize,
        specialistProfileId: profileId,
      );

      if (page.items.isEmpty) {
        break;
      }

      collected.addAll(page.items);

      if (page.isLastPage) {
        break;
      }

      if (page.totalCount > 0 && collected.length >= page.totalCount) {
        break;
      }

      if (page.items.length < effectivePageSize) {
        break;
      }
    }

    return collected;
  }

  static List<Child> _uniqueChildren(List<Child> children) {
    final seenIds = <String>{};
    final unique = <Child>[];

    for (final child in children) {
      final id = child.id.trim();
      if (id.isEmpty) {
        unique.add(child);
        continue;
      }

      if (!seenIds.add(id)) {
        continue;
      }

      unique.add(child);
    }

    return unique;
  }
}

class SpecialistAssignedChildrenScope {
  const SpecialistAssignedChildrenScope({
    required this.children,
  });

  final List<Child> children;

  int get totalCount => children.length;
}

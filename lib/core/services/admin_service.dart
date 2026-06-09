import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/models/users/parent_profile_list_item.dart';
import 'package:rafiq_app/core/models/paged_result.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_item.dart';

class AdminService {
  AdminService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<PagedResult<UserManagementItem>> getUsers({
    int pageNumber = 1,
    int pageSize = 20,
    String? search,
    String? role,
    bool? isActive,
  }) {
    return _getPagedResult<UserManagementItem>(
      candidatePaths: const ['/Admin/users'],
      pageNumber: pageNumber,
      pageSize: pageSize,
      queryParameters: {
        'pageNumber': pageNumber,
        'pageSize': pageSize,
        if (search != null && search.trim().isNotEmpty) 'search': search,
        if (role != null && role.trim().isNotEmpty) 'role': role,
        if (isActive != null) 'isActive': isActive,
      },
      itemFromJson: UserManagementItem.fromJson,
    );
  }

  Future<void> createParentUser({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    String? address,
  }) async {
    await _apiClient.post<void>(
      '/Auth/register/parent',
      data: {
        'email': email.trim(),
        'password': password.trim(),
        'fullName': fullName.trim(),
        'phoneNumber': phoneNumber.trim(),
        if (address != null && address.trim().isNotEmpty)
          'address': address.trim(),
      },
    );
  }

  Future<void> createSpecialistUser({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String specialization,
    String? bio,
  }) async {
    await _apiClient.post<void>(
      '/Auth/register/specialist',
      data: {
        'email': email.trim(),
        'password': password.trim(),
        'fullName': fullName.trim(),
        'phoneNumber': phoneNumber.trim(),
        'specialization': specialization.trim(),
        if (bio != null && bio.trim().isNotEmpty) 'bio': bio.trim(),
      },
    );
  }

  Future<UserManagementItem> getUserById({
    required String userId,
  }) {
    return _getMapped<UserManagementItem>(
      candidatePaths: ['/Admin/users/$userId'],
      fromJson: (json) => UserManagementItem.fromJson(_coerceMap(json)),
    );
  }

  Future<void> setUserStatus({
    required String userId,
    required bool isActive,
  }) {
    final payload = {'isActive': isActive};

    return _tryMutations([
      () => _apiClient.patch<void>(
            '/Admin/users/$userId/status',
            data: payload,
          ),
      () => _apiClient.post<void>(
            '/Admin/users/$userId/set-status',
            data: payload,
          ),
    ]);
  }

  Future<void> softDeleteUser({
    required String userId,
  }) {
    return setUserStatus(userId: userId, isActive: false);
  }

  Future<void> assignRole({
    required String userId,
    required String role,
  }) {
    final payload = {'role': role.trim()};

    return _tryMutations([
      () => _apiClient.post<void>(
            '/Admin/users/$userId/roles',
            data: payload,
          ),
      () => _apiClient.post<void>(
            '/Admin/users/$userId/assign-role',
            data: payload,
          ),
    ]);
  }

  Future<void> removeRole({
    required String userId,
    required String role,
  }) {
    final payload = {'role': role.trim()};

    return _tryMutations([
      () => _apiClient.delete<void>(
            '/Admin/users/$userId/roles',
            queryParameters: payload,
          ),
      () => _apiClient.post<void>(
            '/Admin/users/$userId/remove-role',
            data: payload,
          ),
    ]);
  }

  Future<void> forceReset({required String userId}) {
    return _tryMutations([
      () => _apiClient.post<void>('/Admin/users/$userId/force-reset'),
      () => _apiClient.post<void>(
            '/Admin/users/$userId/force-reset-password',
          ),
    ]);
  }

  Future<PagedResult<SpecialistListItem>> getSpecialists({
    int pageNumber = 1,
    int pageSize = 20,
    String? search,
    bool? isActive,
  }) {
    return _getPagedResult<SpecialistListItem>(
      candidatePaths: const ['/Admin/specialists', '/Specialists'],
      pageNumber: pageNumber,
      pageSize: pageSize,
      queryParameters: {
        'pageNumber': pageNumber,
        'pageSize': pageSize,
        if (search != null && search.trim().isNotEmpty) 'search': search,
        if (isActive != null) 'isActive': isActive,
      },
      itemFromJson: SpecialistListItem.fromJson,
    );
  }

  Future<Map<String, dynamic>> getSpecialistProfileData({
    required String id,
  }) {
    return _getMapped<Map<String, dynamic>>(
      candidatePaths: [
        '/Admin/specialists/$id',
        '/specialist/profile/$id',
        '/Specialist/profile/$id',
      ],
      fromJson: _resolvePayloadMap,
    );
  }

  Future<List<Child>> getSpecialistChildren({
    required String id,
    int pageSize = 200,
  }) async {
    final result = await _getMapped<PagedResult<Child>>(
      candidatePaths: const ['/Children'],
      queryParameters: {
        'pageNumber': 1,
        'pageSize': pageSize,
        'specialistProfileId': id,
      },
      fromJson: (json) => _parsePagedResult<Child>(
        json,
        itemFromJson: Child.fromJson,
        defaultPageNumber: 1,
        defaultPageSize: pageSize,
      ),
    );

    return result.items;
  }

  Future<PagedResult<ParentProfileListItem>> getParentProfiles({
    int pageNumber = 1,
    int pageSize = 20,
  }) {
    return _getPagedResult<ParentProfileListItem>(
      candidatePaths: const ['/Admin/parent-profiles'],
      pageNumber: pageNumber,
      pageSize: pageSize,
      queryParameters: {
        'pageNumber': pageNumber,
        'pageSize': pageSize,
      },
      itemFromJson: ParentProfileListItem.fromJson,
    );
  }

  Future<ParentProfileListItem> getParentProfile({
    required String id,
  }) {
    return _getMapped<ParentProfileListItem>(
      candidatePaths: ['/Admin/parent-profiles/$id'],
      fromJson: (json) =>
          ParentProfileListItem.fromJson(_resolvePayloadMap(json)),
    );
  }

  Future<List<Child>> getParentChildren({
    required String id,
  }) async {
    final result = await _getMapped<PagedResult<Child>>(
      candidatePaths: ['/Admin/parent-profiles/$id/children'],
      fromJson: (json) => _parsePagedResult<Child>(
        json,
        itemFromJson: Child.fromJson,
        defaultPageNumber: 1,
        defaultPageSize: 50,
      ),
    );

    return result.items;
  }

  Future<Map<String, dynamic>> getSystemMonitoring() {
    return _getMapped<Map<String, dynamic>>(
      candidatePaths: const ['/Admin/system-monitoring', '/Admin/monitoring'],
      fromJson: _coerceMap,
    );
  }

  Future<PagedResult<T>> _getPagedResult<T>({
    required List<String> candidatePaths,
    required int pageNumber,
    required int pageSize,
    required T Function(Map<String, dynamic>) itemFromJson,
    Map<String, dynamic>? queryParameters,
  }) {
    return _tryPaths<PagedResult<T>>(
      candidatePaths,
      (path) => _apiClient.get<PagedResult<T>>(
        path,
        queryParameters: queryParameters,
        fromJson: (json) => _parsePagedResult<T>(
          json,
          itemFromJson: itemFromJson,
          defaultPageNumber: pageNumber,
          defaultPageSize: pageSize,
        ),
      ),
    );
  }

  Future<T> _getMapped<T>({
    required List<String> candidatePaths,
    required T Function(dynamic json) fromJson,
    Map<String, dynamic>? queryParameters,
  }) {
    return _tryPaths<T>(
      candidatePaths,
      (path) => _apiClient.get<T>(
        path,
        queryParameters: queryParameters,
        fromJson: fromJson,
      ),
    );
  }

  Future<T> _tryPaths<T>(
    List<String> candidatePaths,
    Future<T> Function(String path) request,
  ) async {
    ApiError? lastApiError;
    Object? lastError;

    for (var index = 0; index < candidatePaths.length; index++) {
      final path = candidatePaths[index];

      try {
        return await request(path);
      } on ApiError catch (error) {
        lastApiError = error;
        final hasMoreCandidates = index < candidatePaths.length - 1;
        if (!hasMoreCandidates || !_shouldTryFallback(error)) {
          rethrow;
        }
      } catch (error) {
        lastError = error;
        if (index == candidatePaths.length - 1) {
          rethrow;
        }
      }
    }

    if (lastApiError != null) {
      throw lastApiError;
    }

    throw lastError ?? StateError('No admin endpoint candidates available.');
  }

  Future<void> _tryMutations(
    List<Future<void> Function()> candidates,
  ) async {
    ApiError? lastApiError;
    Object? lastError;

    for (var index = 0; index < candidates.length; index++) {
      final candidate = candidates[index];

      try {
        await candidate();
        return;
      } on ApiError catch (error) {
        lastApiError = error;
        final hasMoreCandidates = index < candidates.length - 1;
        if (!hasMoreCandidates || !_shouldTryFallback(error)) {
          rethrow;
        }
      } catch (error) {
        lastError = error;
        if (index == candidates.length - 1) {
          rethrow;
        }
      }
    }

    if (lastApiError != null) {
      throw lastApiError;
    }

    throw lastError ?? StateError('No admin mutation candidates available.');
  }

  bool _shouldTryFallback(ApiError error) {
    return error.status == 400 ||
        error.status == 404 ||
        error.status == 405 ||
        error.status == 501;
  }

  PagedResult<T> _parsePagedResult<T>(
    dynamic json, {
    required T Function(Map<String, dynamic>) itemFromJson,
    required int defaultPageNumber,
    required int defaultPageSize,
  }) {
    if (json is List) {
      final items = _coerceMapList(json).map(itemFromJson).toList();
      return PagedResult(
        items: items,
        totalCount: items.length,
        pageNumber: defaultPageNumber,
        pageSize: defaultPageSize > 0 ? defaultPageSize : 20,
      );
    }

    final source = _coerceMap(json);
    final nestedData = _coerceMap(_readValue(source, const ['data', 'result']));
    final envelope = nestedData.isNotEmpty &&
            _readValue(
                  nestedData,
                  const ['items', 'results', 'data'],
                ) !=
                null
        ? nestedData
        : source;

    final rawItems = _readValue(
      envelope,
      const ['items', 'results', 'data'],
    );
    final items = _coerceMapList(rawItems).map(itemFromJson).toList();
    final resolvedPageSize = _readInt(
      envelope,
      const ['pageSize', 'size', 'perPage'],
      fallback: defaultPageSize,
    );

    return PagedResult(
      items: items,
      totalCount: _readInt(
        envelope,
        const ['totalCount', 'totalRecords', 'count', 'recordsCount'],
        fallback: items.length,
      ),
      pageNumber: _readInt(
        envelope,
        const ['pageNumber', 'page', 'currentPage'],
        fallback: defaultPageNumber,
      ),
      pageSize: resolvedPageSize > 0 ? resolvedPageSize : 20,
    );
  }

  static Map<String, dynamic> _coerceMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return value.map(
        (key, item) => MapEntry(key.toString(), item),
      );
    }

    return <String, dynamic>{};
  }

  static Map<String, dynamic> _resolvePayloadMap(dynamic value) {
    final source = _coerceMap(value);
    final nestedData = _coerceMap(_readValue(source, const ['data', 'result']));
    return nestedData.isNotEmpty ? nestedData : source;
  }

  static List<Map<String, dynamic>> _coerceMapList(dynamic value) {
    if (value is! List) {
      return const <Map<String, dynamic>>[];
    }

    return value.map(_coerceMap).where((item) => item.isNotEmpty).toList();
  }

  static dynamic _readValue(
    Map<String, dynamic> source,
    List<String> keys,
  ) {
    if (source.isEmpty) {
      return null;
    }

    final normalizedSource = <String, dynamic>{
      for (final entry in source.entries) _normalizeKey(entry.key): entry.value,
    };

    for (final key in keys) {
      if (source.containsKey(key)) {
        return source[key];
      }

      final normalizedKey = _normalizeKey(key);
      if (normalizedSource.containsKey(normalizedKey)) {
        return normalizedSource[normalizedKey];
      }
    }

    return null;
  }

  static int _readInt(
    Map<String, dynamic> source,
    List<String> keys, {
    required int fallback,
  }) {
    final value = _readValue(source, keys);
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? fallback;
    }
    return fallback;
  }

  static String _normalizeKey(String value) {
    return value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();
  }
}

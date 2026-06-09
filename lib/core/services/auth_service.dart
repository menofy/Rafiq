import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/api/exceptions.dart';
import 'package:rafiq_app/features/auth/data/models/auth_response.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/children_service.dart';

/// Authentication service aligned with RAFIQ backend API contracts.
class AuthService {
  final ApiClient _apiClient;
  final AuthStorage _authStorage;
  final ChildrenService _childrenService = ChildrenService();
  AuthService({
    ApiClient? apiClient,
    AuthStorage? authStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _authStorage = authStorage ?? AuthStorage();

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    _ensureConfiguredBaseUrl();
    try {
      final response = await _apiClient.post<AuthResponse>(
        '/Auth/login',
        data: {
          'email': email.trim(),
          'password': password.trim(),
        },
        fromJson: _parseAuthResponse,
      );

      await _persistSessionIfUsable(response);
      return response;
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<AuthResponse> registerParent({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    String? address,
  }) async {
    _ensureConfiguredBaseUrl();
    try {
      final response = await _apiClient.post<AuthResponse>(
        '/Auth/register/parent',
        data: {
          'email': email.trim(),
          'password': password.trim(),
          'fullName': fullName.trim(),
          'phoneNumber': phoneNumber.trim(),
          if (address != null && address.trim().isNotEmpty) 'address': address,
        },
        fromJson: _parseAuthResponse,
      );

      await _persistSessionIfUsable(response);
      return response;
    } on DioException catch (e) {
      debugPrint('PARENT REGISTER STATUS => ${e.response?.statusCode}');
      debugPrint('PARENT REGISTER BODY => ${e.response?.data}');
      throw ApiError.fromDioException(e);
    }
  }

  Future<AuthResponse> registerSpecialist({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String specialization,
    String? bio,
  }) async {
    _ensureConfiguredBaseUrl();
    try {
      final response = await _apiClient.post<AuthResponse>(
        '/Auth/register/specialist',
        data: {
          'email': email.trim(),
          'password': password.trim(),
          'fullName': fullName.trim(),
          'phoneNumber': phoneNumber.trim(),
          'specialization': specialization.trim(),
          if (bio != null && bio.trim().isNotEmpty) 'bio': bio,
        },
        fromJson: _parseAuthResponse,
      );

      await _persistSessionIfUsable(response);
      return response;
    } on DioException catch (e) {
      debugPrint('SPECIALIST REGISTER STATUS => ${e.response?.statusCode}');
      debugPrint('SPECIALIST REGISTER BODY => ${e.response?.data}');
      throw ApiError.fromDioException(e);
    }
  }

  Future<AuthResponse> refreshToken() async {
    _ensureConfiguredBaseUrl();
    try {
      final storedRefreshToken = _authStorage.getRefreshToken();

      if (storedRefreshToken == null || storedRefreshToken.isEmpty) {
        throw RefreshTokenException('No refresh token found');
      }

      final response = await _apiClient.post<AuthResponse>(
        '/Auth/refresh-token',
        data: {'refreshToken': storedRefreshToken},
        fromJson: _parseAuthResponse,
      );

      await _persistSessionIfUsable(response, clearOnInvalid: true);
      return response;
    } on DioException catch (e) {
      await _authStorage.clearSession();
      throw RefreshTokenException(
        ApiError.fromDioException(e).getDisplayMessage(),
      );
    }
  }

  Future<void> forgotPassword({required String email}) async {
    _ensureConfiguredBaseUrl();
    try {
      await _apiClient.post<void>(
        '/Account/forgot-password',
        data: {
          'email': email.trim(),
        },
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    _ensureConfiguredBaseUrl();
    try {
      await _apiClient.post<void>(
        '/Account/reset-password',
        data: {
          'email': email.trim(),
          'token': token.trim(),
          'newPassword': newPassword.trim(),
        },
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _ensureConfiguredBaseUrl();
    try {
      await _apiClient.post<void>(
        '/Account/change-password',
        data: {
          'currentPassword': currentPassword.trim(),
          'newPassword': newPassword.trim(),
        },
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<AuthResponse> googleLogin({
    required String idToken,
  }) async {
    _ensureConfiguredBaseUrl();
    try {
      final response = await _apiClient.post<AuthResponse>(
        '/Auth/google-login',
        data: {
          'idToken': idToken.trim(),
        },
        fromJson: _parseAuthResponse,
      );

      await _persistSessionIfUsable(response);
      return response;
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> logout() async {
    await _authStorage.clearSession();
  }

  bool hasActiveSession() => _authStorage.hasSession();

  String? getCurrentUserId() => _authStorage.getUserId();

  String? getCurrentUserEmail() => _authStorage.getEmail();

  List<String> getCurrentUserRoles() => _authStorage.getRoles();

  bool hasRole(String role) => _authStorage.hasRole(role);

  bool hasAnyRole(List<String> roles) => _authStorage.hasAnyRole(roles);

  Duration? getSessionExpirationDuration() =>
      _authStorage.getSessionExpirationDuration();

  bool shouldRefreshToken() => _authStorage.shouldRefreshToken();

  AuthResponse _parseAuthResponse(dynamic json) {
    if (json is String) {
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      return AuthResponse.fromJson(decoded);
    }

    return AuthResponse.fromJson(json as Map<String, dynamic>);
  }

  void _ensureConfiguredBaseUrl() {
    if (!AppConfig.isApiConfigured) {
      throw const ServerException(
        'رابط الخادم غير مضبوط. شغّل التطبيق مع --dart-define=API_BASE_URL=...',
        500,
      );
    }
  }

  Future<void> _persistSessionIfUsable(
    AuthResponse response, {
    bool clearOnInvalid = false,
  }) async {
    if (response.requiresPasswordChange || !response.hasUsableTokens) {
      if (clearOnInvalid) {
        await _authStorage.clearSession();
      }
      return;
    }

    await _authStorage.saveSession(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
      userId: response.userId,
      email: response.email,
      roles: response.roles,
      accessTokenExpiresAtUtc: response.accessTokenExpiresAtUtc,
    );

    final normalizedRoles =
        response.roles.map((e) => e.toLowerCase().trim()).toList();

    if (normalizedRoles.contains('parent')) {
      try {
        final childrenResult = await _childrenService.getChildren(
          pageNumber: 1,
          pageSize: 1,
        );

        if (childrenResult.items.isNotEmpty) {
          final parentId =
              childrenResult.items.first.parentProfileId.toString();

          await _authStorage.saveParentProfileId(parentId);
          debugPrint('SAVED PARENT PROFILE ID => $parentId');
        }
      } catch (_) {}
    }
  }
}

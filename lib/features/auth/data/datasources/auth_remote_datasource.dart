import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/api/exceptions.dart';
import 'package:rafiq_app/features/auth/data/models/auth_response.dart';
import 'package:rafiq_app/core/services/auth_service.dart';
import 'package:rafiq_app/features/auth/data/models/auth_model.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';

abstract class AuthRemoteDataSource {
  Future<AuthModel> login({
    required String email,
    required String password,
    required AuthRole role,
  });

  Future<void> logout(String accessToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({AuthService? authService})
      : _authService = authService ?? AuthService();

  final AuthService _authService;

  @override
  Future<AuthModel> login({
    required String email,
    required String password,
    required AuthRole role,
  }) async {
    if (AppConstants.useMockAuth) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      final normalizedEmail = email.trim().toLowerCase();
      final inferredRole =
          normalizedEmail.contains('admin@') ? AuthRole.admin : role;
      final nameSeed = normalizedEmail.split('@').first.replaceAll('.', ' ');
      return AuthModel(
        userId:
            '${inferredRole.storageValue}_${normalizedEmail.hashCode.abs()}',
        fullName: nameSeed.isEmpty ? inferredRole.arabicLabel : nameSeed,
        email: normalizedEmail,
        role: inferredRole,
        accessToken:
            'access_${inferredRole.storageValue}_${DateTime.now().millisecondsSinceEpoch}',
        refreshToken:
            'refresh_${inferredRole.storageValue}_${DateTime.now().millisecondsSinceEpoch}',
        isProfileComplete: true,
      );
    }

    try {
      final response = await _authService.login(
        email: email,
        password: password,
      );

      // Map AuthResponse to AuthModel
      return _mapAuthResponseToModel(response, fallbackRole: role);
    } on ApiError catch (error) {
      throw ServerException(error.getDisplayMessage(), error.status);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ServerException('تعذر الاتصال بالخادم حاليًا.');
    }
  }

  @override
  Future<void> logout(String accessToken) async {
    return;
  }

  /// Helper method to map AuthResponse to AuthModel
  AuthModel _mapAuthResponseToModel(
    AuthResponse response, {
    required AuthRole fallbackRole,
  }) {
    final normalizedRoles =
        response.roles.map((role) => role.toLowerCase()).toList();
    final resolvedRole = normalizedRoles.contains('admin')
        ? AuthRole.admin
        : normalizedRoles.contains('specialist')
            ? AuthRole.specialist
            : normalizedRoles.contains('guardian') ||
                    normalizedRoles.contains('parent')
                ? AuthRole.guardian
                : fallbackRole;

    final resolvedName = response.fullName.trim().isEmpty
        ? response.email.split('@').first
        : response.fullName;

    return AuthModel(
      userId: response.userId,
      fullName: resolvedName,
      email: response.email,
      role: resolvedRole,
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
      isProfileComplete: !response.requiresPasswordChange,
    );
  }
}

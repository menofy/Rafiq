import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/api/interceptors.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/app_shared_preferences.dart';
import 'package:rafiq_app/features/auth/data/models/auth_model.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheSession(AuthModel session);
  AuthModel? getCachedSession();
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl({
    required this.preferences,
    AuthStorage? authStorage,
  }) : _authStorage = authStorage ?? AuthStorage();

  final AppPreferences preferences;
  final AuthStorage _authStorage;

  @override
  Future<void> cacheSession(AuthModel session) async {
    await _authStorage.saveSession(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      userId: session.userId.toString(),
      email: session.email,
      roles: [session.role.storageValue],
      accessTokenExpiresAtUtc: DateTime.now().toUtc().add(
            const Duration(hours: 12),
          ),
    );

    await preferences.saveModel<AuthModel>(
      AppConstants.authSessionKey,
      session,
      (model) => model.toJson(),
    );

    await preferences.setData(AppConstants.authTokenKey, session.accessToken);
    await preferences.setData(
      AppConstants.refreshTokenKey,
      session.refreshToken,
    );
    await preferences.setData(
      AppConstants.authRoleKey,
      session.role.storageValue,
    );

    AppPreferencesProxy.syncToken(session.accessToken);
  }

  @override
  AuthModel? getCachedSession() {
    final legacySession = preferences.getModel<AuthModel>(
      AppConstants.authSessionKey,
      AuthModel.fromJson,
    );

    final session = _resolveSession(legacySession);
    AppPreferencesProxy.syncToken(session?.accessToken);
    return session;
  }

  @override
  Future<void> clearSession() async {
    await _authStorage.clearSession();

    await preferences.removeData(AppConstants.authSessionKey);
    await preferences.removeData(AppConstants.authTokenKey);
    await preferences.removeData(AppConstants.refreshTokenKey);
    await preferences.removeData(AppConstants.authRoleKey);

    AppPreferencesProxy.clear();
  }

  AuthModel? _resolveSession(AuthModel? legacySession) {
    final accessToken = _authStorage.getAccessToken();
    final refreshToken = _authStorage.getRefreshToken();
    final userId = _authStorage.getUserId();
    final email = _authStorage.getEmail();
    final roles = _authStorage.getRoles();

    final resolvedAccessToken = accessToken ?? legacySession?.accessToken ?? '';
    final resolvedRefreshToken =
        refreshToken ?? legacySession?.refreshToken ?? '';

    if (resolvedAccessToken.isEmpty && resolvedRefreshToken.isEmpty) {
      return legacySession;
    }

    final resolvedEmail = email ?? legacySession?.email ?? '';
    final resolvedName = (legacySession?.fullName.trim().isNotEmpty ?? false)
        ? legacySession!.fullName
        : _nameFromEmail(resolvedEmail);
    final resolvedRole = roles.isNotEmpty
        ? AuthRoleMapper.fromStorage(roles.first)
        : (legacySession?.role ?? AuthRole.guardian);

    return AuthModel(
      userId: userId ?? legacySession?.userId ?? '',
      fullName: resolvedName,
      email: resolvedEmail,
      role: resolvedRole,
      accessToken: resolvedAccessToken,
      refreshToken: resolvedRefreshToken,
      isProfileComplete: legacySession?.isProfileComplete ?? true,
    );
  }

  String _nameFromEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      return '';
    }
    return trimmed.split('@').first;
  }
}

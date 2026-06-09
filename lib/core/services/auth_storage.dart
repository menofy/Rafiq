import 'package:shared_preferences/shared_preferences.dart';

class AuthStorage {
  static final AuthStorage _instance = AuthStorage._internal();

  SharedPreferences? _prefs;
  Future<void>? _initFuture;

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _accessTokenExpiresKey = 'access_token_expires_utc';
  static const String _userIdKey = 'user_id';
  static const String _emailKey = 'email';
  static const String _rolesKey = 'roles';
  static const String _parentProfileIdKey = 'parent_profile_id';

  factory AuthStorage() => _instance;

  AuthStorage._internal() {
    _initFuture = _initPrefs();
  }

  Future<void> _initPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> ensureReady() async {
    await _initFuture;
  }

  SharedPreferences? get _safePrefs => _prefs;

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String userId,
    required String email,
    required List<String> roles,
    required DateTime accessTokenExpiresAtUtc,
  }) async {
    await ensureReady();

    await _safePrefs!.setString(_accessTokenKey, accessToken);
    await _safePrefs!.setString(_refreshTokenKey, refreshToken);
    await _safePrefs!.setString(
        _accessTokenExpiresKey, accessTokenExpiresAtUtc.toIso8601String());
    await _safePrefs!.setString(_userIdKey, userId);
    await _safePrefs!.setString(_emailKey, email);
    await _safePrefs!.setString(_rolesKey, roles.join(','));
  }

  Future<void> saveAccessToken(String token) async {
    await ensureReady();
    await _safePrefs!.setString(_accessTokenKey, token);
  }

  String? getAccessToken() {
    try {
      return _safePrefs?.getString(_accessTokenKey);
    } catch (_) {
      return null;
    }
  }

  String? getRefreshToken() {
    try {
      return _safePrefs?.getString(_refreshTokenKey);
    } catch (_) {
      return null;
    }
  }

  String? getUserId() {
    try {
      return _safePrefs?.getString(_userIdKey);
    } catch (_) {
      return null;
    }
  }

  String? getEmail() {
    try {
      return _safePrefs?.getString(_emailKey);
    } catch (_) {
      return null;
    }
  }

  List<String> getRoles() {
    try {
      final rolesString = _safePrefs?.getString(_rolesKey);

      if (rolesString == null || rolesString.trim().isEmpty) {
        return [];
      }

      return rolesString
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  DateTime? getAccessTokenExpiresAtUtc() {
    try {
      final expiresString = _safePrefs?.getString(_accessTokenExpiresKey);

      if (expiresString == null || expiresString.isEmpty) {
        return null;
      }

      return DateTime.tryParse(expiresString);
    } catch (_) {
      return null;
    }
  }

  bool get isAccessTokenExpired {
    final expiresAt = getAccessTokenExpiresAtUtc();
    if (expiresAt == null) return true;
    return DateTime.now().isAfter(expiresAt);
  }

  bool hasSession() {
    final token = getAccessToken();
    return token != null && token.isNotEmpty && !isAccessTokenExpired;
  }

  Future<void> saveParentProfileId(String id) async {
    await ensureReady();
    await _safePrefs!.setString(_parentProfileIdKey, id);
  }

  String? getParentProfileId() {
    try {
      return _safePrefs?.getString(_parentProfileIdKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    await ensureReady();

    await _safePrefs!.remove(_accessTokenKey);
    await _safePrefs!.remove(_refreshTokenKey);
    await _safePrefs!.remove(_accessTokenExpiresKey);
    await _safePrefs!.remove(_userIdKey);
    await _safePrefs!.remove(_emailKey);
    await _safePrefs!.remove(_rolesKey);
    await _safePrefs!.remove(_parentProfileIdKey);
  }

  bool hasRole(String role) {
    final normalizedRole = role.trim().toLowerCase();
    return getRoles().any((r) => r.toLowerCase() == normalizedRole);
  }

  bool hasAnyRole(List<String> roles) {
    return roles.any(hasRole);
  }

  bool hasAllRoles(List<String> roles) {
    return roles.every(hasRole);
  }

  Duration? getSessionExpirationDuration() {
    final expiresAt = getAccessTokenExpiresAtUtc();
    if (expiresAt == null) return null;

    final duration = expiresAt.difference(DateTime.now());
    return duration.isNegative ? Duration.zero : duration;
  }

  bool shouldRefreshToken() {
    final duration = getSessionExpirationDuration();
    if (duration == null) return true;
    return duration.inMinutes < 5;
  }
}

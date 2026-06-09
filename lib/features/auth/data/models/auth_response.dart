class AuthResponse {
  final String userId;
  final String email;
  final String fullName;
  final List<String> roles;
  final bool requiresPasswordChange;
  final String accessToken;
  final String refreshToken;
  final DateTime accessTokenExpiresAtUtc;

  AuthResponse({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.roles,
    required this.requiresPasswordChange,
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenExpiresAtUtc,
  });

  /// Backward-compatible computed field for parts of the app still using
  /// second-based expiry.
  int get accessTokenExpiresInSeconds {
    final seconds =
        accessTokenExpiresAtUtc.difference(DateTime.now().toUtc()).inSeconds;
    return seconds < 0 ? 0 : seconds;
  }

  bool get hasUsableTokens => accessToken.isNotEmpty && refreshToken.isNotEmpty;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final email = json['email']?.toString() ?? '';
    final expiresAt = _parseExpiry(json);

    return AuthResponse(
      userId: json['userId']?.toString() ?? '',
      email: email,
      fullName: json['fullName']?.toString() ?? _nameFromEmail(email),
      roles: List<String>.from((json['roles'] as List?) ?? const []),
      requiresPasswordChange: json['requiresPasswordChange'] as bool? ?? false,
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      accessTokenExpiresAtUtc: expiresAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'email': email,
      'fullName': fullName,
      'roles': roles,
      'requiresPasswordChange': requiresPasswordChange,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'accessTokenExpiresAtUtc': accessTokenExpiresAtUtc.toIso8601String(),
      'accessTokenExpiresInSeconds': accessTokenExpiresInSeconds,
    };
  }

  static DateTime _parseExpiry(Map<String, dynamic> json) {
    final expiresAtRaw = json['accessTokenExpiresAtUtc']?.toString();
    if (expiresAtRaw != null && expiresAtRaw.isNotEmpty) {
      final parsed = DateTime.tryParse(expiresAtRaw);
      if (parsed != null) {
        return parsed.toUtc();
      }
    }

    final expiresIn = json['accessTokenExpiresInSeconds'] as int?;
    if (expiresIn != null) {
      return DateTime.now().toUtc().add(Duration(seconds: expiresIn));
    }

    return DateTime.now().toUtc();
  }

  static String _nameFromEmail(String email) {
    if (email.trim().isEmpty || !email.contains('@')) {
      return '';
    }
    return email.split('@').first;
  }
}

/// Kept for compatibility with older call sites.
class RefreshTokenResponse extends AuthResponse {
  RefreshTokenResponse({
    required super.userId,
    required super.email,
    required super.fullName,
    required super.roles,
    required super.requiresPasswordChange,
    required super.accessToken,
    required super.refreshToken,
    required super.accessTokenExpiresAtUtc,
  });

  factory RefreshTokenResponse.fromJson(Map<String, dynamic> json) {
    final auth = AuthResponse.fromJson(json);
    return RefreshTokenResponse(
      userId: auth.userId,
      email: auth.email,
      fullName: auth.fullName,
      roles: auth.roles,
      requiresPasswordChange: auth.requiresPasswordChange,
      accessToken: auth.accessToken,
      refreshToken: auth.refreshToken,
      accessTokenExpiresAtUtc: auth.accessTokenExpiresAtUtc,
    );
  }
}

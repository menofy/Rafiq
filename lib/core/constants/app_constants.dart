import 'package:rafiq_app/core/config/app_config.dart';
import 'dart:ui';

class AppConstants {
  static const String appName = 'Rafiq';
  static const List<Locale> supportedLocales = [Locale('en'), Locale('ar')];

  static const String localeKey = 'app_locale';
  static const String themeKey = 'app_theme';
  static const String authSessionKey = 'auth_session';
  static const String authTokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String authRoleKey = 'auth_role';
  static const String parentProfileIdKey = 'parent_profile_id';

  // Defaults to mock mode only when no real API base URL was provided.
  // Force either mode with: --dart-define=USE_MOCK_AUTH=true|false
  static const bool useMockAuth = bool.fromEnvironment(
    'USE_MOCK_AUTH',
    defaultValue: !AppConfig.hasExplicitApiBaseUrl,
  );
}

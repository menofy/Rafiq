/// Application configuration for different environments
class AppConfig {
  final String baseUrl;
  final String signalRHubUrl;

  const AppConfig._({
    required this.baseUrl,
    required this.signalRHubUrl,
  });

  /// Default API URL used when no dart-define is provided.
  static const String defaultBaseUrl = 'https://api.example.com/api/v1';

  /// Optional local override inside the codebase when you don't want to pass
  /// dart-defines on every run/build command.
  static const String hardcodedBaseUrl = 'https://rafiqv1.runasp.net/api/v1';

  /// Default SignalR Hub URL
  static const String defaultSignalRHubUrl =
      'https://api.example.com/hubs/chat';

  /// Optional local SignalR override inside the codebase.
  static const String hardcodedSignalRHubUrl =
      'https://rafiqv1.runasp.net/hubs/chat';

  /// Runtime override from:
  /// flutter run --dart-define=API_BASE_URL=https://your-api-host/api/v1
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: hardcodedBaseUrl != '' ? hardcodedBaseUrl : defaultBaseUrl,
  );

  /// Runtime override for SignalR URL:
  /// flutter run --dart-define=SIGNALR_HUB_URL=https://your-host/hubs/chat
  static const String _signalRHubUrlOverride = String.fromEnvironment(
    'SIGNALR_HUB_URL',
    defaultValue: hardcodedSignalRHubUrl,
  );

  /// Optional Google OAuth client ids for Google Sign-In.
  static const String _googleClientIdOverride = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );

  static const String _googleServerClientIdOverride = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  /// Compile-time hint used by other consts.
  static const bool hasExplicitApiBaseUrl = apiBaseUrl != defaultBaseUrl;

  static String get normalizedApiBaseUrl => _normalizeUrl(apiBaseUrl);

  static String get googleClientId => _googleClientIdOverride.trim();

  static String get googleServerClientId =>
      _googleServerClientIdOverride.trim();

  static String? get googleClientIdOrNull =>
      googleClientId.isEmpty ? null : googleClientId;

  static String? get googleServerClientIdOrNull =>
      googleServerClientId.isEmpty ? null : googleServerClientId;

  static String get resolvedSignalRHubUrl {
    final manualOverride = _signalRHubUrlOverride.trim();
    if (manualOverride.isNotEmpty) {
      return _normalizeUrl(manualOverride);
    }

    if (!isApiConfigured) {
      return '';
    }

    return _deriveSignalRHubUrl(normalizedApiBaseUrl);
  }

  /// True only when API_BASE_URL is overridden with real backend URL.
  static bool get isApiConfigured =>
      hasExplicitApiBaseUrl && normalizedApiBaseUrl.isNotEmpty;

  /// Development environment configuration
  static AppConfig get development => AppConfig._(
        baseUrl: normalizedApiBaseUrl,
        signalRHubUrl: resolvedSignalRHubUrl,
      );

  /// Staging environment configuration
  static AppConfig get staging => AppConfig._(
        baseUrl: normalizedApiBaseUrl,
        signalRHubUrl: resolvedSignalRHubUrl,
      );

  /// Production environment configuration
  static AppConfig get production => AppConfig._(
        baseUrl: normalizedApiBaseUrl,
        signalRHubUrl: resolvedSignalRHubUrl,
      );

  /// Current active configuration - default is development
  static AppConfig get current => development;

  static String _normalizeUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  static String _deriveSignalRHubUrl(String baseUrl) {
    final normalized = _normalizeUrl(baseUrl);
    if (normalized.isEmpty) {
      return '';
    }

    final root = normalized
        .replaceFirst(RegExp(r'/api/v1$', caseSensitive: false), '')
        .replaceFirst(RegExp(r'/api$', caseSensitive: false), '');

    return '$root/hubs/chat';
  }
}

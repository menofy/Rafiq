import 'package:rafiq_app/core/config/app_config.dart';

class EndpointConstants {
  static String get baseUrl => AppConfig.current.baseUrl;

  static const String login = '/Auth/login';
  static const String refreshToken = '/Auth/refresh-token';
  static const String registerParent = '/Auth/register/parent';
  static const String registerSpecialist = '/Auth/register/specialist';

  static const String adminDashboard = '/admin/dashboard';
  static const String parentDashboard = '/parent/dashboard';
  static const String specialistDashboard = '/specialist/dashboard';
}

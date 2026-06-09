import 'package:dio/dio.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';

class DashboardsService {
  final ApiClient _apiClient;

  DashboardsService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<Map<String, dynamic>> getAdminDashboard() async {
    return _getMap('/Admin/dashboard');
  }

  Future<Map<String, dynamic>> getParentDashboard() async {
    return _getMap('/parent/dashboard');
  }

  Future<Map<String, dynamic>> getSpecialistDashboard() async {
    return _getMap('/Specialist/dashboard');
  }

  Future<Map<String, dynamic>> getChildDashboard({
    required String childId,
  }) async {
    return _getMap('/Children/$childId/dashboard');
  }

  Future<Map<String, dynamic>> _getMap(String path) async {
    try {
      return await _apiClient.get<Map<String, dynamic>>(
        path,
        fromJson: (json) {
          if (json is Map<String, dynamic>) return json;
          if (json is Map) return json.cast<String, dynamic>();
          return <String, dynamic>{};
        },
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}

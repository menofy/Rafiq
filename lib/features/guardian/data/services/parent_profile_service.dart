import 'package:dio/dio.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';

class ParentProfileService {
  final ApiClient _apiClient;

  ParentProfileService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<String> getParentUserIdByProfileId({
    required String parentProfileId,
  }) async {
    try {
      return await _apiClient.get<String>(
        '/parent/profile/$parentProfileId',
        fromJson: (json) {
          final map = json as Map<String, dynamic>;
          return map['userId']?.toString() ?? '';
        },
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}

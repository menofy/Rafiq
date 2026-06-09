import 'package:dio/dio.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';

class SpecialistProfileService {
  final ApiClient _apiClient;

  SpecialistProfileService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<String?> getProfileImageUrl() async {
    try {
      return await _apiClient.get<String?>(
        '/Specialist/profile-image',
        fromJson: (json) {
          if (json == null) return null;

          if (json is String) return json;

          if (json is Map<String, dynamic>) {
            return json['url']?.toString() ??
                json['imageUrl']?.toString() ??
                json['fileUrl']?.toString();
          }

          return null;
        },
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> updateProfileImage({required String mediaId}) async {
    try {
      await _apiClient.put<void>(
        '/Specialist/profile-image',
        data: {'mediaId': mediaId},
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> deleteProfileImage() async {
    try {
      await _apiClient.delete<void>('/Specialist/profile-image');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<SpecialistListItem> getSpecialistByProfileId({
    required String specialistProfileId,
  }) async {
    try {
      return await _apiClient.get<SpecialistListItem>(
        '/specialist/profile/$specialistProfileId',
        fromJson: (json) =>
            SpecialistListItem.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}

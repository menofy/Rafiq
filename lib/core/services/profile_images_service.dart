import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/media/profile_image.dart';

class ProfileImagesService {
  final ApiClient _apiClient;

  ProfileImagesService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<ProfileImage> getParentProfileImage() => _getProfileImage(
        primaryPath: '/ProfileImages/parent',
        fallbackPath: '/Parent/profile-image',
      );

  Future<void> setParentProfileImage({required String mediaId}) =>
      _setProfileImage(
        primaryPath: '/ProfileImages/parent',
        fallbackPath: '/Parent/profile-image',
        mediaId: mediaId,
      );

  Future<void> deleteParentProfileImage() => _deleteProfileImage(
        primaryPath: '/ProfileImages/parent',
        fallbackPath: '/Parent/profile-image',
      );

  Future<ProfileImage> getSpecialistProfileImage() => _getProfileImage(
        primaryPath: '/ProfileImages/specialist',
        fallbackPath: '/Specialist/profile-image',
      );

  Future<void> setSpecialistProfileImage({required String mediaId}) =>
      _setProfileImage(
        primaryPath: '/ProfileImages/specialist',
        fallbackPath: '/Specialist/profile-image',
        mediaId: mediaId,
      );

  Future<void> deleteSpecialistProfileImage() => _deleteProfileImage(
        primaryPath: '/ProfileImages/specialist',
        fallbackPath: '/Specialist/profile-image',
      );

  Future<ProfileImage> getChildProfileImage({required String childId}) =>
      _getProfileImage(
        primaryPath: '/ProfileImages/child/$childId',
        fallbackPath: '/Children/$childId/profile-image',
      );

  Future<void> setChildProfileImage({
    required String childId,
    required String mediaId,
  }) =>
      _setProfileImage(
        primaryPath: '/ProfileImages/child/$childId',
        fallbackPath: '/Children/$childId/profile-image',
        mediaId: mediaId,
      );

  Future<void> deleteChildProfileImage({required String childId}) =>
      _deleteProfileImage(
        primaryPath: '/ProfileImages/child/$childId',
        fallbackPath: '/Children/$childId/profile-image',
      );

  Future<ProfileImage> _getProfileImage({
    required String primaryPath,
    String? fallbackPath,
  }) async {
    try {
      return await _apiClient.get<ProfileImage>(
        primaryPath,
        fromJson: (json) => ProfileImage.fromJson(json as Map<String, dynamic>),
      );
    } on ApiError catch (error) {
      if (fallbackPath == null || !_shouldTryLegacyFallback(error)) {
        rethrow;
      }

      return _apiClient.get<ProfileImage>(
        fallbackPath,
        fromJson: (json) => ProfileImage.fromJson(json as Map<String, dynamic>),
      );
    }
  }

  Future<void> _setProfileImage({
    required String primaryPath,
    String? fallbackPath,
    required String mediaId,
  }) async {
    try {
      await _apiClient.post<void>(
        primaryPath,
        data: {'mediaId': mediaId},
      );
    } on ApiError catch (error) {
      if (fallbackPath == null || !_shouldTryLegacyFallback(error)) {
        rethrow;
      }

      await _apiClient.put<void>(
        fallbackPath,
        data: {'mediaId': mediaId},
      );
    }
  }

  Future<void> _deleteProfileImage({
    required String primaryPath,
    String? fallbackPath,
  }) async {
    try {
      await _apiClient.delete<void>(primaryPath);
    } on ApiError catch (error) {
      if (fallbackPath == null || !_shouldTryLegacyFallback(error)) {
        rethrow;
      }

      await _apiClient.delete<void>(fallbackPath);
    }
  }

  bool _shouldTryLegacyFallback(ApiError error) {
    return error.status == 404 || error.status == 405;
  }
}

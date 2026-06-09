import 'package:dio/dio.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/paged_result.dart';

class ChildrenService {
  final ApiClient _apiClient;

  ChildrenService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<PagedResult<Child>> getChildren({
    int pageNumber = 1,
    int pageSize = 20,
    String? search,
    String? parentProfileId,
    String? specialistProfileId,
  }) async {
    try {
      return await _apiClient.get<PagedResult<Child>>(
        '/Children',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (search != null && search.trim().isNotEmpty) 'search': search,
          if (parentProfileId != null && parentProfileId.trim().isNotEmpty)
            'parentProfileId': parentProfileId,
          if (specialistProfileId != null &&
              specialistProfileId.trim().isNotEmpty)
            'specialistProfileId': specialistProfileId,
        },
        fromJson: (json) => PagedResult.fromJson(
          json as Map<String, dynamic>,
          (itemJson) => Child.fromJson(itemJson),
        ),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Child> getChildById({required String childId}) async {
    try {
      return await _apiClient.get<Child>(
        '/Children/$childId',
        fromJson: (json) => Child.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Child> createChild({
    required String fullName,
    required String dateOfBirth,
    required int genderValue,
    String? diagnosis,
    String? parentProfileId,
  }) async {
    try {
      return await _apiClient.post<Child>(
        '/Children',
        data: {
          'fullName': fullName,
          'dateOfBirth': dateOfBirth,
          'gender': genderValue,
          if (diagnosis != null && diagnosis.trim().isNotEmpty)
            'diagnosis': diagnosis,
          if (parentProfileId != null && parentProfileId.trim().isNotEmpty)
            'parentProfileId': parentProfileId,
        },
        fromJson: (json) => Child.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Child> updateChild({
    required String childId,
    String? fullName,
    String? dateOfBirth,
    int? genderValue,
    String? diagnosis,
    String? specialistProfileId,
  }) async {
    try {
      final body = <String, dynamic>{};

      if (fullName != null && fullName.trim().isNotEmpty) {
        body['fullName'] = fullName;
      }
      if (dateOfBirth != null && dateOfBirth.trim().isNotEmpty) {
        body['dateOfBirth'] = dateOfBirth;
      }
      if (genderValue != null) {
        body['gender'] = genderValue;
      }
      if (diagnosis != null && diagnosis.trim().isNotEmpty) {
        body['diagnosis'] = diagnosis;
      }
      if (specialistProfileId != null &&
          specialistProfileId.trim().isNotEmpty) {
        body['specialistProfileId'] = specialistProfileId;
      }

      return await _apiClient.put<Child>(
        '/Children/$childId',
        data: body,
        fromJson: (json) => Child.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> deleteChild({required String childId}) async {
    try {
      await _apiClient.delete<void>('/Children/$childId');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> assignSpecialist({
    required String childId,
    required String specialistProfileId,
  }) async {
    try {
      await _apiClient.put<void>(
        '/Children/$childId/specialist',
        data: {
          'specialistProfileId': specialistProfileId,
        },
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> unassignSpecialist({required String childId}) async {
    try {
      await _apiClient.delete<void>('/Children/$childId/specialist');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}

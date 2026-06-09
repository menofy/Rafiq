import 'package:dio/dio.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/session.dart';
import 'package:rafiq_app/core/models/paged_result.dart';

class SessionsService {
  final ApiClient _apiClient;

  SessionsService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<Session> startSession({
    required String childId,
    required String exerciseId,
    String? treatmentPlanExerciseId,
    String? notes,
  }) async {
    try {
      return await _apiClient.post<Session>(
        '/Sessions/start',
        data: {
          'childId': childId,
          'exerciseId': exerciseId,
          if (treatmentPlanExerciseId != null &&
              treatmentPlanExerciseId.trim().isNotEmpty)
            'treatmentPlanExerciseId': treatmentPlanExerciseId,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes,
        },
        fromJson: (json) => Session.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Session> submitSessionVideo({
    required String sessionId,
    required String mediaId,
    String? notes,
  }) async {
    try {
      return await _apiClient.post<Session>(
        '/Sessions/$sessionId/submit-video',
        data: {
          'mediaId': mediaId,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes,
        },
        fromJson: (json) => Session.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Session> getSessionById({required String sessionId}) async {
    try {
      return await _apiClient.get<Session>(
        '/Sessions/$sessionId',
        fromJson: (json) => Session.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<PagedResult<Session>> getSessionsByChild({
    required String childId,
    int pageNumber = 1,
    int pageSize = 20,
    String? status,
  }) async {
    try {
      return await _apiClient.get<PagedResult<Session>>(
        '/Sessions/child/$childId',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (status != null && status.trim().isNotEmpty) 'status': status,
        },
        fromJson: (json) => PagedResult.fromJson(
          json as Map<String, dynamic>,
          (itemJson) => Session.fromJson(itemJson),
        ),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> completeSession({required String sessionId}) async {
    try {
      await _apiClient.post<void>('/Sessions/$sessionId/complete');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> cancelSession({required String sessionId}) async {
    try {
      await _apiClient.post<void>('/Sessions/$sessionId/cancel');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}

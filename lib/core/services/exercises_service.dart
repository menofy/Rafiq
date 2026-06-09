import 'package:dio/dio.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/exercises/exercise.dart';
import 'package:rafiq_app/core/models/paged_result.dart';

class ExercisesService {
  final ApiClient _apiClient;

  ExercisesService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<PagedResult<Exercise>> getExercises({
    int pageNumber = 1,
    int pageSize = 20,
    String? search,
    String? exerciseType,
    bool? isActive,
  }) async {
    try {
      return await _apiClient.get<PagedResult<Exercise>>(
        '/Exercises',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (search != null && search.trim().isNotEmpty) 'search': search,
          if (exerciseType != null && exerciseType.trim().isNotEmpty)
            'exerciseType': exerciseType,
          if (isActive != null) 'isActive': isActive,
        },
        fromJson: (json) => PagedResult.fromJson(
          json as Map<String, dynamic>,
          (itemJson) => Exercise.fromJson(itemJson),
        ),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Exercise> getExerciseById({required String exerciseId}) async {
    try {
      return await _apiClient.get<Exercise>(
        '/Exercises/$exerciseId',
        fromJson: (json) => Exercise.fromJson(json as Map<String, dynamic>),
      );
    } catch (e) {
      // Fallback: If getting a specific exercise ID fails (e.g. due to 405 Method Not Allowed),
      // we fetch the list of all exercises and look up the exercise ID from the list.
      try {
        final pagedResult = await getExercises(
          pageNumber: 1,
          pageSize: 200,
        );
        final matched = pagedResult.items.firstWhere(
          (exercise) => exercise.id.toString() == exerciseId,
        );
        return matched;
      } catch (_) {
        // If fallback also fails, throw original exception/error
        if (e is DioException) {
          throw ApiError.fromDioException(e);
        }
        rethrow;
      }
    }
  }

  Future<Exercise> createExercise({
    required String name,
    required String exerciseType,
    String? description,
    required String mediaId,
  }) async {
    try {
      return await _apiClient.post<Exercise>(
        '/Exercises',
        data: {
          'name': name.trim(),
          'exerciseType': exerciseType.trim(),
          if (description != null && description.trim().isNotEmpty)
            'description': description,
          'mediaId': mediaId,
        },
        fromJson: (json) => Exercise.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Exercise> updateExercise({
    required String exerciseId,
    String? name,
    String? exerciseType,
    String? description,
    String? mediaId,
    bool? isActive,
  }) async {
    try {
      final body = <String, dynamic>{};

      if (name != null && name.trim().isNotEmpty) body['name'] = name.trim();
      if (exerciseType != null && exerciseType.trim().isNotEmpty) {
        body['exerciseType'] = exerciseType.trim();
      }
      if (description != null && description.trim().isNotEmpty) {
        body['description'] = description;
      }
      if (mediaId != null && mediaId.trim().isNotEmpty) {
        body['mediaId'] = mediaId;
      }
      if (isActive != null) {
        body['isActive'] = isActive;
      }

      return await _apiClient.put<Exercise>(
        '/Exercises/$exerciseId',
        data: body,
        fromJson: (json) => Exercise.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> deleteExercise({required String exerciseId}) async {
    try {
      await _apiClient.delete<void>('/Exercises/$exerciseId');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Exercise> toggleExerciseStatus({
    required String exerciseId,
    required bool isActive,
  }) async {
    try {
      return await _apiClient.put<Exercise>(
        '/Exercises/$exerciseId',
        data: {
          'isActive': isActive,
        },
        fromJson: (json) => Exercise.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}

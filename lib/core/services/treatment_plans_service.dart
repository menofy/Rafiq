import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/treatment/treatment_plan.dart';
import 'package:rafiq_app/core/models/treatment/treatment_plan_exercise_create_item.dart';
import 'package:rafiq_app/core/models/paged_result.dart';

class TreatmentPlansService {
  final ApiClient _apiClient;

  TreatmentPlansService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<PagedResult<TreatmentPlan>> getTreatmentPlansByChild({
    required String childId,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      return await _apiClient.get<PagedResult<TreatmentPlan>>(
        '/TreatmentPlans/child/$childId',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
        },
        fromJson: (json) => PagedResult.fromJson(
          json as Map<String, dynamic>,
          (itemJson) => TreatmentPlan.fromJson(itemJson),
        ),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<TreatmentPlan> getTreatmentPlanById({
    required String treatmentPlanId,
  }) async {
    try {
      return await _apiClient.get<TreatmentPlan>(
        '/TreatmentPlans/$treatmentPlanId',
        fromJson: (json) =>
            TreatmentPlan.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<TreatmentPlan> createTreatmentPlan({
    required String childId,
    required String title,
    String? notes,
    required DateTime startDate,
    required DateTime endDate,
    required List<TreatmentPlanExerciseCreateItem> exercises,
  }) async {
    // Validate exercises before sending to backend
    final validExercises = _validateExercises(exercises);

    try {
      return await _apiClient.post<TreatmentPlan>(
        '/TreatmentPlans',
        data: {
          'childId': childId,
          'title': title.trim(),
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes,
          'startDate': _toDateOnly(startDate),
          'endDate': _toDateOnly(endDate),
          'exercises': validExercises.map((e) => e.toJson()).toList(),
        },
        fromJson: (json) =>
            TreatmentPlan.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<TreatmentPlan> updateTreatmentPlan({
    required String treatmentPlanId,
    String? title,
    String? notes,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    List<TreatmentPlanExerciseCreateItem>? exercises,
  }) async {
    try {
      final body = <String, dynamic>{};

      if (title != null && title.trim().isNotEmpty) {
        body['title'] = title.trim();
      }
      if (notes != null && notes.trim().isNotEmpty) body['notes'] = notes;
      if (startDate != null) body['startDate'] = _toDateOnly(startDate);
      if (endDate != null) body['endDate'] = _toDateOnly(endDate);
      if (isActive != null) body['isActive'] = isActive;
      if (exercises != null && exercises.isNotEmpty) {
        final validExercises = _validateExercises(exercises);
        body['exercises'] = validExercises.map((e) => e.toJson()).toList();
      }

      return await _apiClient.put<TreatmentPlan>(
        '/TreatmentPlans/$treatmentPlanId',
        data: body,
        fromJson: (json) =>
            TreatmentPlan.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> deleteTreatmentPlan({
    required String treatmentPlanId,
  }) async {
    try {
      await _apiClient.delete<void>('/TreatmentPlans/$treatmentPlanId');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<TreatmentPlan> toggleTreatmentPlanStatus({
    required String treatmentPlanId,
    required bool isActive,
  }) async {
    try {
      return await _apiClient.put<TreatmentPlan>(
        '/TreatmentPlans/$treatmentPlanId',
        data: {
          'isActive': isActive,
        },
        fromJson: (json) =>
            TreatmentPlan.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  /// Validate exercise list before sending to backend.
  /// Filters out entries with empty or non-numeric exerciseId and ensures
  /// at least one valid exercise remains.
  List<TreatmentPlanExerciseCreateItem> _validateExercises(
    List<TreatmentPlanExerciseCreateItem> exercises,
  ) {
    final valid = exercises
        .where((e) =>
            e.exerciseId.trim().isNotEmpty &&
            int.tryParse(e.exerciseId) != null &&
            int.tryParse(e.exerciseId)! > 0)
        .toList();

    if (valid.isEmpty) {
      throw ApiError(
        title: 'لا توجد تمارين صالحة',
        status: 400,
        errors: ['يجب تحديد تمرين واحد نشط على الأقل لإنشاء خطة علاجية.'],
      );
    }

    if (kDebugMode) {
      debugPrint(
          '✅ [TreatmentPlans] Validated ${valid.length} exercises (filtered from ${exercises.length})');
    }

    return valid;
  }

  String _toDateOnly(DateTime value) =>
      value.toUtc().toIso8601String().split('T').first;
}

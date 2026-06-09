import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/core/models/paged_result.dart';

class MedicalReportsService {
  final ApiClient _apiClient;

  MedicalReportsService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Map<String, dynamic> _buildMedicalReportPayload(
    MedicalReport report, {
    String? childId,
    String? mediaId,
    String? uploadedByUserId,
    String? notes,
    DateTime? createdAtUtc,
  }) {
    final resolvedChildId = childId?.trim();
    final resolvedMediaId = mediaId?.trim();
    final resolvedUploadedByUserId = uploadedByUserId?.trim();

    return {
      'id': report.id,
      'childId': resolvedChildId != null && resolvedChildId.isNotEmpty
          ? resolvedChildId
          : report.childId,
      'mediaId': resolvedMediaId != null && resolvedMediaId.isNotEmpty
          ? resolvedMediaId
          : report.mediaId,
      'uploadedByUserId': resolvedUploadedByUserId != null &&
              resolvedUploadedByUserId.isNotEmpty
          ? resolvedUploadedByUserId
          : report.uploadedByUserId,
      'notes': notes ?? report.notes,
      'createdAtUtc':
          (createdAtUtc ?? report.createdAtUtc).toUtc().toIso8601String(),
    };
  }

  Future<PagedResult<MedicalReport>> getMedicalReportsByChild({
    required String childId,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      return await _apiClient.get<PagedResult<MedicalReport>>(
        '/MedicalReports/child/$childId',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
        },
        fromJson: (json) => PagedResult.fromJson(
          json as Map<String, dynamic>,
          (itemJson) => MedicalReport.fromJson(itemJson),
        ),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<MedicalReport> getMedicalReportById({required String reportId}) async {
    try {
      return await _apiClient.get<MedicalReport>(
        '/MedicalReports/$reportId',
        fromJson: (json) =>
            MedicalReport.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<MedicalReport> createMedicalReport({
    required String childId,
    required String mediaId,
    String? notes,
  }) async {
    try {
      return await _apiClient.post<MedicalReport>(
        '/MedicalReports',
        data: {
          'childId': childId,
          'mediaId': mediaId,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes,
        },
        fromJson: (json) =>
            MedicalReport.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      debugPrint('CREATE REPORT STATUS => ${e.response?.statusCode}');
      debugPrint('CREATE REPORT DATA => ${e.response?.data}');
      throw ApiError.fromDioException(e);
    }
  }

  Future<MedicalReport> updateMedicalReport({
    required String reportId,
    String? childId,
    String? mediaId,
    String? uploadedByUserId,
    String? notes,
    DateTime? createdAtUtc,
  }) async {
    try {
      final currentReport = await getMedicalReportById(reportId: reportId);
      final body = _buildMedicalReportPayload(
        currentReport,
        childId: childId,
        mediaId: mediaId,
        uploadedByUserId: uploadedByUserId,
        notes: notes,
        createdAtUtc: createdAtUtc,
      );

      return await _apiClient.put<MedicalReport>(
        '/MedicalReports/$reportId',
        data: body,
        fromJson: (json) =>
            MedicalReport.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> deleteMedicalReport({required String reportId}) async {
    try {
      final currentReport = await getMedicalReportById(reportId: reportId);
      final body = _buildMedicalReportPayload(currentReport);

      await _apiClient.delete<void>(
        '/MedicalReports/$reportId',
        data: body,
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<String> getMedicalReportDownloadUrl({required String reportId}) async {
    try {
      return await _apiClient.get<String>(
        '/MedicalReports/$reportId/download',
        fromJson: (json) {
          if (json is String) return json;

          if (json is Map<String, dynamic>) {
            return json['url']?.toString() ??
                json['downloadUrl']?.toString() ??
                json['fileUrl']?.toString() ??
                '';
          }

          return '';
        },
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}

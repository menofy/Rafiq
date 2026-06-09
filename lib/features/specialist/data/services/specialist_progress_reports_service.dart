import 'package:dio/dio.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/reports/progress_report.dart';
import 'package:rafiq_app/core/models/paged_result.dart';

class ProgressReportsService {
  final ApiClient _apiClient;

  ProgressReportsService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<ProgressReport> generateProgressReport({
    required String childId,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    try {
      return await _apiClient.post<ProgressReport>(
        '/ProgressReports/generate',
        data: {
          'childId': childId,
          'fromDate': _toDateOnly(fromDate),
          'toDate': _toDateOnly(toDate),
        },
        fromJson: (json) =>
            ProgressReport.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<PagedResult<ProgressReport>> getProgressReportsByChild({
    required String childId,
    int pageNumber = 1,
    int pageSize = 20,
    String? fromDate,
    String? toDate,
  }) async {
    try {
      return await _apiClient.get<PagedResult<ProgressReport>>(
        '/ProgressReports/child/$childId',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (fromDate != null && fromDate.trim().isNotEmpty)
            'fromDate': fromDate,
          if (toDate != null && toDate.trim().isNotEmpty) 'toDate': toDate,
        },
        fromJson: (json) => PagedResult.fromJson(
          json as Map<String, dynamic>,
          (itemJson) => ProgressReport.fromJson(itemJson),
        ),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<ProgressReport> getProgressReportById({
    required String reportId,
  }) async {
    try {
      return await _apiClient.get<ProgressReport>(
        '/ProgressReports/$reportId',
        fromJson: (json) =>
            ProgressReport.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<String> getProgressReportDownloadUrl({
    required String reportId,
  }) async {
    try {
      return await _apiClient.get<String>(
        '/ProgressReports/$reportId/download',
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

  String _toDateOnly(DateTime value) {
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/models/media/media.dart';
import 'package:rafiq_app/core/models/paged_result.dart';

typedef UploadProgressCallback = void Function(int sent, int total);

class MediaService {
  final ApiClient _apiClient;

  MediaService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<Media> uploadVideo({
    required File file,
    required MediaCategory category,
    String? childId,
    String? description,
    UploadProgressCallback? onProgress,
  }) async {
    return _uploadMultipart(
      endpoint: '/Media/upload/video',
      file: file,
      category: category,
      childId: childId,
      description: description,
      onProgress: onProgress,
    );
  }

  Future<Media> uploadImage({
    required File file,
    required MediaCategory category,
    String? childId,
    String? description,
    UploadProgressCallback? onProgress,
  }) async {
    return _uploadMultipart(
      endpoint: '/Media/upload/image',
      file: file,
      category: category,
      childId: childId,
      description: description,
      onProgress: onProgress,
    );
  }

  Future<Media> uploadFile({
    required File file,
    required MediaCategory category,
    String? childId,
    String? description,
    UploadProgressCallback? onProgress,
  }) async {
    return _uploadMultipart(
      endpoint: '/Media/upload',
      file: file,
      category: category,
      childId: childId,
      description: description,
      onProgress: onProgress,
    );
  }

  Future<void> deleteMedia({required String mediaId}) async {
    try {
      await _apiClient.delete<void>('/Media/$mediaId');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Media> getMediaById({required String mediaId}) async {
    try {
      return await _apiClient.get<Media>(
        '/Media/$mediaId',
        fromJson: (json) => Media.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<PagedResult<Media>> getPagedMedia({
    int pageNumber = 1,
    int pageSize = 20,
    String? category,
  }) async {
    try {
      return await _apiClient.get<PagedResult<Media>>(
        '/Media',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (category != null && category.trim().isNotEmpty)
            'category': category,
        },
        fromJson: (json) => PagedResult.fromJson(
          json as Map<String, dynamic>,
          (itemJson) => Media.fromJson(itemJson),
        ),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<PagedResult<Media>> getMySessionVideos({
    required String childId,
    int pageNumber = 1,
    int pageSize = 20,
    String? search,
  }) async {
    try {
      return await _apiClient.get<PagedResult<Media>>(
        '/Media/my-session-videos',
        queryParameters: {
          'childId': childId,
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (search != null && search.trim().isNotEmpty) 'search': search,
        },
        fromJson: (json) => PagedResult.fromJson(
          json as Map<String, dynamic>,
          (itemJson) => Media.fromJson(itemJson),
        ),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Media> _uploadMultipart({
    required String endpoint,
    required File file,
    required MediaCategory category,
    String? childId,
    String? description,
    UploadProgressCallback? onProgress,
  }) async {
    try {
      if (!await file.exists()) {
        throw ApiError(
          title: 'File Not Found',
          status: 400,
          errors: const ['The file to upload does not exist'],
        );
      }

      // The backend rejects childId for profile images because the
      // relation is created later through ProfileImages endpoints.
      final resolvedChildId =
          category == MediaCategory.profileImage ? null : childId?.trim();

      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split(Platform.pathSeparator).last,
        ),
        'category': category.value,
        if (description != null && description.trim().isNotEmpty)
          'description': description,
        if (resolvedChildId != null && resolvedChildId.isNotEmpty)
          'childId': resolvedChildId,
      });

      return await _apiClient.upload<Media>(
        endpoint,
        formData: formData,
        onSendProgress: (sent, total) => onProgress?.call(sent, total),
        fromJson: (json) => Media.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      debugPrint('UPLOAD DIO STATUS => ${e.response?.statusCode}');
      debugPrint('UPLOAD DIO DATA => ${e.response?.data}');
      throw ApiError.fromDioException(e);
    }
  }

  static bool isFileSizeValid({
    required int fileSizeInBytes,
    required FileUploadLimit limit,
  }) {
    return fileSizeInBytes <= limit.maxSizeInBytes;
  }

  static bool isMimeTypeValid({
    required String mimeType,
    required FileUploadLimit limit,
  }) {
    return limit.isAllowedMimeType(mimeType);
  }

  static String formatFileSize(int fileSizeInBytes) {
    final sizeInMb = fileSizeInBytes / (1024 * 1024);
    return '${sizeInMb.toStringAsFixed(2)} MB';
  }
}

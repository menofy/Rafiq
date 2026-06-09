import 'package:dio/dio.dart';

/// Represents API error response from backend.
///
/// Backend error format:
/// ```json
/// {
///   "title": "string",
///   "status": 400,
///   "errors": ["string"]
/// }
/// ```
class ApiError implements Exception {
  final String title;
  final int status;
  final List<String> errors;

  ApiError({
    required this.title,
    required this.status,
    required this.errors,
  });

  /// Create ApiError from HTTP response
  factory ApiError.fromResponse(Response response) {
    try {
      final rawData = response.data;

      if (rawData == null) {
        return ApiError(
          title: 'Error',
          status: response.statusCode ?? 500,
          errors: ['An error occurred'],
        );
      }

      if (rawData is String) {
        final message = rawData.trim().isEmpty ? 'An error occurred' : rawData;
        return ApiError(
          title: 'Error',
          status: response.statusCode ?? 500,
          errors: [message],
        );
      }

      if (rawData is List) {
        return ApiError(
          title: 'Error',
          status: response.statusCode ?? 500,
          errors: rawData.map((e) => e.toString()).toList(),
        );
      }

      final data = rawData as Map<String, dynamic>?;

      if (data == null) {
        return ApiError(
          title: 'Error',
          status: response.statusCode ?? 500,
          errors: ['An error occurred'],
        );
      }

      final title = data['title'] as String? ?? 'Error';
      final status = data['status'] as int? ?? response.statusCode ?? 500;

      final errorsList = <String>[];
      final errors = data['errors'];

      if (errors is List) {
        errorsList.addAll(
          errors.map((e) => e.toString()).toList(),
        );
      } else if (errors is Map) {
        for (final entry in errors.entries) {
          final fieldName = entry.key.toString();
          final fieldValue = entry.value;

          if (fieldValue is List) {
            errorsList.addAll(
              fieldValue.map((item) => '$fieldName: ${item.toString()}'),
            );
          } else if (fieldValue != null) {
            errorsList.add('$fieldName: ${fieldValue.toString()}');
          }
        }
      } else if (errors is String) {
        errorsList.add(errors);
      }

      // Fallback to title if no errors provided
      if (errorsList.isEmpty) {
        errorsList.add(title);
      }

      return ApiError(
        title: title,
        status: status,
        errors: errorsList,
      );
    } catch (_) {
      return ApiError(
        title: 'Error',
        status: response.statusCode ?? 500,
        errors: ['An unexpected error occurred'],
      );
    }
  }

  /// Create ApiError from DioException
  factory ApiError.fromDioException(DioException dioException) {
    if (dioException.response != null) {
      return ApiError.fromResponse(dioException.response!);
    }

    final fallbackMessage = switch (dioException.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'انتهت مهلة الاتصال بالخادم.',
      DioExceptionType.connectionError => 'تعذر الاتصال بالخادم.',
      DioExceptionType.cancel => 'تم إلغاء الطلب.',
      _ => dioException.message ?? 'حدث خطأ غير متوقع أثناء الاتصال بالخادم.',
    };

    return ApiError(
      title: dioException.type.toString(),
      status: dioException.response?.statusCode ?? 0,
      errors: [fallbackMessage],
    );
  }

  /// Convert to JSON representation
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'status': status,
      'errors': errors,
    };
  }

  /// Get formatted error message for display to user
  String getDisplayMessage() {
    if (errors.isNotEmpty) {
      return errors.first;
    }
    return title;
  }

  /// Get all error messages joined with newline
  String getAllErrorsMessage() {
    if (errors.isEmpty) {
      return title;
    }
    return errors.join('\n');
  }

  /// Check if error is authentication related
  bool get isAuthenticationError => status == 401;

  /// Check if error is authorization related
  bool get isAuthorizationError => status == 403;

  /// Check if error is not found
  bool get isNotFound => status == 404;

  /// Check if error is server error
  bool get isServerError => status >= 500;

  /// Check if error is client error
  bool get isClientError => status >= 400 && status < 500;

  /// Check if error is validation error
  bool get isValidationError => status == 400;

  @override
  String toString() => 'ApiError($status): ${getDisplayMessage()}';
}

/// Exception thrown when network connection fails
class NetworkException implements Exception {
  final String message;

  NetworkException(this.message);

  @override
  String toString() => message;
}

/// Exception thrown when request times out
class TimeoutException implements Exception {
  final String message;
  final Duration timeout;

  TimeoutException(this.message, this.timeout);

  @override
  String toString() => message;
}

/// Exception thrown when refresh token operation fails
class RefreshTokenException implements Exception {
  final String message;

  RefreshTokenException(this.message);

  @override
  String toString() => message;
}

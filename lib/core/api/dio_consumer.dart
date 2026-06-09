import 'package:dio/dio.dart';
import 'package:rafiq_app/core/api/exceptions.dart';
import 'package:rafiq_app/core/api/status_code.dart';
import '../constants/endpoint_constants.dart';
import 'api_consumer.dart';
import 'interceptors.dart';

class DioConsumer implements ApiConsumer {
  DioConsumer({required this.client}) {
    client.options
      ..baseUrl = EndpointConstants.baseUrl
      ..responseType = ResponseType.json
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 15);

    client.interceptors.add(AppInterceptors());
  }

  final Dio client;

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await client.get(path, queryParameters: queryParameters);
      return response.data;
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    try {
      final response = await client.post(path, data: body);
      return response.data;
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<dynamic> put(String path, {Map<String, dynamic>? body}) async {
    try {
      final response = await client.put(path, data: body);
      return response.data;
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<dynamic> delete(String path) async {
    try {
      final response = await client.delete(path);
      return response.data;
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  AppException _mapDioException(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const ServerException('انتهت مهلة الاتصال بالخادم.', StatusCode.gatewayTimeout);
    }

    if (error.type == DioExceptionType.connectionError) {
      return const ServerException('تعذر الاتصال بالخادم.', StatusCode.serviceUnavailable);
    }

    final statusCode = error.response?.statusCode ?? StatusCode.internalServerError;
    final message = error.response?.data is Map<String, dynamic>
        ? (error.response?.data['message']?.toString() ?? 'حدث خطأ غير متوقع.')
        : 'حدث خطأ غير متوقع.';

    return ServerException(message, statusCode);
  }
}

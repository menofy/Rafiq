import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/features/auth/data/models/auth_response.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();

  late Dio _dio;
  final AuthStorage _authStorage = AuthStorage();
  bool _isRefreshing = false;

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    _initializeDio();
  }

  void _initializeDio() {
    final baseUrl = AppConfig.current.baseUrl.isNotEmpty
        ? AppConfig.current.baseUrl
        : 'https://api.example.com/api/v1';

    _dio = Dio(
      BaseOptions(
        baseUrl: _normalizeUrl(baseUrl),
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
      ),
    );

    _dio.interceptors.add(_RequestInterceptor(this));
    _dio.interceptors.add(_ResponseInterceptor(this));

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => debugPrint(obj.toString()),
        ),
      );
      debugPrint(
          '🔗 ApiClient initialized with baseUrl: ${_dio.options.baseUrl}');
    }
  }

  void updateBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = _normalizeUrl(newBaseUrl);
    if (kDebugMode) {
      debugPrint('🔄 ApiClient baseUrl updated to: ${_dio.options.baseUrl}');
    }
  }

  Dio get dio => _dio;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);
      return fromJson != null ? fromJson(response.data) : response.data as T;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<T> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return fromJson != null ? fromJson(response.data) : response.data as T;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<T> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return fromJson != null ? fromJson(response.data) : response.data as T;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<T> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return fromJson != null ? fromJson(response.data) : response.data as T;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<T> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return fromJson != null ? fromJson(response.data) : response.data as T;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<T> upload<T>(
    String path, {
    required FormData formData,
    ProgressCallback? onSendProgress,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: formData,
        onSendProgress: onSendProgress,
      );
      return fromJson != null ? fromJson(response.data) : response.data as T;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  ApiError _handleError(DioException error) {
    if (error.response != null) {
      return ApiError.fromResponse(error.response!);
    }

    return ApiError(
      title: error.type.toString(),
      status: error.response?.statusCode ?? 0,
      errors: [error.message ?? 'An unknown error occurred'],
    );
  }

  void _attachToken(RequestOptions options) {
    final token = _authStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = _authStorage.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        await _authStorage.clearSession();
        return false;
      }

      final rawDio = Dio(
        BaseOptions(
          baseUrl: _dio.options.baseUrl,
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 60),
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
      );

      final response = await rawDio.post(
        '/Auth/refresh-token',
        data: {'refreshToken': refreshToken},
      );

      if (response.data is! Map<String, dynamic>) {
        await _authStorage.clearSession();
        return false;
      }

      final authResponse =
          AuthResponse.fromJson(response.data as Map<String, dynamic>);

      if (!authResponse.hasUsableTokens ||
          authResponse.requiresPasswordChange) {
        await _authStorage.clearSession();
        return false;
      }

      await _authStorage.saveSession(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
        userId: authResponse.userId,
        email: authResponse.email,
        roles: authResponse.roles,
        accessTokenExpiresAtUtc: authResponse.accessTokenExpiresAtUtc,
      );

      return true;
    } catch (_) {
      await _authStorage.clearSession();
      return false;
    }
  }

  String _normalizeUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }
}

class _RequestInterceptor extends Interceptor {
  _RequestInterceptor(this.apiClient);

  final ApiClient apiClient;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (apiClient._authStorage.shouldRefreshToken() &&
        !apiClient._isRefreshing) {
      apiClient._isRefreshing = true;
      try {
        await apiClient._refreshToken();
      } catch (_) {
      } finally {
        apiClient._isRefreshing = false;
      }
    }

    apiClient._attachToken(options);
    handler.next(options);
  }
}

class _ResponseInterceptor extends Interceptor {
  _ResponseInterceptor(this.apiClient);

  final ApiClient apiClient;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final requestOptions = err.requestOptions;

    if (requestOptions.path.contains('/Auth/refresh-token')) {
      await apiClient._authStorage.clearSession();
      return handler.next(err);
    }

    if (apiClient._isRefreshing) {
      return handler.next(err);
    }

    apiClient._isRefreshing = true;

    try {
      final refreshed = await apiClient._refreshToken();

      if (refreshed) {
        apiClient._attachToken(requestOptions);
        final response = await apiClient._dio.fetch(requestOptions);
        apiClient._isRefreshing = false;
        return handler.resolve(response);
      } else {
        await apiClient._authStorage.clearSession();
        apiClient._isRefreshing = false;
        return handler.next(err);
      }
    } catch (_) {
      await apiClient._authStorage.clearSession();
      apiClient._isRefreshing = false;
      return handler.next(err);
    }
  }
}

import 'dart:async';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../database/session_secure_store.dart';
import 'api_error.dart';

/// Abstract REST API client interface.
abstract class ApiClient {
  factory ApiClient({
    required AppConfig appConfig,
    required SecureTokenStorage tokenStorage,
    void Function()? onSessionRevoked,
    String? Function()? deviceFingerprintProvider,
    Map<String, String> Function()? extraHeadersProvider,
    HttpClientAdapter? httpClientAdapter,
  }) = DioApiClient;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  });

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  });

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  });

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  });

  Future<Response<T>> uploadFile<T>(
    String path, {
    required String filePath,
    String fieldName = 'file',
    Map<String, dynamic>? extraData,
    CancelToken? cancelToken,
  });

  Dio get dio;
}

/// Concrete Dio-based implementation of [ApiClient] with single-flight
/// token refresh locking, error mapping, and automatic Bearer token injection.
class DioApiClient implements ApiClient {
  final AppConfig appConfig;
  final SecureTokenStorage tokenStorage;
  final void Function()? onSessionRevoked;
  final String? Function()? deviceFingerprintProvider;
  final Map<String, String> Function()? extraHeadersProvider;

  late final Dio _dio;
  late final Dio _refreshDio;

  Completer<DioException?>? _refreshCompleter;

  DioApiClient({
    required this.appConfig,
    required this.tokenStorage,
    this.onSessionRevoked,
    this.deviceFingerprintProvider,
    this.extraHeadersProvider,
    HttpClientAdapter? httpClientAdapter,
  }) {
    final baseOptions = BaseOptions(
      baseUrl: appConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
    );

    _dio = Dio(baseOptions);
    _refreshDio = Dio(baseOptions.copyWith());

    if (httpClientAdapter != null) {
      _dio.httpClientAdapter = httpClientAdapter;
      _refreshDio.httpClientAdapter = httpClientAdapter;
    }

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onError: _onError,
      ),
    );
  }

  @override
  Dio get dio => _dio;

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Inject Bearer token if not explicitly supplied
    if (!options.headers.containsKey('Authorization')) {
      final token = await tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    // Inject device fingerprint if available
    if (deviceFingerprintProvider != null &&
        !options.headers.containsKey('X-Device-Fingerprint')) {
      final fingerprint = deviceFingerprintProvider!();
      if (fingerprint != null && fingerprint.isNotEmpty) {
        options.headers['X-Device-Fingerprint'] = fingerprint;
      }
    }

    // Inject extra headers if configured
    if (extraHeadersProvider != null) {
      final extra = extraHeadersProvider!();
      for (final entry in extra.entries) {
        options.headers.putIfAbsent(entry.key, () => entry.value);
      }
    }

    return handler.next(options);
  }

  bool _isAuthBypassPath(String path) {
    return path.contains('/api/auth/login') ||
        path.contains('/api/auth/register') ||
        path.contains('/api/auth/refresh') ||
        path.contains('/api/auth/google') ||
        path.contains('/api/auth/forgot-password') ||
        path.contains('/api/auth/reset-password');
  }

  Future<void> _onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final isRetry = err.requestOptions.extra['_isRetry'] == true;
    final isUnauthorized = statusCode == 401;

    // Skip auto-refresh for auth bypass endpoints or already retried requests
    if (!isUnauthorized || isRetry || _isAuthBypassPath(err.requestOptions.path)) {
      return handler.next(err);
    }

    // Check if another request has already rotated the access token since this request failed
    final currentStoredToken = await tokenStorage.getAccessToken();
    final requestAuthHeader = err.requestOptions.headers['Authorization'] as String?;
    final requestToken = requestAuthHeader != null && requestAuthHeader.startsWith('Bearer ')
        ? requestAuthHeader.substring(7).trim()
        : null;

    if (currentStoredToken != null &&
        currentStoredToken.isNotEmpty &&
        requestToken != null &&
        requestToken != currentStoredToken) {
      // Stored token is newer than the one sent; retry immediately without extra refresh
      final retryOptions = err.requestOptions;
      retryOptions.extra['_isRetry'] = true;
      retryOptions.headers['Authorization'] = 'Bearer $currentStoredToken';
      if (retryOptions.data is FormData) {
        retryOptions.data = (retryOptions.data as FormData).clone();
      }
      try {
        final response = await _dio.fetch(retryOptions);
        return handler.resolve(response);
      } on DioException catch (retryErr) {
        return handler.reject(retryErr);
      }
    }

    // Single-flight refresh lock: if a refresh is already ongoing, await its completion
    if (_refreshCompleter != null) {
      final refreshError = await _refreshCompleter!.future;
      if (refreshError == null) {
        final newToken = await tokenStorage.getAccessToken();
        final retryOptions = err.requestOptions;
        retryOptions.extra['_isRetry'] = true;
        if (newToken != null && newToken.isNotEmpty) {
          retryOptions.headers['Authorization'] = 'Bearer $newToken';
        }
        if (retryOptions.data is FormData) {
          retryOptions.data = (retryOptions.data as FormData).clone();
        }
        try {
          final response = await _dio.fetch(retryOptions);
          return handler.resolve(response);
        } on DioException catch (retryErr) {
          return handler.reject(retryErr);
        }
      } else {
        // Forward the exact refresh failure (e.g. network timeout) to queued callers
        return handler.reject(refreshError);
      }
    }

    // First request triggering refresh
    final completer = Completer<DioException?>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(err);
        _refreshCompleter = null;
        // Do not call onSessionRevoked or clearTokens when refreshToken is absent
        return handler.next(err);
      }

      final refreshHeaders = <String, dynamic>{};
      if (deviceFingerprintProvider != null) {
        final fp = deviceFingerprintProvider!();
        if (fp != null && fp.isNotEmpty) {
          refreshHeaders['X-Device-Fingerprint'] = fp;
        }
      }

      final refreshResponse = await _refreshDio.post(
        '/api/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(headers: refreshHeaders),
      );

      final data = refreshResponse.data;
      final newAccessToken = data is Map ? data['accessToken']?.toString() : null;
      final newRefreshToken = data is Map ? data['refreshToken']?.toString() : null;

      if (newAccessToken != null && newRefreshToken != null) {
        await tokenStorage.saveTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
        );
        completer.complete(null);
        _refreshCompleter = null;

        final retryOptions = err.requestOptions;
        retryOptions.extra['_isRetry'] = true;
        retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
        if (retryOptions.data is FormData) {
          retryOptions.data = (retryOptions.data as FormData).clone();
        }
        try {
          final response = await _dio.fetch(retryOptions);
          return handler.resolve(response);
        } on DioException catch (retryErr) {
          return handler.reject(retryErr);
        }
      } else {
        completer.complete(err);
        _refreshCompleter = null;
        await tokenStorage.clearTokens();
        onSessionRevoked?.call();
        return handler.next(err);
      }
    } on DioException catch (refreshErr) {
      final refreshStatus = refreshErr.response?.statusCode;
      if (refreshStatus == 401 || refreshStatus == 403) {
        // Refresh token expired/revoked or device revoked
        completer.complete(refreshErr);
        _refreshCompleter = null;
        await tokenStorage.clearTokens();
        onSessionRevoked?.call();
        return handler.reject(refreshErr);
      } else {
        // Network timeout / connection error
        completer.complete(refreshErr);
        _refreshCompleter = null;
        // Do NOT call onSessionRevoked and do NOT clear tokens
        return handler.reject(refreshErr);
      }
    } catch (_) {
      completer.complete(err);
      _refreshCompleter = null;
      return handler.next(err);
    }
  }

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw AppApiException.fromDioException(e);
    }
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw AppApiException.fromDioException(e);
    }
  }

  @override
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw AppApiException.fromDioException(e);
    }
  }

  @override
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw AppApiException.fromDioException(e);
    }
  }

  @override
  Future<Response<T>> uploadFile<T>(
    String path, {
    required String filePath,
    String fieldName = 'file',
    Map<String, dynamic>? extraData,
    CancelToken? cancelToken,
  }) async {
    try {
      final fileName = filePath.split(RegExp(r'[\\/]')).last;
      final formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath, filename: fileName),
        ...?extraData,
      });

      return await _dio.post<T>(
        path,
        data: formData,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw AppApiException.fromDioException(e);
    }
  }
}

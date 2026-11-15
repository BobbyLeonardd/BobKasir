import 'package:dio/dio.dart';

/// Exception thrown by [ApiClient] for REST failures, HTTP error codes,
/// and connectivity issues.
class AppApiException implements Exception {
  final int statusCode;
  final String code;
  final String message;
  final Map<String, dynamic>? details;
  final bool isNetworkError;

  const AppApiException(
    this.statusCode,
    this.code,
    this.message, {
    this.details,
    this.isNetworkError = false,
  });

  /// Factory helper for instantiating with named arguments.
  factory AppApiException.create({
    required int statusCode,
    required String code,
    required String message,
    Map<String, dynamic>? details,
    bool isNetworkError = false,
  }) {
    return AppApiException(
      statusCode,
      code,
      message,
      details: details,
      isNetworkError: isNetworkError,
    );
  }

  /// Factory helper for network timeout or connectivity failures.
  factory AppApiException.network({
    String message = 'Koneksi jaringan bermasalah atau server tidak dapat dijangkau.',
    Map<String, dynamic>? details,
  }) {
    return AppApiException(
      0,
      'NETWORK_ERROR',
      message,
      details: details,
      isNetworkError: true,
    );
  }

  /// Maps a [DioException] into a structured [AppApiException].
  factory AppApiException.fromDioException(DioException dioException) {
    if (dioException.error is AppApiException) {
      return dioException.error as AppApiException;
    }

    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.transformTimeout:
        return AppApiException.network(
          message: dioException.message ?? 'Koneksi jaringan bermasalah atau waktu habis.',
        );
      case DioExceptionType.cancel:
        return const AppApiException(0, 'REQUEST_CANCELLED', 'Permintaan dibatalkan.');
      case DioExceptionType.badCertificate:
        return const AppApiException(0, 'BAD_CERTIFICATE', 'Sertifikat SSL server tidak valid.');
      case DioExceptionType.badResponse:
        final response = dioException.response;
        final statusCode = response?.statusCode ?? 500;
        final data = response?.data;

        if (data is Map) {
          final errorObj = data['error'];
          if (errorObj is Map) {
            final code = errorObj['code']?.toString() ?? 'HTTP_$statusCode';
            final message = errorObj['message']?.toString() ?? 'Permintaan gagal ($statusCode).';
            final details = (errorObj['details'] as Map?)?.cast<String, dynamic>();
            return AppApiException(statusCode, code, message, details: details);
          }

          if (data['code'] != null) {
            final code = data['code'].toString();
            final message = data['message']?.toString() ?? 'Permintaan gagal ($statusCode).';
            final details = (data['details'] as Map?)?.cast<String, dynamic>();
            return AppApiException(statusCode, code, message, details: details);
          }

          if (data['message'] != null) {
            final message = data['message'].toString();
            final details = (data['details'] as Map?)?.cast<String, dynamic>();
            return AppApiException(statusCode, 'HTTP_$statusCode', message, details: details);
          }
        } else if (data is String && data.trim().isNotEmpty) {
          return AppApiException(statusCode, 'HTTP_$statusCode', data.trim());
        }

        return AppApiException(
          statusCode,
          'HTTP_$statusCode',
          response?.statusMessage ?? 'Permintaan gagal ($statusCode).',
        );
      case DioExceptionType.unknown:
        if (dioException.message != null &&
            dioException.message!.toLowerCase().contains('socketexception')) {
          return AppApiException.network(message: 'Server tidak dapat dihubungi.');
        }
        return AppApiException(
          0,
          'UNKNOWN_ERROR',
          dioException.message ?? 'Terjadi kesalahan yang tidak diketahui.',
        );
    }
  }

  @override
  String toString() {
    return 'AppApiException(statusCode: $statusCode, code: $code, message: $message, isNetworkError: $isNetworkError)';
  }
}

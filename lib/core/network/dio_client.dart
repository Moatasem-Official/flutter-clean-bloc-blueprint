import 'package:dio/dio.dart';

import '../error/exceptions.dart';
import 'api_endpoints.dart';

/// Configured [Dio] HTTP client wrapper that translates transport errors
/// into typed data-layer exceptions.
class DioClient {
  DioClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiEndpoints.baseUrl,
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 12),
              headers: const <String, String>{
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            ),
          );

  final Dio _dio;

  /// Performs a GET request and normalizes [DioException] into [ServerException]
  /// or [NetworkException].
  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<dynamic>(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      throw _mapDioError(error);
    }
  }

  Exception _mapDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const NetworkException();
    }

    final int? statusCode = error.response?.statusCode;
    final dynamic data = error.response?.data;
    final String message =
        data is Map<String, dynamic> && data['message'] is String
        ? data['message'] as String
        : error.message ?? 'Unexpected server error';

    return ServerException(message: message, statusCode: statusCode);
  }
}

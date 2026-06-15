import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import 'api_exception.dart';
import 'auth_interceptor.dart';
import 'logging_interceptor.dart';

class ApiClient {
  ApiClient._() {
    _clients = AppConfig.apiBaseUrls.map(_createClient).toList(growable: false);
  }

  factory ApiClient() => _instance;

  static final ApiClient _instance = ApiClient._();
  static ApiClient get instance => _instance;

  late final List<Dio> _clients;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _sendWithFallback(
      path,
      (dio) => dio.get<T>(path, queryParameters: queryParameters),
    );
  }

  Future<Response<T>> post<T>(String path, {dynamic data}) {
    return _sendWithFallback(path, (dio) => dio.post<T>(path, data: data));
  }

  Future<Response<T>> patch<T>(String path, {dynamic data}) {
    return _sendWithFallback(path, (dio) => dio.patch<T>(path, data: data));
  }

  Future<Response<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _sendWithFallback(
      path,
      (dio) => dio.delete<T>(path, queryParameters: queryParameters),
    );
  }

  Future<Response<T>> put<T>(String path, {dynamic data}) {
    return _sendWithFallback(path, (dio) => dio.put<T>(path, data: data));
  }

  Future<Response<T>> postFormData<T>(String path, FormData data) {
    return _sendWithFallback(path, (dio) => dio.post<T>(path, data: data));
  }

  Dio _createClient(String baseUrl) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: AppConfig.apiTimeout,
        receiveTimeout: AppConfig.apiTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(AuthInterceptor());
    if (AppConfig.enableLogging) {
      dio.interceptors.add(LoggingInterceptor());
    }
    return dio;
  }

  Future<Response<T>> _sendWithFallback<T>(
    String path,
    Future<Response<T>> Function(Dio dio) send,
  ) async {
    DioException? lastNetworkError;
    for (final client in _clients) {
      try {
        return await send(client);
      } on DioException catch (error) {
        if (!_isNetworkError(error)) rethrow;
        lastNetworkError = error;
        debugPrint(
          '[ApiClient] Network error ${client.options.baseUrl}$path: '
          '${error.message ?? error.error}',
        );
      }
    }
    throw lastNetworkError!;
  }

  bool _isNetworkError(DioException error) {
    final appError = error.error;
    return error.response == null &&
        appError is AppException &&
        appError.code == 'NETWORK_ERROR';
  }
}

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (AppConfig.enableLogging) {
      debugPrint('[API] request ${options.method} ${options.uri}');
      if (options.data != null) {
        debugPrint('[API] Body: ${_redact(options.data)}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (AppConfig.enableLogging) {
      debugPrint(
        '[API] response ${response.statusCode} ${response.requestOptions.uri}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (AppConfig.enableLogging) {
      debugPrint('[API] ${err.response?.statusCode} ${err.requestOptions.uri}');
      debugPrint('[API] Error: ${err.message}');
    }
    handler.next(err);
  }

  Object? _redact(Object? data) {
    if (data is Map) {
      return data.map((key, value) {
        final normalized = key.toString().toLowerCase();
        if (normalized.contains('token') ||
            normalized.contains('password') ||
            normalized.contains('secret') ||
            normalized.contains('credential')) {
          return MapEntry(key, '<redacted>');
        }
        return MapEntry(key, value);
      });
    }
    return data;
  }
}

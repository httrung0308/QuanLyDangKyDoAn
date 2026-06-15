import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'api_exception.dart';

class AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final token = await user.getIdToken();
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      FirebaseAuth.instance.signOut();
    }
    if (err.response?.data is Map) {
      handler.next(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          error: AppException.fromResponse(
            err.response!.data as Map<String, dynamic>,
            err.response!.statusCode,
          ),
        ),
      );
      return;
    }
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        (err.type == DioExceptionType.unknown && err.response == null)) {
      handler.next(
        DioException(
          requestOptions: err.requestOptions,
          error: AppException.network(),
        ),
      );
      return;
    }
    handler.next(err);
  }
}

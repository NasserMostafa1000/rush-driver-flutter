import 'package:dio/dio.dart';

import '../../errors/exceptions.dart';

/// Maps Dio transport / HTTP errors into typed [Exception]s.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            error: const NetworkException(),
            type: err.type,
            response: err.response,
          ),
        );
        return;
      case DioExceptionType.badResponse:
        final status = err.response?.statusCode;
        final data = err.response?.data;
        final message = data is Map<String, dynamic>
            ? (data['message'] as String? ?? 'Server error')
            : 'Server error';
        if (status == 401 || status == 403) {
          handler.reject(
            DioException(
              requestOptions: err.requestOptions,
              error: UnauthorizedException(message: message),
              type: err.type,
              response: err.response,
            ),
          );
          return;
        }
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            error: ServerException(
              message: message,
              statusCode: status,
            ),
            type: err.type,
            response: err.response,
          ),
        );
        return;
      default:
        handler.next(err);
    }
  }
}

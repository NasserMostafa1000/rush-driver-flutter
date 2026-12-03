import 'package:dio/dio.dart';

import '../errors/exceptions.dart';

/// Shared HTTP status checks for datasources (Dio accepts &lt;500 by default).
abstract final class ApiResponse {
  static Map<String, dynamic> requireOk(Response<Map<String, dynamic>> res) {
    final code = res.statusCode ?? 0;
    final data = res.data ?? <String, dynamic>{};
    if (code >= 200 && code < 300) return data;

    final message = data['message'] as String? ??
        data['error'] as String? ??
        'Request failed ($code)';
    final errCode = data['code'] as String?;
    throw ServerException(
      message: message,
      statusCode: code,
      code: errCode,
    );
  }
}

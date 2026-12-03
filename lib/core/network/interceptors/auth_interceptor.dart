import 'package:dio/dio.dart';

import '../../constants/api_constants.dart';

/// Attaches a Bearer token (+ Accept-Language) to outgoing requests.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({this.tokenProvider, this.languageProvider});

  final String? Function()? tokenProvider;
  final String? Function()? languageProvider;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = tokenProvider?.call();
    if (token != null && token.isNotEmpty) {
      options.headers[ApiConstants.headerAuthorization] = 'Bearer $token';
    }
    final lang = languageProvider?.call();
    if (lang != null && lang.isNotEmpty) {
      options.headers[ApiConstants.headerAcceptLanguage] = lang;
    }
    handler.next(options);
  }
}

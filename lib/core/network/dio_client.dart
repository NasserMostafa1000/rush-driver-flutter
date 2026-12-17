import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env_config.dart';
import '../constants/api_constants.dart';
import '../localization/locale_provider.dart';
import 'access_token_provider.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'session_expiry.dart';

/// Central Dio HTTP client factory.
///
/// Do not create raw [Dio] instances in features — inject via [dioProvider].
class DioClient {
  DioClient({required this.dio});

  final Dio dio;

  factory DioClient.create({
    String? Function()? tokenProvider,
    String? Function()? languageProvider,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: EnvConfig.apiBaseUrl,
        connectTimeout: EnvConfig.connectTimeout,
        receiveTimeout: EnvConfig.receiveTimeout,
        sendTimeout: EnvConfig.sendTimeout,
        headers: {
          ApiConstants.headerContentType: ApiConstants.contentTypeJson,
          ApiConstants.headerAccept: ApiConstants.contentTypeJson,
        },
        responseType: ResponseType.json,
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(
        tokenProvider: tokenProvider,
        languageProvider: languageProvider,
      ),
      ErrorInterceptor(),
      if (EnvConfig.enableLogging) LoggingInterceptor(),
    ]);

    return DioClient(dio: dio);
  }
}

final authTokenProvider = Provider<String? Function()>((ref) {
  return () => ref.read(accessTokenProvider);
});

final dioProvider = Provider<Dio>((ref) {
  // Recreate Dio when locale changes so Accept-Language stays current.
  final lang = ref.watch(localeProvider).languageCode;
  final client = DioClient.create(
    tokenProvider: ref.watch(authTokenProvider),
    languageProvider: () => lang,
  );
  client.dio.interceptors.add(
    InterceptorsWrapper(
      onResponse: (response, handler) {
        // A signed-in request rejected with 401 means the session ended.
        if (response.statusCode == 401 &&
            response.requestOptions.headers
                .containsKey(ApiConstants.headerAuthorization)) {
          ref.read(sessionExpiryProvider).notify();
        }
        handler.next(response);
      },
    ),
  );
  return client.dio;
});

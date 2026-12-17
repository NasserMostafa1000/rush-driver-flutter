import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';

final realtimeRemoteProvider = Provider<RealtimeRemoteDataSource>(
  (ref) => RealtimeRemoteDataSource(ref.watch(dioProvider)),
);

/// Realtime (websocket) config and private channel auth.
class RealtimeRemoteDataSource {
  const RealtimeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Response<Map<String, dynamic>>> config() =>
      _dio.get<Map<String, dynamic>>(ApiConstants.realtime);

  Future<Response<Map<String, dynamic>>> authorize(
    String socketId,
    String channel,
  ) =>
      _dio.post<Map<String, dynamic>>(
        ApiConstants.broadcastingAuth,
        data: {'socket_id': socketId, 'channel_name': channel},
      );
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../availability/presentation/providers/online_status_provider.dart';
import 'driver_orders_providers.dart';

/// Server pushes new offers over WebSocket. FCM covers the background.
/// A slow sync runs only while the socket is down, and again when the app resumes.
final driverOffersRealtimeProvider = Provider<void>((ref) {
  if (EnvConfig.useMock) return;

  final link = _OfferSocket(ref);
  final lifecycle = AppLifecycleListener(
    onResume: () => ref.read(homeOrdersProvider.notifier).refresh(),
  );

  ref.listen<bool>(
    onlineStatusProvider,
    (prev, next) {
      if (next) {
        link.start();
      } else {
        link.stop();
      }
    },
    fireImmediately: true,
  );

  ref.onDispose(() {
    lifecycle.dispose();
    link.stop();
  });
});

class _OfferSocket {
  _OfferSocket(this.ref);

  final Ref ref;
  WebSocket? _socket;
  Timer? _fallback;
  Timer? _reconnect;
  bool _running = false;
  int _attempt = 0;

  void start() {
    if (_running) return;
    _running = true;
    _connect();
  }

  void stop() {
    _running = false;
    _attempt = 0;
    _fallback?.cancel();
    _reconnect?.cancel();
    _socket?.close();
    _socket = null;
  }

  void _armFallback() {
    _fallback?.cancel();
    _fallback = Timer.periodic(const Duration(seconds: 45), (_) {
      if (!_running || _socket != null) return;
      ref.read(homeOrdersProvider.notifier).refresh();
    });
  }

  Future<void> _connect() async {
    if (!_running) return;
    _armFallback();
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) return;
      final dio = ref.read(dioProvider);
      final res = await dio.get<Map<String, dynamic>>(ApiConstants.realtime);
      final data = ApiResponse.requireOk(res);
      final cfg = Json.asMap(data['realtime']);
      final key = (cfg['key'] ?? '').toString();
      if (cfg['enabled'] != true || key.isEmpty) return;

      final host = (cfg['host'] ?? '').toString();
      final port = Json.toInt(cfg['port'] ?? 8080);
      final scheme = (cfg['scheme'] ?? 'ws').toString() == 'wss' ? 'wss' : 'ws';
      final channel = 'private-drivers.${user.id}';
      final socket = await WebSocket.connect(
        '$scheme://$host:$port/app/$key?protocol=7&client=rush-driver&version=1.0&flash=false',
      );
      if (!_running) {
        socket.close();
        return;
      }
      _socket = socket;
      _attempt = 0;

      socket.listen(
        (raw) => _onMessage(socket, channel, raw),
        onDone: _scheduleReconnect,
        onError: (_, __) => _scheduleReconnect(),
        cancelOnError: true,
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  Future<void> _onMessage(WebSocket socket, String channel, Object? raw) async {
    final frame = jsonDecode(raw.toString());
    if (frame is! Map) return;
    final event = (frame['event'] ?? '').toString();
    if (event == 'pusher:ping') {
      socket.add(
        jsonEncode({'event': 'pusher:pong', 'data': <String, dynamic>{}}),
      );
      return;
    }
    if (event == 'pusher:connection_established') {
      final payload = _decodeData(frame['data']);
      final socketId = (payload['socket_id'] ?? '').toString();
      if (socketId.isEmpty) return;
      final auth = await _authorize(socketId, channel);
      if (auth == null || socket != _socket) return;
      socket.add(
        jsonEncode({
          'event': 'pusher:subscribe',
          'data': {'channel': channel, 'auth': auth},
        }),
      );
      return;
    }
    if (event == 'driver.order.offer.closed') {
      final id = (_decodeData(frame['data'])['order_id'] ?? '').toString();
      ref.read(homeOrdersProvider.notifier).offerClosed(id);
      return;
    }
    if (event == 'driver.order.offer') {
      ref.read(homeOrdersProvider.notifier).refresh();
    }
  }

  Future<String?> _authorize(String socketId, String channel) async {
    try {
      final res = await ref.read(dioProvider).post<Map<String, dynamic>>(
        ApiConstants.broadcastingAuth,
        data: {'socket_id': socketId, 'channel_name': channel},
      );
      final body = res.data ?? const <String, dynamic>{};
      final auth = body['auth']?.toString();
      return (auth == null || auth.isEmpty) ? null : auth;
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _decodeData(Object? data) {
    if (data is Map) {
      return data.map((k, v) => MapEntry(k.toString(), v));
    }
    if (data is String && data.isNotEmpty) {
      final decoded = jsonDecode(data);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v));
      }
    }
    return const {};
  }

  void _scheduleReconnect() {
    _socket = null;
    if (!_running) return;
    _reconnect?.cancel();
    final wait = Duration(seconds: (2 << _attempt.clamp(0, 4)).clamp(2, 30));
    _attempt += 1;
    _reconnect = Timer(wait, _connect);
  }
}

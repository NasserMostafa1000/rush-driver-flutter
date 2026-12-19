import 'dart:io';
import 'dart:ui' show Color;

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/notifications/presentation/providers/notifications_provider.dart';
import '../../features/orders/presentation/providers/driver_orders_providers.dart';
import '../config/env_config.dart';
import '../constants/api_constants.dart';
import '../network/access_token_provider.dart';
import '../network/dio_client.dart';
import 'storage_service.dart';

const _androidChannelId = 'rush_driver_alerts';
const _androidChannelName = 'Rush';
const _prefsTokenKey = 'fcm_device_token';

/// Top-level handler required by Firebase for background/terminated messages.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  await _dismissClosedOffer(FlutterLocalNotificationsPlugin(), message);
}

/// The offer ended: remove it from the tray. The server posts offers with this
/// tag, and Android uses id 0 for tagged push notifications.
Future<bool> _dismissClosedOffer(
  FlutterLocalNotificationsPlugin local,
  RemoteMessage message,
) async {
  if (message.data['type'] != 'order_offer_closed') return false;
  await local.cancel(id: 0, tag: 'offer-${message.data['order_id']}');
  return true;
}

/// Requests permission, shows foreground alerts, and syncs FCM tokens to Rush API.
class PushNotificationService {
  PushNotificationService(this._ref);

  final Ref _ref;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  bool _started = false;
  String? _currentToken;

  Future<void> start() async {
    if (_started || EnvConfig.useMock) return;
    _started = true;

    await _initLocalNotifications();
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return;
    }

    FirebaseMessaging.onMessage.listen((message) async {
      if (await _dismissClosedOffer(_local, message)) {
        _ref.invalidate(notificationsProvider);
        _ref
            .read(homeOrdersProvider.notifier)
            .offerClosed('${message.data['order_id'] ?? ''}');
        return;
      }
      _showForeground(message);
      _ref.invalidate(notificationsProvider);
      _syncOrdersFromPush(message);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _ref.invalidate(notificationsProvider);
      _syncOrdersFromPush(message);
    });
    _messaging.onTokenRefresh.listen((token) {
      _currentToken = token;
      _syncToken(token);
    });

    // Always try registering — permission may already be granted from OS settings.
    final auth = _ref.read(accessTokenFromPush);
    if (auth != null && auth.isNotEmpty) {
      await registerCurrentToken();
    }
  }

  /// Call after a successful login/session restore.
  Future<void> registerCurrentToken() async {
    if (EnvConfig.useMock) return;
    try {
      final token = await _messaging.getToken();
      if (token == null || token.isEmpty) return;
      _currentToken = token;
      await _syncToken(token);
    } catch (e, st) {
      debugPrint('FCM token register failed: $e\n$st');
    }
  }

  /// Best-effort unregister on logout.
  Future<void> unregisterCurrentToken() async {
    if (EnvConfig.useMock) return;
    final token = _currentToken ??
        _ref.read(sharedPreferencesProvider).getString(_prefsTokenKey);
    if (token == null || token.isEmpty) return;
    try {
      await _ref.read(dioProvider).delete<Map<String, dynamic>>(
        ApiConstants.deviceTokens,
        data: {'token': token},
      );
    } catch (_) {
      // Ignore network errors during logout.
    } finally {
      _currentToken = null;
      await _ref.read(sharedPreferencesProvider).remove(_prefsTokenKey);
    }
  }

  Future<void> _initLocalNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _local.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
    );

    final androidPlugin = _local.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _androidChannelId,
        _androidChannelName,
        description: 'Rush order and account alerts',
        importance: Importance.high,
      ),
    );
    await androidPlugin?.requestNotificationsPermission();
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final body = notification.body ?? '';
    final isOffer = message.data['type'] == 'new_order_offer';
    await _local.show(
      id: isOffer ? 0 : notification.hashCode,
      title: notification.title ?? 'Rush',
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannelId,
          _androidChannelName,
          channelDescription: 'Rush order and account alerts',
          tag: isOffer ? 'offer-${message.data['order_id']}' : null,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFF6B9608),
          largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          styleInformation: BigTextStyleInformation(
            body,
            contentTitle: notification.title ?? 'Rush',
            summaryText: 'Rush',
          ),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: message.data.isEmpty ? null : message.data.toString(),
    );
  }

  void _syncOrdersFromPush(RemoteMessage message) {
    final type = (message.data['type'] ?? '').toString();
    if (type != 'new_order_offer' &&
        type != 'driver_approved' &&
        type != 'driver_assigned' &&
        type != 'order_assigned_by_admin' &&
        type != 'order_unassigned') {
      return;
    }
    _ref.read(homeOrdersProvider.notifier).refresh();
  }

  Future<void> _syncToken(String token) async {
    final prefs = _ref.read(sharedPreferencesProvider);
    final accessToken = _ref.read(accessTokenFromPush);
    if (accessToken == null || accessToken.isEmpty) return;

    try {
      await _ref.read(dioProvider).post<Map<String, dynamic>>(
        ApiConstants.deviceTokens,
        data: {
          'token': token,
          'platform': Platform.isIOS ? 'ios' : 'android',
          'device_name': Platform.operatingSystem,
        },
      );
      await prefs.setString(_prefsTokenKey, token);
    } on DioException catch (e) {
      debugPrint('FCM token sync failed: ${e.message}');
    }
  }
}

/// Reads the bearer token without creating a circular provider dependency.
final accessTokenFromPush = Provider<String?>((ref) {
  return ref.watch(accessTokenProvider);
});

final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  return PushNotificationService(ref);
});

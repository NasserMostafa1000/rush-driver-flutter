import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/app_notification_item.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(dioProvider)),
);

/// Driver notifications API (`/notifications`).
class NotificationsRepository {
  const NotificationsRepository(this._dio);

  final Dio _dio;

  Future<NotificationsInbox> inbox(String languageCode) async {
    final res =
        await _dio.get<Map<String, dynamic>>(ApiConstants.notifications);
    final data = ApiResponse.requireOk(res);
    final list = Json.asList(data['notifications']);
    final items = list.map((raw) {
      final m = Json.asMap(raw);
      return AppNotificationItem(
        id: (m['id'] ?? '').toString(),
        title:
            _localizedField(m, languageCode, 'title_en', 'title_ar', 'title'),
        body: _localizedField(m, languageCode, 'body_en', 'body_ar', 'body'),
        isRead: m['is_read'] == true,
        category: Json.toStringOrNull(m['category']),
        route: Json.toStringOrNull(m['route']),
        createdAt:
            DateTime.tryParse((m['created_at'] ?? '').toString())?.toLocal(),
      );
    }).toList();

    return NotificationsInbox(
      items: items,
      unreadCount: Json.toInt(data['unread_count'] ?? 0),
    );
  }

  Future<void> markAllRead() async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.notificationsReadAll,
    );
    ApiResponse.requireOk(res);
  }

  Future<void> markRead(String id) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.notificationRead(id),
    );
    ApiResponse.requireOk(res);
  }
}

String _localizedField(
  Map<String, dynamic> json,
  String languageCode,
  String enKey,
  String arKey,
  String fallbackKey,
) {
  // API already returns preferred-language `title`/`body`.
  final preferredLocale = (json[fallbackKey] ?? '').toString().trim();
  if (preferredLocale.isNotEmpty) return preferredLocale;
  final preferred = languageCode == 'ar' ? arKey : enKey;
  final preferredValue = (json[preferred] ?? '').toString().trim();
  if (preferredValue.isNotEmpty) return preferredValue;
  return '';
}

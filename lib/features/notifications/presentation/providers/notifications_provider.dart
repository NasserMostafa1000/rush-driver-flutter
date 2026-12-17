import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/json_utils.dart';

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    this.category,
    this.route,
    this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final bool isRead;
  final String? category;
  final String? route;
  final DateTime? createdAt;
}

class NotificationsInbox {
  const NotificationsInbox({
    required this.items,
    required this.unreadCount,
  });

  final List<AppNotificationItem> items;
  final int unreadCount;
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

final notificationsProvider =
    FutureProvider.autoDispose<NotificationsInbox>((ref) async {
  keepSmartAlive(ref);
  final languageCode = ref.watch(localeProvider).languageCode;

  if (EnvConfig.useMock) {
    final now = DateTime.now();
    final ar = languageCode == 'ar';
    return NotificationsInbox(
      unreadCount: 3,
      items: [
        AppNotificationItem(
          id: '1',
          title: ar ? 'تم التوصيل' : 'Delivery completed',
          body: ar
              ? 'تم توصيل #RS-2048 إلى مريم. اتضاف 65 درهم لأرباحك.'
              : '#RS-2048 delivered to Mariam. AED 65 added to your earnings.',
          isRead: false,
          category: 'Orders',
          createdAt: now.subtract(const Duration(hours: 1)),
        ),
        AppNotificationItem(
          id: '2',
          title: ar ? 'السحب قيد المعالجة' : 'Withdrawal is processing',
          body: ar
              ? 'طلب 500 درهم لسه معلّق. تابعه من الأرباح.'
              : 'Your AED 500 request is pending. Track it in Earnings.',
          isRead: false,
          category: 'Earnings',
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
        AppNotificationItem(
          id: '3',
          title: ar ? 'حسابك اتوافق عليه' : "You're verified",
          body: ar
              ? 'مستنداتك اتوافقت. تقدر تروح أونلاين.'
              : "Your documents are approved. You're ready to go online.",
          isRead: false,
          category: 'Documents',
          createdAt: now.subtract(const Duration(hours: 5)),
        ),
      ],
    );
  }

  final dio = ref.watch(dioProvider);
  final res = await dio.get<Map<String, dynamic>>(ApiConstants.notifications);
  final data = ApiResponse.requireOk(res);
  final list = Json.asList(data['notifications']);
  final items = list.map((raw) {
    final m = Json.asMap(raw);
    return AppNotificationItem(
      id: (m['id'] ?? '').toString(),
      title: _localizedField(m, languageCode, 'title_en', 'title_ar', 'title'),
      body: _localizedField(m, languageCode, 'body_en', 'body_ar', 'body'),
      isRead: m['is_read'] == true,
      category: Json.toStringOrNull(m['category']),
      route: Json.toStringOrNull(m['route']),
      createdAt: DateTime.tryParse((m['created_at'] ?? '').toString())?.toLocal(),
    );
  }).toList();

  return NotificationsInbox(
    items: items,
    unreadCount: Json.toInt(data['unread_count'] ?? 0),
  );
});

Future<void> markAllNotificationsRead(WidgetRef ref) async {
  if (!EnvConfig.useMock) {
    final dio = ref.read(dioProvider);
    final res = await dio.post<Map<String, dynamic>>(
      ApiConstants.notificationsReadAll,
    );
    ApiResponse.requireOk(res);
  }
  ref.invalidate(notificationsProvider);
}

Future<void> markNotificationRead(WidgetRef ref, String id) async {
  if (!EnvConfig.useMock) {
    final dio = ref.read(dioProvider);
    final res = await dio.post<Map<String, dynamic>>(
      ApiConstants.notificationRead(id),
    );
    ApiResponse.requireOk(res);
  }
  ref.invalidate(notificationsProvider);
}

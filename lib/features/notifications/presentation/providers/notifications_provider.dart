import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../data/repositories/notifications_repository.dart';
import '../../domain/entities/app_notification_item.dart';

export '../../domain/entities/app_notification_item.dart';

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
              ? 'تم توصيل #RS-2048 إلى مريم. وأُضيف 65 درهماً إلى أرباحك.'
              : '#RS-2048 delivered to Mariam. AED 65 added to your earnings.',
          isRead: false,
          category: 'Orders',
          createdAt: now.subtract(const Duration(hours: 1)),
        ),
        AppNotificationItem(
          id: '2',
          title: ar ? 'السحب قيد المعالجة' : 'Withdrawal is processing',
          body: ar
              ? 'لا يزال طلب سحب 500 درهم معلّقاً. تابعه من صفحة الأرباح.'
              : 'Your AED 500 request is pending. Track it in Earnings.',
          isRead: false,
          category: 'Earnings',
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
        AppNotificationItem(
          id: '3',
          title: ar ? 'تم اعتماد حسابك' : "You're verified",
          body: ar
              ? 'تم اعتماد مستنداتك. يمكنك الآن الاتصال واستقبال الطلبات.'
              : "Your documents are approved. You're ready to go online.",
          isRead: false,
          category: 'Documents',
          createdAt: now.subtract(const Duration(hours: 5)),
        ),
      ],
    );
  }

  return ref.watch(notificationsRepositoryProvider).inbox(languageCode);
});

Future<void> markAllNotificationsRead(WidgetRef ref) async {
  if (!EnvConfig.useMock) {
    await ref.read(notificationsRepositoryProvider).markAllRead();
  }
  ref.invalidate(notificationsProvider);
}

Future<void> markNotificationRead(WidgetRef ref, String id) async {
  if (!EnvConfig.useMock) {
    await ref.read(notificationsRepositoryProvider).markRead(id);
  }
  ref.invalidate(notificationsProvider);
}

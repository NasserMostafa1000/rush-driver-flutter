/// One notification in the driver's inbox.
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

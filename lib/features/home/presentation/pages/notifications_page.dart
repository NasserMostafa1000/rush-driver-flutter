import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/notifications_provider.dart';
import '../widgets/profile_subpage_header.dart';

/// Figma "Notifications" — GET /notifications + auto mark-all-read on open.
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  var _markedRead = false;

  Future<void> _autoMarkRead(NotificationsInbox inbox) async {
    if (_markedRead || inbox.unreadCount <= 0) return;
    _markedRead = true;
    await markAllNotificationsRead(ref);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(notificationsProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    ref.listen(notificationsProvider, (prev, next) {
      next.whenData(_autoMarkRead);
    });

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: ProfileSubpageHeader(title: l10n.notificationsTitle),
            ),
            Expanded(
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
                data: (inbox) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _autoMarkRead(inbox);
                  });

                  final today = <AppNotificationItem>[];
                  final earlier = <AppNotificationItem>[];
                  final startToday = DateTime(
                    DateTime.now().year,
                    DateTime.now().month,
                    DateTime.now().day,
                  );
                  for (final n in inbox.items) {
                    final at = n.createdAt;
                    if (at != null && !at.isBefore(startToday)) {
                      today.add(n);
                    } else {
                      earlier.add(n);
                    }
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(notificationsProvider);
                      await ref.read(notificationsProvider.future);
                    },
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottom),
                      children: [
                        Text(
                          l10n.notificationsUnread(inbox.unreadCount),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.grey600,
                          ),
                        ),
                        if (today.isNotEmpty) ...[
                          _SectionLabel(l10n.notificationsToday),
                          ...today.map((n) => _NotificationTile(item: n)),
                        ],
                        if (earlier.isNotEmpty) ...[
                          _SectionLabel(l10n.notificationsEarlier),
                          ...earlier.map((n) => _NotificationTile(item: n)),
                        ],
                        if (inbox.items.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: Center(
                              child: Text(
                                l10n.notificationsEmpty,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.grey500,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.notificationsUpToDate,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryDeep,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _categoryLabel(AppLocalizations l10n, String? category) {
  return switch ((category ?? '').toLowerCase()) {
    'orders' => l10n.notifCategoryOrders,
    'earnings' => l10n.notifCategoryEarnings,
    'documents' => l10n.notifCategoryDocuments,
    'service update' => l10n.notifCategoryService,
    _ => category ?? '',
  };
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          letterSpacing: 0.6,
          color: AppColors.grey500,
        ),
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.item});
  final AppNotificationItem item;

  IconData get _icon {
    final c = (item.category ?? '').toLowerCase();
    if (c.contains('earn') || c.contains('wallet')) {
      return Icons.account_balance_wallet_outlined;
    }
    if (c.contains('doc') || c.contains('verif')) {
      return Icons.verified_user_outlined;
    }
    if (c.contains('service') || c.contains('update')) {
      return Icons.place_outlined;
    }
    return Icons.inventory_2_outlined;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = item.createdAt == null
        ? ''
        : DateFormat('HH:mm').format(item.createdAt!);
    final category = _categoryLabel(context.l10n, item.category);
    final meta = [
      if (time.isNotEmpty) time,
      if (category.isNotEmpty) category,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: item.isRead
              ? null
              : () => markNotificationRead(ref, item.id),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_icon, color: AppColors.primaryDeep, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                          ),
                          if (!item.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.body,
                        style: const TextStyle(
                          color: AppColors.grey600,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                      if (meta.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          meta,
                          style: const TextStyle(
                            color: AppColors.grey500,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

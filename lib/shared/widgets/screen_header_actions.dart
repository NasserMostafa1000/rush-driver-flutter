import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/routing/route_paths.dart';
import '../../features/notifications/presentation/providers/notifications_provider.dart';
import 'header_icon_button.dart';

/// Support + notifications bell used on every main screen.
///
/// The bell always opens the notifications inbox and shows the unread count
/// in red when there is at least one unread item.
class ScreenHeaderActions extends ConsumerWidget {
  const ScreenHeaderActions({
    super.key,
    this.onSupport,
    this.onNotifications,
  });

  final VoidCallback? onSupport;
  final VoidCallback? onNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread =
        ref.watch(notificationsProvider).valueOrNull?.unreadCount ?? 0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HeaderIconButton(
          icon: Icons.headset_mic_outlined,
          tooltip: l10n.homeSupport,
          onTap: onSupport ?? () => context.push(RoutePaths.helpSupport),
        ),
        const SizedBox(width: 8),
        HeaderIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: l10n.homeNotifications,
          badgeCount: unread,
          onTap: onNotifications ?? () => context.push(RoutePaths.notifications),
        ),
      ],
    );
  }
}

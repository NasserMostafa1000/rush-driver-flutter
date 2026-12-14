import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/api_messages.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../availability/presentation/providers/online_status_provider.dart';
import '../../../orders/presentation/providers/driver_orders_providers.dart';

class HomeOnlineToggle extends ConsumerStatefulWidget {
  const HomeOnlineToggle({super.key});

  @override
  ConsumerState<HomeOnlineToggle> createState() => _HomeOnlineToggleState();
}

class _HomeOnlineToggleState extends ConsumerState<HomeOnlineToggle> {
  bool _busy = false;

  Future<void> _onChanged(bool value) async {
    if (_busy) return;
    setState(() => _busy = true);
    final err = await ref.read(onlineStatusProvider.notifier).setOnline(value);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizeApiMessage(context.l10n, err))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final orders = ref.watch(homeOrdersProvider);
    final offerCount = orders.offerCount;
    // Offline for new offers on a Rush order or with a full queue.
    final onOrder = orders.active != null && !orders.acceptsOffers;
    final online = ref.watch(onlineStatusProvider) && !onOrder;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.grey200),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: online ? AppColors.success : AppColors.grey400,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  online ? l10n.homeYoureOnline : l10n.homeYoureOffline,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.grey900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  online
                      ? (offerCount > 0
                          ? l10n.homeNearbyOffers(offerCount)
                          : l10n.homeOnlineHint)
                      : (onOrder ? l10n.homeBusyHint : l10n.homeOfflineHint),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.grey500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (online && offerCount > 0) ...[
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$offerCount',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDeep,
                ),
              ),
            ),
          ],
          if (_busy)
            const SizedBox(
              width: 28,
              height: 28,
              child: Padding(
                padding: EdgeInsets.all(4),
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            )
          else
            Switch.adaptive(
              value: online,
              activeColor: AppColors.primary,
              onChanged: onOrder ? null : _onChanged,
            ),
        ],
      ),
    );
  }
}

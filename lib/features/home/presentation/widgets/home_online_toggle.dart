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
      constraints: const BoxConstraints(minHeight: 44),
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7E2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A244700),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: online
                        ? const Color(0xFFEAF5D8)
                        : const Color(0xFFF1F2EF),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: online
                              ? const Color(0xFF65A30D)
                              : AppColors.grey400,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        online ? l10n.homeYoureOnline : l10n.homeYoureOffline,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          height: 1.2,
                          color: Color(0xFF183A17),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  online
                      ? (offerCount > 0
                          ? l10n.homeNearbyOffers(offerCount)
                          : l10n.homeOnlineHint)
                      : (onOrder ? l10n.homeBusyHint : l10n.homeOfflineHint),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF71806B),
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
                  fontWeight: FontWeight.w700,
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

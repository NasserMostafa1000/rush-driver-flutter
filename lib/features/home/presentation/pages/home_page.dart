import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/api_messages.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../availability/presentation/providers/driver_location_heartbeat.dart';
import '../../../availability/presentation/providers/online_status_provider.dart';
import '../../../orders/presentation/providers/driver_orders_providers.dart';
import '../widgets/home_greeting_header.dart';
import '../widgets/home_map_preview.dart';
import '../widgets/home_offer_card.dart';
import '../widgets/home_online_toggle.dart';
import '../widgets/home_queue_card.dart';
import '../widgets/home_top_bar.dart';
import '../widgets/home_verification_banner.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final online = ref.watch(onlineStatusProvider);
    final orders = ref.watch(homeOrdersProvider);
    // Keep GPS heartbeats alive while online, including during an order when
    // the driver is shown as offline (customer live tracking).
    ref.watch(driverLocationHeartbeatProvider);

    return ColoredBox(
      color: const Color(0xFFF8FBF6),
      child: RefreshIndicator(
        onRefresh: () => ref.read(homeOrdersProvider.notifier).refresh(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: HomeTopBar()),
            const SliverToBoxAdapter(child: HomeGreetingHeader()),
            const SliverToBoxAdapter(child: HomeVerificationBanner()),
            const SliverToBoxAdapter(child: HomeOnlineToggle()),
            const SliverToBoxAdapter(child: HomeMapPreview()),
            if (orders.active != null)
              SliverToBoxAdapter(
                child: HomeQueueCard(
                  current: orders.active!,
                  queued: orders.queued,
                ),
              ),
            if (!online)
              SliverToBoxAdapter(
                child: _Hint(
                  title: l10n.homeYoureOffline,
                  body: l10n.homeOfflineHint,
                ),
              )
            else if (orders.active != null && !orders.acceptsOffers)
              SliverToBoxAdapter(
                child: _Hint(
                  title: l10n.homeYoureOffline,
                  body: orders.active!.isRush
                      ? l10n.homeBusyHint
                      : trf(
                          'Your queue is full ({max} orders). Finish one to get new offers.',
                          {'max': maxQueuedOrders},
                        ),
                ),
              )
            else if (orders.loading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else if (orders.offer != null)
              SliverToBoxAdapter(
                child: HomeOfferCard(
                  order: orders.offer!,
                  busy: orders.acting,
                  onAccept: () async {
                    final hadTrip = orders.active != null;
                    final err = await ref
                        .read(homeOrdersProvider.notifier)
                        .accept(orders.offer!.id);
                    if (!context.mounted) return;
                    if (err != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(localizeApiMessage(l10n, err))),
                      );
                      return;
                    }
                    if (hadTrip) {
                      // Added to the queue; keep working the current trip.
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(tr('Order added to your queue')),
                        ),
                      );
                      return;
                    }
                    final id = ref.read(homeOrdersProvider).active?.id;
                    if (id != null) {
                      context.push(RoutePaths.tripPath(id));
                    }
                  },
                  onDecline: () async {
                    final err = await ref
                        .read(homeOrdersProvider.notifier)
                        .reject(orders.offer!.id);
                    if (err != null && context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(err)));
                    }
                  },
                  onOpen: () => context.push(
                    RoutePaths.tripPath(orders.offer!.id, fromOffer: true),
                  ),
                ),
              )
            else
              SliverToBoxAdapter(
                child: _Hint(
                  title: l10n.homeNoOffers,
                  body: l10n.homeNoOffersHint,
                ),
              ),
            if (orders.error != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Text(
                    orders.error!,
                    style:
                        const TextStyle(color: AppColors.error, fontSize: 13),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.grey800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.grey500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

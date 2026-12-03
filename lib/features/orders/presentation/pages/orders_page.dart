import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../home/presentation/widgets/screen_header_actions.dart';
import '../../domain/entities/driver_order.dart';
import '../../domain/repositories/driver_orders_repository.dart';
import '../providers/driver_orders_list_providers.dart';
import '../widgets/orders_list_cards.dart';
import '../widgets/orders_scope_tabs.dart';

/// Driver "Your orders" — Active / Completed / Cancelled (backend + cache).
class OrdersPage extends ConsumerStatefulWidget {
  const OrdersPage({super.key});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage> {
  DriverOrdersScope _scope = DriverOrdersScope.active;

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final l10n = context.l10nFor(locale);
    final async = ref.watch(driverOrdersListProvider(_scope));

    return ColoredBox(
      color: AppColors.lightBackground,
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(driverOrdersListProvider(_scope));
          await ref.read(driverOrdersListProvider(_scope).future);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.ordersTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 28,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ),
                    const ScreenHeaderActions(),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: OrdersScopeTabs(
                value: _scope,
                onChanged: (s) => setState(() => _scope = s),
              ),
            ),
            ...async.when(
              loading: () => [
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (e, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            e.toString().replaceFirst('Exception: ', ''),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.error),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () => ref
                                .invalidate(driverOrdersListProvider(_scope)),
                            child: Text(l10n.ordersRetry),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              data: (orders) => _sliversForScope(l10n, orders),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _sliversForScope(
    AppLocalizations l10n,
    List<DriverOrder> orders,
  ) {
    if (_scope == DriverOrdersScope.completed) {
      return [
        SliverToBoxAdapter(
          child: OrdersCompletedSummary(orders: orders),
        ),
        SliverToBoxAdapter(
          child: _sectionHeader(_todayLabel(l10n), l10n.ordersFilter),
        ),
        if (orders.isEmpty)
          SliverToBoxAdapter(
            child: _Empty(text: l10n.ordersNoCompleted),
          )
        else
          SliverList.builder(
            itemCount: orders.length,
            itemBuilder: (_, i) => OrdersCompletedCard(order: orders[i]),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: Text(
              l10n.ordersTimesUaeNote,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.grey500),
            ),
          ),
        ),
      ];
    }

    if (_scope == DriverOrdersScope.cancelled) {
      final recent = orders.where((o) {
        final t = o.orderedAt;
        if (t == null) return true;
        return t.isAfter(DateTime.now().subtract(const Duration(days: 30)));
      }).toList(growable: false);
      return [
        SliverToBoxAdapter(
          child: _sectionHeader(
            l10n.ordersRecentCancellations,
            l10n.ordersLast30Days,
          ),
        ),
        if (recent.isEmpty)
          SliverToBoxAdapter(
            child: _Empty(text: l10n.ordersNoCancelled),
          )
        else
          SliverList.builder(
            itemCount: recent.length,
            itemBuilder: (_, i) => OrdersCancelledCard(order: recent[i]),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            child: Text(
              l10n.ordersCancellationHelp,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDeep,
              ),
            ),
          ),
        ),
      ];
    }

    return [
      SliverToBoxAdapter(
        child: _sectionHeader(
          _todayLabel(l10n),
          orders.isEmpty
              ? l10n.ordersNoActive
              : l10n.ordersActiveCount(
                  orders.length,
                  orders.length == 1
                      ? l10n.ordersDeliverySingular
                      : l10n.ordersDeliveryPlural,
                ),
        ),
      ),
      if (orders.isEmpty)
        SliverToBoxAdapter(
          child: _Empty(text: l10n.ordersNoActiveNow),
        )
      else
        SliverList.builder(
          itemCount: orders.length,
          itemBuilder: (_, i) => OrdersActiveCard(
            order: orders[i],
            onTrack: () => context.push(RoutePaths.tripPath(orders[i].id)),
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: 100)),
    ];
  }

  String _todayLabel(AppLocalizations l10n) {
    final n = DateTime.now();
    final months = [
      l10n.monthJan,
      l10n.monthFeb,
      l10n.monthMar,
      l10n.monthApr,
      l10n.monthMay,
      l10n.monthJun,
      l10n.monthJul,
      l10n.monthAug,
      l10n.monthSep,
      l10n.monthOct,
      l10n.monthNov,
      l10n.monthDec,
    ];
    return l10n.ordersTodayLabel(n.day, months[n.month - 1]);
  }

  Widget _sectionHeader(String left, String right) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Text(
            left,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 0.4,
              color: AppColors.grey500,
            ),
          ),
          const Spacer(),
          Text(
            right,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: AppColors.grey600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.grey500,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

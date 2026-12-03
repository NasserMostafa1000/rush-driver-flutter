import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../home/presentation/widgets/screen_header_actions.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/driver_earnings.dart';
import '../providers/driver_earnings_providers.dart';
import '../widgets/earnings_bar_chart.dart';
import '../widgets/earnings_period_tabs.dart';

part 'earnings_cards.dart';

class EarningsPage extends ConsumerStatefulWidget {
  const EarningsPage({super.key});

  @override
  ConsumerState<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends ConsumerState<EarningsPage> {
  EarningsPeriod _period = EarningsPeriod.week;
  bool _withdrawing = false;

  String _periodLabel(EarningsPeriod p, AppLocalizations l10n) {
    return switch (p) {
      EarningsPeriod.today => l10n.earningsPeriodToday,
      EarningsPeriod.week => l10n.earningsPeriodWeek,
      EarningsPeriod.month => l10n.earningsPeriodMonth,
    };
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final l10n = context.l10nFor(locale);
    final async = ref.watch(driverEarningsProvider(_period));

    return ColoredBox(
      color: AppColors.lightBackground,
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(driverEarningsProvider(_period));
          await ref.read(driverEarningsProvider(_period).future);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 110),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.earningsTitle,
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
            EarningsPeriodTabs(
              value: _period,
              onChanged: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: 14),
            async.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      e.toString().replaceFirst('Exception: ', ''),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.invalidate(driverEarningsProvider(_period)),
                      child: Text(l10n.earningsRetry),
                    ),
                  ],
                ),
              ),
              data: (earnings) => Column(
                children: [
                  _OverviewCard(
                    earnings: earnings,
                    periodFallback: _periodLabel(_period, l10n),
                  ),
                  const SizedBox(height: 14),
                  _WithdrawCard(
                    earnings: earnings,
                    busy: _withdrawing,
                    onRequest: () => _requestWithdrawal(earnings),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _requestWithdrawal(DriverEarnings earnings) async {
    if (_withdrawing) return;
    final l10n = context.l10n;
    final available = earnings.availableBalance;
    if (available <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.earningsNoBalance)),
      );
      return;
    }
    setState(() => _withdrawing = true);
    final result = await ref
        .read(driverEarningsRepositoryProvider)
        .requestWithdrawal(available);
    if (!mounted) return;
    setState(() => _withdrawing = false);
    result.fold(
      (f) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        for (final period in EarningsPeriod.values) {
          ref.invalidate(driverEarningsProvider(period));
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.earningsWithdrawRequested)),
        );
      },
    );
  }
}

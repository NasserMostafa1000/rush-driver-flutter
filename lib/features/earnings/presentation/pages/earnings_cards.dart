part of 'earnings_page.dart';

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.earnings,
    required this.periodFallback,
  });
  final DriverEarnings earnings;
  final String periodFallback;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.grey200),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  // Always use app locale labels (API periodLabel can be stale language).
                  periodFallback,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: AppColors.grey500,
                  ),
                ),
              ),
              Text(
                l10n.earningsTrips(earnings.trips),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.grey700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            Formatters.money(earnings.periodNet),
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 34,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 14),
          EarningsBarChart(points: earnings.series),
          const SizedBox(height: 10),
          Text(
            l10n.earningsPerDay(earnings.currency, periodFallback),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.grey500,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _WithdrawCard extends StatelessWidget {
  const _WithdrawCard({
    required this.earnings,
    required this.onRequest,
    required this.busy,
  });

  final DriverEarnings earnings;
  final VoidCallback onRequest;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canWithdraw = earnings.availableBalance > 0 && !busy;
    final pending = earnings.pendingPayout > 0
        ? l10n.earningsPendingAmount(Formatters.money(earnings.pendingPayout))
        : l10n.earningsNoPending;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.primaryDeep,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.earningsAvailable(Formatters.money(earnings.availableBalance)),
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.earningsWithdrawSummary(
              Formatters.money(earnings.periodNet),
              Formatters.money(earnings.withdrawnAmount),
              pending,
            ),
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.85),
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: canWithdraw ? onRequest : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                disabledBackgroundColor:
                    AppColors.primary.withValues(alpha: 0.45),
                disabledForegroundColor:
                    AppColors.white.withValues(alpha: 0.7),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.white,
                      ),
                    )
                  : Text(
                      l10n.earningsRequestWithdrawal,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

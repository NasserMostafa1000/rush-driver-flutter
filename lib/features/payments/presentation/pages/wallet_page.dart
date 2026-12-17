import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../earnings/domain/entities/driver_earnings.dart';
import '../../../earnings/presentation/providers/driver_earnings_providers.dart';
import '../widgets/payout_methods_card.dart';

class WalletTx {
  const WalletTx({
    required this.type,
    required this.category,
    required this.amount,
    this.orderId,
    this.note,
    this.createdAt,
  });

  final String type;
  final String category;
  final double amount;
  final String? orderId;
  final String? note;
  final DateTime? createdAt;

  bool get isCredit => type == 'credit';
}

/// `GET /driver/wallet` → latest wallet transactions.
final driverWalletTxProvider =
    FutureProvider.autoDispose<List<WalletTx>>((ref) async {
  final dio = ref.watch(dioProvider);
  final res = await dio.get<Map<String, dynamic>>(ApiConstants.driverWallet);
  final data = ApiResponse.requireOk(res);
  final list = (data['transactions'] as List?) ?? const [];
  return [
    for (final raw in list)
      () {
        final m = Json.asMap(raw);
        return WalletTx(
          type: (m['type'] ?? '').toString(),
          category: (m['category'] ?? '').toString(),
          amount: double.tryParse('${m['amount']}') ?? 0,
          orderId: Json.toStringOrNull(m['order_id']),
          note: Json.toStringOrNull(m['note']),
          createdAt: DateTime.tryParse('${m['created_at']}')?.toLocal(),
        );
      }(),
  ];
});

/// Figma "My Wallet": balance card, totals strip, payout methods, history.
class WalletPage extends ConsumerStatefulWidget {
  const WalletPage({super.key});

  @override
  ConsumerState<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends ConsumerState<WalletPage> {
  bool _busy = false;

  static String _aed(double v, String cur) =>
      '$cur ${NumberFormat('#,##0.##').format(v)}';

  Future<void> _withdraw(DriverEarnings e) async {
    if (_busy) return;
    final l10n = context.l10n;
    if (e.availableBalance <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.earningsNoBalance)));
      return;
    }
    setState(() => _busy = true);
    final r = await ref
        .read(driverEarningsRepositoryProvider)
        .requestWithdrawal(e.availableBalance);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold(
      (f) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        for (final p in EarningsPeriod.values) {
          ref.invalidate(driverEarningsProvider(p));
        }
        ref.invalidate(driverWalletTxProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.earningsWithdrawRequested)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final earnings = ref.watch(driverEarningsProvider(EarningsPeriod.month));
    final txs = ref.watch(driverWalletTxProvider);
    final e = earnings.valueOrNull;
    final cur = e?.currency ?? 'AED';
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFFBFDFC),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(driverEarningsProvider(EarningsPeriod.month));
            ref.invalidate(driverWalletTxProvider);
            await ref.read(driverWalletTxProvider.future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottom),
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => context.pop(),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 35,
                      height: 35,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE5E7E2)),
                      ),
                      child: const Icon(Icons.arrow_back_rounded, size: 18),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Text(
                    tr('My Wallet'),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF062509),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 156,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          'assets/images/branding/wallet_card_bg.png',
                          fit: BoxFit.cover,
                          alignment: Alignment.centerRight,
                        ),
                      ),
                      PositionedDirectional(
                        start: 16,
                        top: 24,
                        width: 186,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('Available Balance'),
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              child: Text(
                                e == null ? '—' : _aed(e.availableBalance, cur),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              height: 40,
                              child: FilledButton.icon(
                                onPressed: e == null || _busy
                                    ? null
                                    : () => _withdraw(e),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.white,
                                  foregroundColor: const Color(0xFF6B9608),
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: _busy
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.send_outlined, size: 18),
                                label: Text(
                                  tr('Withdraw Earnings'),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                height: 90,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F8E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _Stat(
                      icon: Icons.toll_outlined,
                      label: tr('Total Earning'),
                      value: e == null ? '—' : _aed(e.totalEarnings, cur),
                    ),
                    _Stat(
                      icon: Icons.schedule_rounded,
                      label: tr('Pending Payouts'),
                      value: e == null ? '—' : _aed(e.pendingPayout, cur),
                    ),
                    _Stat(
                      icon: Icons.download_rounded,
                      label: tr('Total withdrawn'),
                      value: e == null ? '—' : _aed(e.withdrawnAmount, cur),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const PayoutMethodsCard(),
              const SizedBox(height: 24),
              Text(
                tr('History Orders'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 16),
              ...txs.when(
                loading: () => const [
                  Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                error: (err, _) => [Text('$err')],
                data: (list) => list.isEmpty
                    ? [
                        Text(
                          tr('No wallet activity yet.'),
                          style: const TextStyle(color: AppColors.grey500),
                        ),
                      ]
                    : [for (final t in list) _TxRow(tx: t, currency: cur)],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF6B9608)),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Color(0xFF707070)),
          ),
          const SizedBox(height: 8),
          FittedBox(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TxRow extends StatelessWidget {
  const _TxRow({required this.tx, required this.currency});

  final WalletTx tx;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final title = tx.orderId != null
        ? '${tr('Delivery')}- #${tx.orderId}'
        : (tx.note?.isNotEmpty == true ? tx.note! : tx.category);
    final when = tx.createdAt == null
        ? ''
        : DateFormat('MMM d, yyyy · hh:mm a').format(tx.createdAt!);
    final sign = tx.isCredit ? '+' : '-';
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7E2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 22,
            color: Color(0xFF6B9608),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black,
                  ),
                ),
                if (when.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    when,
                    style: const TextStyle(
                      fontSize: 9,
                      color: Color(0xFF898989),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            '$sign$currency ${tx.amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: tx.isCredit
                  ? const Color(0xFF6B9608)
                  : const Color(0xFF171717),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../profile/presentation/providers/driver_profile_detail_provider.dart';

/// Profile → "Payout Methods": bank transfer + Ziina, with add buttons.
class PayoutMethodsCard extends ConsumerWidget {
  const PayoutMethodsCard({super.key});

  static String _maskIban(String iban) {
    final t = iban.replaceAll(' ', '');
    if (t.length <= 4) return t;
    return '${t.substring(0, 1)}**** ****** *****${t.substring(t.length - 3)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(driverProfileDetailProvider).valueOrNull;
    final hasBank = (d?.iban ?? '').isNotEmpty;
    final hasZiina = (d?.ziinaPaymentLink ?? '').isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr('Payout Methods'),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.grey900,
          ),
        ),
        const SizedBox(height: 12),
        if (hasBank || hasZiina) ...[
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E7E2)),
            ),
            child: Column(
              children: [
                if (hasBank)
                  _MethodRow(
                    icon: Icons.account_balance_outlined,
                    title: d?.bankName?.isNotEmpty == true
                        ? d!.bankName!
                        : tr('Bank Transfer'),
                    subtitle: _maskIban(d!.iban!),
                    isDefault: true,
                    onTap: () => context.push(RoutePaths.addBankAccount),
                  ),
                if (hasBank && hasZiina)
                  const Divider(height: 1, color: Color(0xFFE5E7E2)),
                if (hasZiina)
                  _MethodRow(
                    icon: Icons.link_rounded,
                    title: 'Ziina',
                    subtitle: d!.ziinaPaymentLink!,
                    isDefault: !hasBank,
                    onTap: () => context.push(RoutePaths.addZiinaAccount),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (!hasBank)
          _AddButton(
            label: tr('Add Bank Account'),
            onTap: () => context.push(RoutePaths.addBankAccount),
          ),
        if (!hasBank && !hasZiina) const SizedBox(height: 8),
        if (!hasZiina)
          _AddButton(
            label: tr('Add Ziina Account'),
            onTap: () => context.push(RoutePaths.addZiinaAccount),
          ),
      ],
    );
  }
}

class _MethodRow extends StatelessWidget {
  const _MethodRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDefault,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDefault;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: AppColors.primaryDeep),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.grey900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.grey500,
                    ),
                  ),
                ],
              ),
            ),
            if (isDefault)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  tr('Default'),
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.grey900,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_circle_outline_rounded,
                size: 20,
                color: Color(0xFF6B9608),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B9608),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

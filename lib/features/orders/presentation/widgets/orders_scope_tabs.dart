import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/repositories/driver_orders_repository.dart';

class OrdersScopeTabs extends ConsumerWidget {
  const OrdersScopeTabs({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final DriverOrdersScope value;
  final ValueChanged<DriverOrdersScope> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10nFor(ref.watch(localeProvider));
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          for (final scope in DriverOrdersScope.values)
            Expanded(
              child: _Tab(
                label: switch (scope) {
                  DriverOrdersScope.active => l10n.ordersScopeActive,
                  DriverOrdersScope.completed => l10n.ordersScopeCompleted,
                  DriverOrdersScope.cancelled => l10n.ordersScopeCancelled,
                },
                selected: value == scope,
                onTap: () => onChanged(scope),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: selected ? AppColors.primaryDeep : AppColors.grey500,
            ),
          ),
        ),
      ),
    );
  }
}

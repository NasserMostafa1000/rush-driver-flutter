import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/driver_earnings.dart';

class EarningsPeriodTabs extends ConsumerWidget {
  const EarningsPeriodTabs({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final EarningsPeriod value;
  final ValueChanged<EarningsPeriod> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10nFor(ref.watch(localeProvider));
    String label(EarningsPeriod p) => switch (p) {
          EarningsPeriod.today => l10n.earningsPeriodToday,
          EarningsPeriod.week => l10n.earningsPeriodWeek,
          EarningsPeriod.month => l10n.earningsPeriodMonth,
        };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        children: [
          for (final period in EarningsPeriod.values)
            Expanded(
              child: Material(
                color: value == period ? AppColors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(100),
                child: InkWell(
                  onTap: () => onChanged(period),
                  borderRadius: BorderRadius.circular(100),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10.5),
                    child: Text(
                      label(period),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                        color: value == period
                            ? AppColors.primaryDeep
                            : AppColors.grey500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

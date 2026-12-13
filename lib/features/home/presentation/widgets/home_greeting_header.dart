import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/name_helpers.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../authentication/domain/entities/vehicle_kind.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../providers/home_providers.dart';

class HomeGreetingHeader extends ConsumerWidget {
  const HomeGreetingHeader({super.key});

  String _period(BuildContext context) {
    final hour = DateTime.now().hour;
    final l10n = context.l10n;
    if (hour < 12) return l10n.homeMorning;
    if (hour < 17) return l10n.homeAfternoon;
    return l10n.homeEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name = NameHelpers.firstName(
      ref.watch(currentUserProvider)?.name ?? tr('Captain'),
    );
    final kind = ref.watch(driverVehicleKindProvider);
    final asset = kind == VehicleKind.motorcycle
        ? AssetPaths.homeVehicleMotorcycle
        : AssetPaths.homeVehicleCar;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.none,
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primarySoft,
            AppColors.primarySoft,
            AppColors.white,
          ],
          stops: [0.0, 0.72, 1.0],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22, left: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeLetsGetMoving,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: AppColors.primaryDeep.withValues(alpha: 0.75),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.homeGreeting(_period(context), name),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.homeGreetingHint,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: AppColors.grey500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 200,
            height: 156,
            child: Image.asset(
              asset,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              filterQuality: FilterQuality.high,
              isAntiAlias: true,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => Icon(
                kind == VehicleKind.motorcycle
                    ? Icons.two_wheeler_rounded
                    : Icons.directions_car_filled_rounded,
                size: 88,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

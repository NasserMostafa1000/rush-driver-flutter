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
      height: 104,
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsetsDirectional.only(start: 16, end: 9),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF0F6E7),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A244700),
            blurRadius: 16,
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
                Text(
                  l10n.homeLetsGetMoving,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: Color(0xFF65A30D),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.homeGreeting(_period(context), name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Color(0xFF183A17),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.homeGreetingHint,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF71806B),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 123,
            height: 90,
            child: Image.asset(
              asset,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              isAntiAlias: true,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => Icon(
                kind == VehicleKind.motorcycle
                    ? Icons.two_wheeler_rounded
                    : Icons.directions_car_filled_rounded,
                size: 56,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../../../core/config/env_config.dart';
import '../../../authentication/domain/entities/vehicle_kind.dart';
import '../../../home/presentation/providers/home_providers.dart'; // driverVehicleKindProvider
import '../../data/repositories/profile_card_repository.dart';
import '../../domain/entities/driver_profile_card.dart';

export '../../domain/entities/driver_profile_card.dart';

/// Driver profile card for the Profile tab (smart-cached ~60s).
final driverProfileCardProvider =
    FutureProvider.autoDispose<DriverProfileCard>((ref) async {
  keepSmartAlive(ref);

  if (EnvConfig.useMock) {
    final kind = ref.watch(driverVehicleKindProvider);
    return DriverProfileCard(
      verified: true,
      serviceArea: 'Dubai Mall · Downtown Dubai',
      vehicleTitle:
          kind == VehicleKind.motorcycle ? 'Bajaj Boxer 150' : 'Toyota Yaris',
      vehicleColor: kind == VehicleKind.motorcycle ? 'Black' : 'White',
      plateTail: kind == VehicleKind.motorcycle ? '••• 482' : '••• 901',
      transportation: kind == VehicleKind.motorcycle ? 'motorcycle' : 'car',
      rating: 4.9,
      ratingsCount: 128,
    );
  }

  return ref.watch(profileCardRepositoryProvider).card();
});

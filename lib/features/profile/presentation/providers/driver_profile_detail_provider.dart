import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../../../core/config/env_config.dart';
import '../../../authentication/domain/entities/vehicle_kind.dart';
import '../../data/repositories/profile_detail_repository.dart';
import '../../domain/entities/driver_profile_detail.dart';

export '../../domain/entities/driver_profile_detail.dart';

/// Full driver profile for Edit Profile / Edit Vehicle (smart-cached ~60s).
final driverProfileDetailProvider =
    FutureProvider.autoDispose<DriverProfileDetail>((ref) async {
  keepSmartAlive(ref);

  if (EnvConfig.useMock) {
    return const DriverProfileDetail(
      verified: true,
      status: 'approved',
      emergencyContactName: 'Sara Khaled · Sister',
      emergencyContactPhone: '971509998877',
      serviceArea: 'Dubai Mall · Downtown Dubai',
      vehicle: DriverVehicleDetail(
        transportation: VehicleKind.motorcycle,
        model: 'Bajaj Boxer 150',
        color: 'Black',
        plateNumber: 'D-48242',
      ),
    );
  }

  return ref.watch(profileDetailRepositoryProvider).detail();
});

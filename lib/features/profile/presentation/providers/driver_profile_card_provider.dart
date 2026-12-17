import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../authentication/domain/entities/vehicle_kind.dart';
import '../../../home/presentation/providers/home_providers.dart'; // driverVehicleKindProvider

class DriverProfileCard {
  const DriverProfileCard({
    required this.verified,
    this.serviceArea,
    this.vehicleTitle,
    this.vehicleColor,
    this.plateTail,
    this.transportation,
    this.rating,
    this.ratingsCount,
  });

  final bool verified;
  final String? serviceArea;
  final String? vehicleTitle;
  final String? vehicleColor;
  final String? plateTail;
  final String? transportation;
  final double? rating;
  final int? ratingsCount;
}

/// Driver profile card for the Profile tab (smart-cached ~60s).
final driverProfileCardProvider =
    FutureProvider.autoDispose<DriverProfileCard>((ref) async {
  keepSmartAlive(ref);

  if (EnvConfig.useMock) {
    final kind = ref.watch(driverVehicleKindProvider);
    return DriverProfileCard(
      verified: true,
      serviceArea: 'Dubai Mall · Downtown Dubai',
      vehicleTitle: kind == VehicleKind.motorcycle
          ? 'Bajaj Boxer 150'
          : 'Toyota Yaris',
      vehicleColor: kind == VehicleKind.motorcycle ? 'Black' : 'White',
      plateTail: kind == VehicleKind.motorcycle ? '••• 482' : '••• 901',
      transportation: kind == VehicleKind.motorcycle ? 'motorcycle' : 'car',
      rating: 4.9,
      ratingsCount: 128,
    );
  }

  final dio = ref.watch(dioProvider);
  final res = await dio.get<Map<String, dynamic>>(ApiConstants.driverProfile);
  final data = ApiResponse.requireOk(res);
  final driver = Json.asMap(data['driver'] ?? data);
  final vehicle = Json.asMap(driver['vehicle']);
  final status = (driver['verification_status'] ?? '').toString();
  final model = (vehicle['model'] ?? '').toString();
  final transport = (vehicle['transportation'] ?? '').toString();
  final color = (vehicle['color'] ?? '').toString();
  final plate = (vehicle['plate_number'] ?? '').toString();
  final plateTail = plate.isEmpty
      ? null
      : (plate.length <= 3
          ? plate
          : '••• ${plate.substring(plate.length - 3)}');

  return DriverProfileCard(
    verified: status == 'approved',
    serviceArea: Json.toStringOrNull(driver['service_area']),
    vehicleTitle: model.isEmpty ? null : model,
    vehicleColor: color.isEmpty ? null : color,
    plateTail: plateTail,
    transportation: transport.isEmpty ? null : transport,
    rating: driver['rating'] == null ? null : Json.toDouble(driver['rating']),
    ratingsCount: driver['ratings_count'] == null
        ? null
        : Json.toInt(driver['ratings_count']),
  );
});

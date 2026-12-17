import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/json_utils.dart';
// driverVehicleKindProvider
import '../../domain/entities/driver_profile_card.dart';

final profileCardRepositoryProvider = Provider<ProfileCardRepository>(
  (ref) => ProfileCardRepository(ref.watch(dioProvider)),
);

class ProfileCardRepository {
  const ProfileCardRepository(this._dio);

  final Dio _dio;

  Future<DriverProfileCard> card() async {
    final res =
        await _dio.get<Map<String, dynamic>>(ApiConstants.driverProfile);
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
  }
}

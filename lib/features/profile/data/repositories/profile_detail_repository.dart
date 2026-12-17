import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../authentication/domain/entities/vehicle_kind.dart';
import '../../domain/entities/driver_profile_detail.dart';

final profileDetailRepositoryProvider = Provider<ProfileDetailRepository>(
  (ref) => ProfileDetailRepository(ref.watch(dioProvider)),
);

class ProfileDetailRepository {
  const ProfileDetailRepository(this._dio);

  final Dio _dio;

  Future<DriverProfileDetail> detail() async {
    final res =
        await _dio.get<Map<String, dynamic>>(ApiConstants.driverProfile);
    final data = ApiResponse.requireOk(res);
    final driver = Json.asMap(data['driver'] ?? data);
    final vehicle = Json.asMap(driver['vehicle']);
    final status = (driver['verification_status'] ?? '').toString();
    final transport = (vehicle['transportation'] ?? 'car').toString();

    return DriverProfileDetail(
      verified: status == 'approved',
      status: status,
      personalPhotoUrl: Json.toStringOrNull(driver['personal_photo_url']),
      nationalIdFrontUrl: Json.toStringOrNull(driver['national_id_front_url']),
      nationalIdBackUrl: Json.toStringOrNull(driver['national_id_back_url']),
      licenseFrontUrl: Json.toStringOrNull(driver['driving_license_front_url']),
      emergencyContactName:
          Json.toStringOrNull(driver['emergency_contact_name']),
      emergencyContactPhone:
          Json.toStringOrNull(driver['emergency_contact_phone']),
      serviceArea: Json.toStringOrNull(driver['service_area']),
      bankName: Json.toStringOrNull(driver['bank_name']),
      iban: Json.toStringOrNull(driver['iban']),
      ziinaPaymentLink: Json.toStringOrNull(driver['ziina_payment_link']),
      verificationNote: Json.toStringOrNull(driver['verification_note']),
      requestedFields: [
        for (final f in (driver['requested_fields'] as List?) ?? const [])
          f.toString(),
      ],
      hasPendingChanges: driver['has_pending_changes'] == true,
      vehicle: vehicle.isEmpty
          ? null
          : DriverVehicleDetail(
              transportation: transport == 'motorcycle'
                  ? VehicleKind.motorcycle
                  : VehicleKind.car,
              model: Json.toStringOrNull(vehicle['model']),
              color: Json.toStringOrNull(vehicle['color']),
              plateNumber: Json.toStringOrNull(vehicle['plate_number']),
              documentUrl: Json.toStringOrNull(vehicle['document_url']),
              vehicleImageUrl:
                  Json.toStringOrNull(vehicle['vehicle_image_url']),
            ),
    );
  }
}

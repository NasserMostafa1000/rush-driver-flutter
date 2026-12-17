import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../authentication/domain/entities/vehicle_kind.dart';

class DriverVehicleDetail {
  const DriverVehicleDetail({
    required this.transportation,
    this.model,
    this.color,
    this.plateNumber,
    this.documentUrl,
    this.vehicleImageUrl,
  });

  final VehicleKind transportation;
  final String? model;
  final String? color;
  final String? plateNumber;
  final String? documentUrl;
  final String? vehicleImageUrl;
}

class DriverProfileDetail {
  const DriverProfileDetail({
    required this.verified,
    required this.status,
    this.personalPhotoUrl,
    this.nationalIdFrontUrl,
    this.nationalIdBackUrl,
    this.licenseFrontUrl,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.serviceArea,
    this.vehicle,
    this.bankName,
    this.iban,
    this.ziinaPaymentLink,
    this.verificationNote,
    this.requestedFields = const [],
    this.hasPendingChanges = false,
  });

  final bool verified;
  final String status;
  final String? personalPhotoUrl;
  final String? nationalIdFrontUrl;
  final String? nationalIdBackUrl;
  final String? licenseFrontUrl;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? serviceArea;
  final DriverVehicleDetail? vehicle;
  final String? bankName;
  final String? iban;
  final String? ziinaPaymentLink;

  /// Admin message (rejection or change request).
  final String? verificationNote;

  /// Fields the admin asked to fix (status changes_requested).
  final List<String> requestedFields;

  /// Edits waiting for admin approval (old data still active).
  final bool hasPendingChanges;
}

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

  final dio = ref.watch(dioProvider);
  final res = await dio.get<Map<String, dynamic>>(ApiConstants.driverProfile);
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
    emergencyContactName: Json.toStringOrNull(driver['emergency_contact_name']),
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
            vehicleImageUrl: Json.toStringOrNull(vehicle['vehicle_image_url']),
          ),
  );
});

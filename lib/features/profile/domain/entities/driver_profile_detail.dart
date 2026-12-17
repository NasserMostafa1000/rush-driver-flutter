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

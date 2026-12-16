import 'dart:io';

import '../entities/driver_upload_paths.dart';

abstract class DriverProfileRepository {
  /// PATCH /driver/profile — identity / emergency / payout fields.
  Future<void> updateProfile({
    String? name,
    String? nationalIdNumber,
    String? serviceArea,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? bankName,
    String? iban,
    String? ziinaPaymentLink,
  });

  /// POST /driver/documents — multipart → Cloudflare R2; returns DB object keys.
  Future<DriverUploadPaths> uploadDocuments({
    File? personalPhoto,
    File? drivingLicenseFront,
    File? nationalIdFront,
    File? nationalIdBack,
  });

  /// POST /driver/vehicle — multipart vehicle image → R2; returns DB object keys.
  Future<DriverUploadPaths> uploadVehicle({
    required String transportation,
    required String model,
    required String plateNumber,
    String? color,
    File? vehicleImage,
    File? document,
  });

  /// POST /driver/submit — mark profile ready for review.
  Future<void> submitForReview();
}

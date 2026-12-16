import 'dart:io';

import '../../domain/entities/driver_upload_paths.dart';
import '../../domain/repositories/driver_profile_repository.dart';

/// Local mock that mimics Cloudflare R2 object-key responses.
class MockDriverProfileRepository implements DriverProfileRepository {
  @override
  Future<void> updateProfile({
    String? name,
    String? nationalIdNumber,
    String? serviceArea,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? bankName,
    String? iban,
    String? ziinaPaymentLink,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<DriverUploadPaths> uploadDocuments({
    File? personalPhoto,
    File? drivingLicenseFront,
    File? nationalIdFront,
    File? nationalIdBack,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final stamp = DateTime.now().millisecondsSinceEpoch;
    return DriverUploadPaths(
      personalPhotoPath:
          personalPhoto != null ? 'drivers/mock/personal_$stamp.jpg' : null,
      drivingLicenseFrontPath: drivingLicenseFront != null
          ? 'drivers/mock/license_$stamp.jpg'
          : null,
      nationalIdFrontPath:
          nationalIdFront != null ? 'drivers/mock/id_front_$stamp.jpg' : null,
      nationalIdBackPath:
          nationalIdBack != null ? 'drivers/mock/id_back_$stamp.jpg' : null,
    );
  }

  @override
  Future<DriverUploadPaths> uploadVehicle({
    required String transportation,
    required String model,
    required String plateNumber,
    String? color,
    File? vehicleImage,
    File? document,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final stamp = DateTime.now().millisecondsSinceEpoch;
    return DriverUploadPaths(
      vehicleImagePath:
          vehicleImage != null ? 'drivers/mock/vehicle_$stamp.jpg' : null,
      vehicleDocumentPath:
          document != null ? 'drivers/mock/vehicle_doc_$stamp.jpg' : null,
    );
  }

  @override
  Future<void> submitForReview() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}

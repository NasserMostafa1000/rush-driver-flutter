/// Object keys returned by Cloudflare R2 via the driver API — store these in DB.
class DriverUploadPaths {
  const DriverUploadPaths({
    this.personalPhotoPath,
    this.drivingLicenseFrontPath,
    this.nationalIdFrontPath,
    this.nationalIdBackPath,
    this.vehicleImagePath,
    this.vehicleDocumentPath,
  });

  final String? personalPhotoPath;
  final String? drivingLicenseFrontPath;
  final String? nationalIdFrontPath;
  final String? nationalIdBackPath;
  final String? vehicleImagePath;
  final String? vehicleDocumentPath;

  DriverUploadPaths merge(DriverUploadPaths other) => DriverUploadPaths(
        personalPhotoPath: other.personalPhotoPath ?? personalPhotoPath,
        drivingLicenseFrontPath:
            other.drivingLicenseFrontPath ?? drivingLicenseFrontPath,
        nationalIdFrontPath: other.nationalIdFrontPath ?? nationalIdFrontPath,
        nationalIdBackPath: other.nationalIdBackPath ?? nationalIdBackPath,
        vehicleImagePath: other.vehicleImagePath ?? vehicleImagePath,
        vehicleDocumentPath: other.vehicleDocumentPath ?? vehicleDocumentPath,
      );

  factory DriverUploadPaths.fromDriverJson(Map<String, dynamic>? json) {
    if (json == null) return const DriverUploadPaths();
    final vehicle = json['vehicle'] as Map<String, dynamic>?;
    return DriverUploadPaths(
      personalPhotoPath: json['personal_photo_path'] as String?,
      drivingLicenseFrontPath: json['driving_license_front_path'] as String?,
      nationalIdFrontPath: json['national_id_front_path'] as String?,
      nationalIdBackPath: json['national_id_back_path'] as String?,
      vehicleImagePath: vehicle?['vehicle_image_path'] as String?,
      vehicleDocumentPath: vehicle?['document_path'] as String?,
    );
  }
}

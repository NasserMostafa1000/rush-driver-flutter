import 'dart:io';

import '../../domain/entities/driver_upload_paths.dart';
import '../../domain/repositories/driver_profile_repository.dart';
import '../datasources/driver_remote_data_source.dart';

class DriverProfileRepositoryImpl implements DriverProfileRepository {
  DriverProfileRepositoryImpl(this._remote);

  final DriverRemoteDataSource _remote;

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
  }) {
    final body = <String, dynamic>{
      if (name != null && name.isNotEmpty) 'name': name,
      if (nationalIdNumber != null && nationalIdNumber.isNotEmpty)
        'national_id_number': nationalIdNumber,
      if (serviceArea != null && serviceArea.isNotEmpty)
        'service_area': serviceArea,
      if (emergencyContactName != null)
        'emergency_contact_name': emergencyContactName,
      if (emergencyContactPhone != null)
        'emergency_contact_phone': emergencyContactPhone,
      if (bankName != null) 'bank_name': bankName,
      if (iban != null) 'iban': iban,
      if (ziinaPaymentLink != null) 'ziina_payment_link': ziinaPaymentLink,
    };
    return _remote.updateProfile(body);
  }

  @override
  Future<DriverUploadPaths> uploadDocuments({
    File? personalPhoto,
    File? drivingLicenseFront,
    File? nationalIdFront,
    File? nationalIdBack,
  }) =>
      _remote.uploadDocuments(
        personalPhoto: personalPhoto,
        drivingLicenseFront: drivingLicenseFront,
        nationalIdFront: nationalIdFront,
        nationalIdBack: nationalIdBack,
      );

  @override
  Future<DriverUploadPaths> uploadVehicle({
    required String transportation,
    required String model,
    required String plateNumber,
    String? color,
    File? vehicleImage,
    File? document,
  }) =>
      _remote.uploadVehicle(
        transportation: transportation,
        model: model,
        plateNumber: plateNumber,
        color: color,
        vehicleImage: vehicleImage,
        document: document,
      );

  @override
  Future<void> submitForReview() => _remote.submitForReview();
}

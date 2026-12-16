import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/errors/exceptions.dart';
import '../../../domain/entities/driver_upload_paths.dart';
import '../../../domain/entities/vehicle_kind.dart';
import '../../../domain/repositories/driver_profile_repository.dart';
import '../../providers/auth_providers.dart';
import '../../providers/driver_profile_providers.dart';

/// Orchestrates profile / docs / vehicle uploads and merges R2 DB paths.
class DriverSetupUploader {
  DriverSetupUploader(this._ref);

  final WidgetRef _ref;

  DriverProfileRepository get _repo =>
      _ref.read(driverProfileRepositoryProvider);

  Future<DriverUploadPaths> saveStep1({
    required String name,
    String? email,
    required String city,
    File? profilePhoto,
    required DriverUploadPaths current,
  }) async {
    await _repo.updateProfile(name: name, serviceArea: city);
    // The account email (shown on the profile) lives on the user record.
    final auth = await _ref
        .read(authRepositoryProvider)
        .updateProfile(name: name, email: email);
    auth.fold(
      (f) => throw ServerException(message: f.message),
      (u) => _ref.read(authControllerProvider.notifier).updateCachedUser(u),
    );
    if (profilePhoto == null) return current;
    final uploaded = await _repo.uploadDocuments(personalPhoto: profilePhoto);
    return current.merge(uploaded);
  }

  Future<DriverUploadPaths> saveStep2({
    required VehicleKind vehicle,
    required String plate,
    File? personalPhoto,
    File? licenseFront,
    File? vehiclePhoto,
    required DriverUploadPaths current,
  }) async {
    var paths = current;
    if (personalPhoto != null || licenseFront != null) {
      paths = paths.merge(
        await _repo.uploadDocuments(
          personalPhoto: personalPhoto,
          drivingLicenseFront: licenseFront,
        ),
      );
    }
    paths = paths.merge(
      await _repo.uploadVehicle(
        transportation: vehicle.apiCode,
        model: vehicle.displayModel,
        plateNumber: plate,
        vehicleImage: vehiclePhoto,
      ),
    );
    return paths;
  }

  /// Immediate draft upload for a single national-ID side (front or back).
  Future<DriverUploadPaths> uploadIdDocument({
    File? front,
    File? back,
    required DriverUploadPaths current,
  }) async {
    if (front == null && back == null) return current;
    return current.merge(
      await _repo.uploadDocuments(
        nationalIdFront: front,
        nationalIdBack: back,
      ),
    );
  }

  Future<DriverUploadPaths> saveStep3({
    required String nationalId,
    File? idFront,
    File? idBack,
    File? faceScan,
    File? personalPhoto,
    required DriverUploadPaths current,
  }) async {
    await _repo.updateProfile(nationalIdNumber: nationalId);
    var paths = current;
    final identityPhoto = personalPhoto ?? faceScan;
    if (idFront != null || idBack != null || identityPhoto != null) {
      paths = paths.merge(
        await _repo.uploadDocuments(
          nationalIdFront: idFront,
          nationalIdBack: idBack,
          personalPhoto: identityPhoto,
        ),
      );
    }
    await _repo.submitForReview();
    return paths;
  }

  static String errorMessage(Object e) {
    if (e is DioException) {
      final inner = e.error;
      if (inner is ServerException) return inner.message;
      if (inner is NetworkException) return inner.message;
      return e.message ?? e.toString();
    }
    if (e is ServerException) return e.message;
    if (e is NetworkException) return e.message;
    return e.toString();
  }
}

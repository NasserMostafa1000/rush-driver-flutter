import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/driver_upload_paths.dart';

/// Multipart uploads → Rush-Backend → Cloudflare R2; responses carry DB object keys.
class DriverRemoteDataSource {
  DriverRemoteDataSource(this._dio);

  final Dio _dio;

  Future<void> updateProfile(Map<String, dynamic> body) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.driverProfile,
      data: body,
    );
    ApiResponse.requireOk(res);
  }

  Future<DriverUploadPaths> uploadDocuments({
    File? personalPhoto,
    File? drivingLicenseFront,
    File? nationalIdFront,
    File? nationalIdBack,
  }) async {
    final map = <String, dynamic>{};
    await _putFile(map, 'personal_photo', personalPhoto);
    await _putFile(map, 'driving_license_front', drivingLicenseFront);
    await _putFile(map, 'national_id_front', nationalIdFront);
    await _putFile(map, 'national_id_back', nationalIdBack);

    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.driverDocuments,
      data: FormData.fromMap(map),
    );
    return _pathsFromResponse(ApiResponse.requireOk(res));
  }

  Future<DriverUploadPaths> uploadVehicle({
    required String transportation,
    required String model,
    required String plateNumber,
    String? color,
    File? vehicleImage,
    File? document,
  }) async {
    final map = <String, dynamic>{
      'transportation': transportation,
      'model': model,
      'plate_number': plateNumber,
      if (color != null && color.isNotEmpty) 'color': color,
    };
    await _putFile(map, 'vehicle_image', vehicleImage);
    await _putFile(map, 'document', document);

    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.driverVehicle,
      data: FormData.fromMap(map),
    );
    return _pathsFromResponse(ApiResponse.requireOk(res));
  }

  Future<void> submitForReview() async {
    final res = await _dio.post<Map<String, dynamic>>(ApiConstants.driverSubmit);
    ApiResponse.requireOk(res);
  }

  Future<void> _putFile(
    Map<String, dynamic> map,
    String field,
    File? file,
  ) async {
    if (file == null) return;
    map[field] = await MultipartFile.fromFile(
      file.path,
      filename: file.uri.pathSegments.last,
    );
  }

  DriverUploadPaths _pathsFromResponse(Map<String, dynamic> data) {
    final driver = data['driver'] as Map<String, dynamic>? ?? data;
    return DriverUploadPaths.fromDriverJson(driver);
  }
}

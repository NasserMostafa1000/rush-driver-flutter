import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';

class DriverOnlineRemoteDataSource {
  const DriverOnlineRemoteDataSource(this._dio);

  final Dio _dio;

  Future<bool> setOnline({
    required bool isOnline,
    double? latitude,
    double? longitude,
  }) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.driverOnline,
      data: {
        'is_online': isOnline,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      },
    );
    final data = ApiResponse.requireOk(res);
    final driver = data['driver'] as Map<String, dynamic>? ?? data;
    return driver['is_online'] == true;
  }
}

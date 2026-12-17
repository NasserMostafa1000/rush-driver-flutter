import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';

final driverLocationRemoteProvider = Provider<DriverLocationRemoteDataSource>(
  (ref) => DriverLocationRemoteDataSource(ref.watch(dioProvider)),
);

/// Sends the driver's live position.
class DriverLocationRemoteDataSource {
  const DriverLocationRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Response<Map<String, dynamic>>> send(
    double latitude,
    double longitude,
  ) =>
      _dio.patch<Map<String, dynamic>>(
        ApiConstants.driverLocation,
        data: {'latitude': latitude, 'longitude': longitude},
        options: Options(validateStatus: (s) => s != null && s < 500),
      );
}

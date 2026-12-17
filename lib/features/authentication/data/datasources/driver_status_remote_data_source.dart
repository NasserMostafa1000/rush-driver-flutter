import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';

final driverStatusRemoteProvider = Provider<DriverStatusRemoteDataSource>(
  (ref) => DriverStatusRemoteDataSource(ref.watch(dioProvider)),
);

/// Driver profile status and resubmission for review.
class DriverStatusRemoteDataSource {
  const DriverStatusRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Response<Map<String, dynamic>>> profile() =>
      _dio.get<Map<String, dynamic>>(ApiConstants.driverProfile);

  Future<Response<Map<String, dynamic>>> submit() =>
      _dio.post<Map<String, dynamic>>(ApiConstants.driverSubmit);
}

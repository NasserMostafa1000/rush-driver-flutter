import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/driver_earnings.dart';
import '../models/driver_earnings_model.dart';

class DriverEarningsRemoteDataSource {
  const DriverEarningsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<DriverEarnings> summary(EarningsPeriod period) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiConstants.driverEarnings,
      queryParameters: {'period': period.apiValue},
    );
    final data = ApiResponse.requireOk(res);
    return DriverEarningsModel.fromJson(
      Json.asMap(data['earnings'] ?? data),
      period: period,
    );
  }

  Future<void> requestWithdrawal(double amount) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.driverWalletPayouts,
      data: {'amount': amount},
    );
    ApiResponse.requireOk(res);
  }
}

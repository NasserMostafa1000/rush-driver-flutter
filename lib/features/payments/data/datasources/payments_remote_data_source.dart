import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';

final paymentsRemoteProvider = Provider<PaymentsRemoteDataSource>(
  (ref) => PaymentsRemoteDataSource(ref.watch(dioProvider)),
);

/// Wallet and loyalty requests.
class PaymentsRemoteDataSource {
  const PaymentsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Response<Map<String, dynamic>>> wallet() =>
      _dio.get<Map<String, dynamic>>(ApiConstants.driverWallet);

  Future<Response<Map<String, dynamic>>> loyalty() =>
      _dio.get<Map<String, dynamic>>(ApiConstants.loyalty);
}

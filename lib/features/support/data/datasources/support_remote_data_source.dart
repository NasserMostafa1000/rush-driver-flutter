import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';

final supportRemoteProvider = Provider<SupportRemoteDataSource>(
  (ref) => SupportRemoteDataSource(ref.watch(dioProvider)),
);

/// Help, support tickets and legal documents.
class SupportRemoteDataSource {
  const SupportRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Response<Map<String, dynamic>>> activeOrders() =>
      _dio.get<Map<String, dynamic>>(
        ApiConstants.driverOrders,
        queryParameters: {'scope': 'active'},
      );

  Future<Response<Map<String, dynamic>>> createTicket(
    Map<String, dynamic> data,
  ) =>
      _dio.post<Map<String, dynamic>>(ApiConstants.supportTickets, data: data);

  Future<Response<Map<String, dynamic>>> legal(String audience, String doc) =>
      _dio.get<Map<String, dynamic>>(ApiConstants.legal(audience, doc));
}

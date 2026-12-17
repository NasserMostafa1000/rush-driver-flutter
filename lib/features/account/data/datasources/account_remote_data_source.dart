import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../account_api.dart';

final accountRemoteProvider = Provider<AccountRemoteDataSource>(
  (ref) => AccountRemoteDataSource(ref.watch(dioProvider)),
);

/// Account deletion and recovery requests.
class AccountRemoteDataSource {
  const AccountRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Response<dynamic>> deletionSummary() =>
      _dio.get<dynamic>(ApiConstants.accountDeletionSummary).then(ensureOk);

  Future<Response<dynamic>> deleteAccount(Map<String, dynamic> body) =>
      _dio.post<dynamic>(ApiConstants.accountDelete, data: body).then(ensureOk);

  Future<Response<dynamic>> recoveryStatus(int id, String token) =>
      _dio.post<dynamic>(
        ApiConstants.recoveryStatus,
        data: {'id': id, 'status_token': token},
      ).then(ensureOk);

  Future<Response<dynamic>> recoveryOptions(String oldPhone) =>
      _dio.post<dynamic>(
        ApiConstants.recoveryOptions,
        data: {'old_phone': oldPhone},
      ).then(ensureOk);

  Future<Response<dynamic>> recoveryEmailCode(String oldPhone) =>
      _dio.post<dynamic>(
        ApiConstants.recoveryEmailCode,
        data: {'old_phone': oldPhone},
      ).then(ensureOk);

  Future<Response<dynamic>> submitRecovery(Object form) =>
      _dio.post<dynamic>(ApiConstants.recovery, data: form).then(ensureOk);
}

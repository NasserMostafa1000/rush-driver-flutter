import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/driver_order.dart';
import '../models/driver_order_model.dart';

class DriverOrdersRemoteDataSource {
  const DriverOrdersRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<DriverOrder>> available() async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiConstants.driverOrdersAvailable,
    );
    return _list(ApiResponse.requireOk(res)['orders']);
  }

  Future<List<DriverOrder>> active() async {
    return listByScope('active');
  }

  Future<List<DriverOrder>> listByScope(String scope) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiConstants.driverOrders,
      queryParameters: {'scope': scope},
    );
    return _list(ApiResponse.requireOk(res)['orders']);
  }

  Future<DriverOrder> get(String orderId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiConstants.driverOrder(orderId),
    );
    final data = ApiResponse.requireOk(res);
    return DriverOrderModel.fromJson(Json.asMap(data['order'] ?? data));
  }

  Future<DriverOrder> accept(String orderId) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.driverOrderAccept(orderId),
    );
    final data = ApiResponse.requireOk(res);
    return DriverOrderModel.fromJson(Json.asMap(data['order'] ?? data));
  }

  Future<void> reject(String orderId) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.driverOrderReject(orderId),
    );
    ApiResponse.requireOk(res);
  }

  Future<DriverOrder> markArrived({
    required String orderId,
    required String detailId,
    required String stopType,
    required double latitude,
    required double longitude,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.driverOrderArrive(orderId),
      data: {
        'detail_id': detailId,
        'stop_type': stopType,
        'latitude': latitude,
        'longitude': longitude,
      },
    );
    final data = ApiResponse.requireOk(res);
    return DriverOrderModel.fromJson(Json.asMap(data['order'] ?? data));
  }

  Future<({DriverOrder order, Map<String, dynamic>? fee})> cancelAtDropoff({
    required String orderId,
    required double latitude,
    required double longitude,
    String? reason,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.driverOrderCancel(orderId),
      data: {
        'latitude': latitude,
        'longitude': longitude,
        if (reason != null) 'reason': reason,
      },
    );
    final data = ApiResponse.requireOk(res);
    final feeRaw = data['cancellation_fee'];
    return (
      order: DriverOrderModel.fromJson(Json.asMap(data['order'] ?? data)),
      fee: feeRaw is Map<String, dynamic> ? feeRaw : null,
    );
  }

  Future<DriverOrder> markPickedUp(String orderId, String detailId) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '${ApiConstants.driverOrder(orderId)}/picked-up',
      data: {'detail_id': detailId},
    );
    final data = ApiResponse.requireOk(res);
    return DriverOrderModel.fromJson(Json.asMap(data['order'] ?? data));
  }

  Future<DriverOrder> markDelivered({
    required String orderId,
    required String detailId,
    String? deliveryCode,
    String? proofPath,
  }) async {
    Object? data = {
      'detail_id': detailId,
      if (deliveryCode != null) 'delivery_code': deliveryCode,
    };
    if (proofPath != null) {
      data = FormData.fromMap({
        'detail_id': detailId,
        if (deliveryCode != null) 'delivery_code': deliveryCode,
        'proof_image': await MultipartFile.fromFile(
          proofPath,
          filename: proofPath.split(RegExp(r'[\\/]')).last,
        ),
      });
    }
    final res = await _dio.post<Map<String, dynamic>>(
      '${ApiConstants.driverOrder(orderId)}/delivered',
      data: data,
    );
    final body = ApiResponse.requireOk(res);
    return DriverOrderModel.fromJson(Json.asMap(body['order'] ?? body));
  }

  List<DriverOrder> _list(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .map((e) => DriverOrderModel.fromJson(Json.asMap(e)))
        .toList(growable: false);
  }
}

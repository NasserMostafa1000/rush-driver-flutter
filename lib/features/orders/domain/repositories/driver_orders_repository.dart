import '../../../../core/utils/typedefs.dart';
import '../entities/driver_order.dart';

enum DriverOrdersScope {
  active,
  completed,
  cancelled,
}

abstract interface class DriverOrdersRepository {
  /// `GET /driver/orders/available`
  ResultFuture<List<DriverOrder>> available();

  /// `GET /driver/orders?scope=active`
  ResultFuture<List<DriverOrder>> active();

  /// `GET /driver/orders?scope=`
  ResultFuture<List<DriverOrder>> list(DriverOrdersScope scope);

  /// `GET /driver/orders/{id}`
  ResultFuture<DriverOrder> get(String orderId);

  /// `POST /driver/orders/{id}/accept`
  ResultFuture<DriverOrder> accept(String orderId);

  /// `POST /driver/orders/{id}/reject`
  ResultFuture<void> reject(String orderId);

  /// `POST /driver/orders/{id}/arrive` geofenced arrival
  ResultFuture<DriverOrder> markArrived({
    required String orderId,
    required String detailId,
    required String stopType,
    required double latitude,
    required double longitude,
  });

  /// `POST /driver/orders/{id}/cancel` after dropoff wait
  ResultFuture<({DriverOrder order, Map<String, dynamic>? fee})> cancelAtDropoff({
    required String orderId,
    required double latitude,
    required double longitude,
    String? reason,
  });

  /// `POST /driver/orders/{id}/picked-up` for one stop
  ResultFuture<DriverOrder> markPickedUp(String orderId, String detailId);

  /// `POST /driver/orders/{id}/delivered` for one stop
  ResultFuture<DriverOrder> markDelivered({
    required String orderId,
    required String detailId,
    String? deliveryCode,
    String? proofPath,
  });
}

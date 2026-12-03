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

  /// `POST /driver/orders/{id}/accept`
  ResultFuture<DriverOrder> accept(String orderId);

  /// `POST /driver/orders/{id}/reject`
  ResultFuture<void> reject(String orderId);

  /// `POST /driver/orders/{id}/picked-up`
  ResultFuture<DriverOrder> markPickedUp(String orderId);

  /// `POST /driver/orders/{id}/delivered`
  ResultFuture<DriverOrder> markDelivered({
    required String orderId,
    String? proofPath,
  });
}

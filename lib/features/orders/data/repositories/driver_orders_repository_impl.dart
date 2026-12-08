import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/driver_order.dart';
import '../../domain/repositories/driver_orders_repository.dart';
import '../datasources/driver_orders_remote_data_source.dart';

class DriverOrdersRepositoryImpl implements DriverOrdersRepository {
  const DriverOrdersRepositoryImpl(this._remote);

  final DriverOrdersRemoteDataSource _remote;

  @override
  ResultFuture<List<DriverOrder>> available() =>
      ResultMapper.guard(_remote.available);

  @override
  ResultFuture<List<DriverOrder>> active() =>
      ResultMapper.guard(_remote.active);

  @override
  ResultFuture<List<DriverOrder>> list(DriverOrdersScope scope) =>
      ResultMapper.guard(() => _remote.listByScope(scope.name));

  @override
  ResultFuture<DriverOrder> get(String orderId) =>
      ResultMapper.guard(() => _remote.get(orderId));

  @override
  ResultFuture<DriverOrder> accept(String orderId) =>
      ResultMapper.guard(() => _remote.accept(orderId));

  @override
  ResultFuture<void> reject(String orderId) =>
      ResultMapper.guard(() => _remote.reject(orderId));

  @override
  ResultFuture<DriverOrder> markPickedUp(String orderId, String detailId) =>
      ResultMapper.guard(() => _remote.markPickedUp(orderId, detailId));

  @override
  ResultFuture<DriverOrder> markDelivered({
    required String orderId,
    required String detailId,
    String? deliveryCode,
    String? proofPath,
  }) =>
      ResultMapper.guard(
        () => _remote.markDelivered(
          orderId: orderId,
          detailId: detailId,
          deliveryCode: deliveryCode,
          proofPath: proofPath,
        ),
      );
}

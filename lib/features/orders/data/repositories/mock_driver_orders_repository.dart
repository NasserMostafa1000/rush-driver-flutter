import 'package:dartz/dartz.dart';

import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/driver_order.dart';
import '../../domain/repositories/driver_orders_repository.dart';

class MockDriverOrdersRepository implements DriverOrdersRepository {
  MockDriverOrdersRepository();

  DriverOrder? _active;

  static final _demo = DriverOrder(
    id: 'RS-DEMO01',
    status: 'awaiting_driver',
    serviceName: 'Request Delivery',
    distanceKm: 6.8,
    earning: 65,
    pickupMinutes: 25,
    deliveryMinutes: 40,
    offerExpiresAt: DateTime.now().add(const Duration(minutes: 2)),
    details: const [
      DriverOrderStop(
        id: 1,
        pickupAddress: 'Dubai Marina Mall',
        dropoffAddress: 'Marina Plaza, Dubai Marina',
        senderName: 'Sara',
        senderPhone: '971501111111',
        receiverName: 'Omar',
        receiverPhone: '971502222222',
        transportation: 'car',
      ),
      DriverOrderStop(
        id: 2,
        pickupAddress: 'Dubai Marina Mall',
        dropoffAddress: 'Jumeirah Beach Residence',
        senderName: 'Sara',
        senderPhone: '971501111111',
        receiverName: 'Lina',
        receiverPhone: '971503333333',
        transportation: 'car',
      ),
      DriverOrderStop(
        id: 3,
        pickupAddress: 'Dubai Marina Mall',
        dropoffAddress: 'Al Reem Island, Abu Dhabi',
        senderName: 'Sara',
        senderPhone: '971501111111',
        receiverName: 'Hassan',
        receiverPhone: '971504444444',
        transportation: 'car',
      ),
    ],
  );

  @override
  ResultFuture<List<DriverOrder>> available() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    // No fake home offer — empty until a real/mock accept flow needs it.
    return const Right([]);
  }

  @override
  ResultFuture<List<DriverOrder>> active() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return Right(_active == null ? const [] : [_active!]);
  }

  @override
  ResultFuture<List<DriverOrder>> list(DriverOrdersScope scope) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return switch (scope) {
      DriverOrdersScope.active =>
        Right(_active == null ? const [] : [_active!]),
      DriverOrdersScope.completed => Right([
          DriverOrder(
            id: 'RS-2048',
            status: 'delivered',
            distanceKm: 6.8,
            earning: 65,
            orderedAt: DateTime.now(),
            details: _demo.details.take(1).toList(),
          ),
        ]),
      DriverOrdersScope.cancelled => Right([
          DriverOrder(
            id: 'RS-2015',
            status: 'cancelled',
            earning: 0,
            orderedAt: DateTime.now().subtract(const Duration(days: 2)),
            cancellationReason: 'Customer cancelled the order.',
            details: _demo.details.take(1).toList(),
          ),
        ]),
    };
  }

  @override
  ResultFuture<DriverOrder> accept(String orderId) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _active = DriverOrder(
      id: _demo.id,
      status: 'driver_assigned',
      serviceName: _demo.serviceName,
      distanceKm: _demo.distanceKm,
      earning: _demo.earning,
      pickupMinutes: _demo.pickupMinutes,
      deliveryMinutes: _demo.deliveryMinutes,
      details: _demo.details,
    );
    return Right(_active!);
  }

  @override
  ResultFuture<void> reject(String orderId) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return const Right(null);
  }

  @override
  ResultFuture<DriverOrder> markPickedUp(String orderId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final base = _active ?? _demo;
    _active = DriverOrder(
      id: base.id,
      status: 'picked_up',
      serviceName: base.serviceName,
      distanceKm: base.distanceKm,
      earning: base.earning,
      pickupMinutes: base.pickupMinutes,
      deliveryMinutes: base.deliveryMinutes,
      details: base.details,
    );
    return Right(_active!);
  }

  @override
  ResultFuture<DriverOrder> markDelivered({
    required String orderId,
    String? proofPath,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final base = _active ?? _demo;
    _active = DriverOrder(
      id: base.id,
      status: 'delivered',
      serviceName: base.serviceName,
      distanceKm: base.distanceKm,
      earning: base.earning,
      pickupMinutes: base.pickupMinutes,
      deliveryMinutes: base.deliveryMinutes,
      details: base.details,
    );
    return Right(_active!);
  }
}

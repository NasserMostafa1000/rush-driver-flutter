import 'package:dartz/dartz.dart';

import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/driver_order.dart';
import '../../domain/entities/trip_stop.dart';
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
        id: '1',
        pickupAddress: 'Dubai Marina Mall',
        dropoffAddress: 'Marina Plaza, Dubai Marina',
        senderName: 'Sara',
        senderPhone: '971501111111',
        receiverName: 'Omar',
        receiverPhone: '971502222222',
        transportation: 'car',
      ),
      DriverOrderStop(
        id: '2',
        pickupAddress: 'Dubai Marina Mall',
        dropoffAddress: 'Jumeirah Beach Residence',
        senderName: 'Sara',
        senderPhone: '971501111111',
        receiverName: 'Lina',
        receiverPhone: '971503333333',
        transportation: 'car',
      ),
      DriverOrderStop(
        id: '3',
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

  /// Rebuilds the demo order with the first [done] stops completed.
  DriverOrder _at(int done) {
    final details = _demo.details;
    final stops = [
      TripStop(
        isPickup: true,
        index: 1,
        total: 1,
        detailIds: [for (final d in details) d.id],
        name: details.first.pickupAddress,
        address: details.first.pickupAddress,
        done: done > 0,
      ),
      for (var i = 0; i < details.length; i++)
        TripStop(
          isPickup: false,
          index: i + 1,
          total: details.length,
          detailIds: [details[i].id],
          name: details[i].receiverName ?? details[i].dropoffAddress,
          address: details[i].dropoffAddress,
          done: done > i + 1,
        ),
    ];
    return _active = DriverOrder(
      id: _demo.id,
      status: done == 0
          ? 'driver_assigned'
          : (done == stops.length ? 'delivered' : 'picked_up'),
      serviceName: _demo.serviceName,
      distanceKm: _demo.distanceKm,
      earning: _demo.earning,
      pickupMinutes: _demo.pickupMinutes,
      deliveryMinutes: _demo.deliveryMinutes,
      details: details,
      stops: stops,
    );
  }

  int get _doneCount => _active?.stops.where((s) => s.done).length ?? 0;

  @override
  ResultFuture<DriverOrder> get(String orderId) async =>
      Right(_active ?? _demo);

  @override
  ResultFuture<DriverOrder> accept(String orderId) async => Right(_at(0));

  @override
  ResultFuture<void> reject(String orderId) async => const Right(null);

  @override
  ResultFuture<DriverOrder> markArrived({
    required String orderId,
    required String detailId,
    required String stopType,
    required double latitude,
    required double longitude,
  }) async =>
      Right(stopType == 'pickup' ? _at(0) : _at(1));

  @override
  ResultFuture<({DriverOrder order, Map<String, dynamic>? fee})> cancelAtDropoff({
    required String orderId,
    required double latitude,
    required double longitude,
    String? reason,
  }) async =>
      Right((
        order: DriverOrder(
          id: orderId,
          status: 'cancelled',
          details: _demo.details,
          cancellationReason: reason ?? 'Recipient unavailable',
        ),
        fee: const {
          'cancellation_fee_total': 15.0,
          'return_distance_fee': 10.0,
          'app_commission': 5.0,
        },
      ),);

  @override
  ResultFuture<DriverOrder> markPickedUp(
    String orderId,
    String detailId,
  ) async =>
      Right(_at(1));

  @override
  ResultFuture<DriverOrder> markDelivered({
    required String orderId,
    required String detailId,
    String? deliveryCode,
    String? proofPath,
  }) async =>
      Right(_at(_doneCount + 1));
}

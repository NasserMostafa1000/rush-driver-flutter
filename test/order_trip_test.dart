import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush_driver/core/services/storage_service.dart';
import 'package:rush_driver/features/orders/data/delivery_code_service.dart';
import 'package:rush_driver/features/orders/data/models/driver_order_model.dart';
import 'package:rush_driver/features/orders/data/repositories/mock_driver_orders_repository.dart';
import 'package:rush_driver/features/orders/presentation/providers/driver_orders_providers.dart';
import 'package:rush_driver/features/orders/presentation/providers/order_trip_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('trip visits the pickup, then each drop-off, and resumes', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        driverOrdersRepositoryProvider
            .overrideWithValue(MockDriverOrdersRepository()),
        deliveryCodeServiceProvider
            .overrideWithValue(DemoDeliveryCodeService()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(homeOrdersProvider.notifier).accept('RS-DEMO01');
    const arg = (orderId: 'RS-DEMO01', fromOffer: false);
    final sub = container.listen(orderTripProvider(arg), (_, __) {});
    final trip = container.read(orderTripProvider(arg).notifier);
    expect(sub.read()!.step, TripStep.toPickup);

    trip.arrivedPickup();
    for (var i = 0; i < 3; i++) {
      trip.toggleCheck(i);
    }
    expect(await trip.continueToDelivery(), isNull);

    for (var i = 1; i <= 3; i++) {
      expect(sub.read()!.step, TripStep.toDropoff);
      expect(sub.read()!.stop.index, i);
      expect(sub.read()!.isLastStop, i == 3);
      trip.arrivedDropoff();
      await trip.pickProof(camera: false).catchError((_) {});
      expect(await trip.confirmDelivery('123456'), isNull);
    }
    expect(sub.read()!.step, TripStep.complete);
  });

  test('receiver numbers become E.164', () {
    expect(DeliveryCodeService.e164('0501234567'), '+971501234567');
    expect(DeliveryCodeService.e164('+971 50 123 4567'), '+971501234567');
  });

  test('server stops and cash are read from the order', () {
    final order = DriverOrderModel.fromJson({
      'id': 'RSH-1',
      'status': 'picked_up',
      'payment_method': 'cash',
      'total': '30.00',
      'details': <dynamic>[],
      'stops': [
        {'type': 'pickup', 'index': 1, 'total': 1, 'detail_ids': ['A'], 'name': 'Store', 'done': true},
        {'type': 'dropoff', 'index': 1, 'total': 2, 'detail_ids': ['A'], 'name': 'Sara', 'done': true},
        {'type': 'dropoff', 'index': 2, 'total': 2, 'detail_ids': ['B'], 'name': 'Omar', 'done': false},
      ],
    });

    expect(order.nextStop!.name, 'Omar');
    expect(order.cashToCollect, 30);
  });
}

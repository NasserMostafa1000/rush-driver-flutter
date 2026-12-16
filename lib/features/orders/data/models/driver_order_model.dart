import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/driver_order.dart';
import '../../domain/entities/trip_stop.dart';

abstract final class DriverOrderModel {
  static DriverOrder fromJson(Map<String, dynamic> json) {
    final detailsRaw = json['details'];
    final details = <DriverOrderStop>[];
    if (detailsRaw is List) {
      for (final item in detailsRaw) {
        final m = Json.asMap(item);
        details.add(
          DriverOrderStop(
            id: (m['id'] ?? '').toString(),
            pickupAddress: _address(
              m['pickup_address'],
              m['pickup_building_name'],
              m['store_name'],
              m['pickup_apartment_number'],
            ),
            dropoffAddress: _address(
              m['dropoff_address'],
              m['dropoff_building_name'],
              null,
              m['dropoff_apartment_number'],
            ),
            pickupLat: m['pickup_latitude'] == null
                ? null
                : Json.toDouble(m['pickup_latitude']),
            pickupLng: m['pickup_longitude'] == null
                ? null
                : Json.toDouble(m['pickup_longitude']),
            dropoffLat: m['dropoff_latitude'] == null
                ? null
                : Json.toDouble(m['dropoff_latitude']),
            dropoffLng: m['dropoff_longitude'] == null
                ? null
                : Json.toDouble(m['dropoff_longitude']),
            senderName: Json.toStringOrNull(m['sender_name']),
            senderPhone: Json.toStringOrNull(m['sender_phone']),
            receiverName: Json.toStringOrNull(m['receiver_name']),
            receiverPhone: Json.toStringOrNull(m['receiver_phone']),
            storeName: Json.toStringOrNull(m['store_name']),
            transportation: Json.toStringOrNull(m['transportation']),
            dropoffNotes: Json.toStringOrNull(m['dropoff_notes']),
            pickupNotes: Json.toStringOrNull(m['pickup_notes']),
            deliveryPreference: Json.toStringOrNull(m['delivery_preference']),
            insideThePackage: Json.toStringOrNull(m['inside_the_package']),
            packageSize: Json.toStringOrNull(m['package_size']),
            collectPayment: m['collect_payment'] == true,
          ),
        );
      }
    }

    return DriverOrder(
      id: (json['id'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      serviceName: Json.toStringOrNull(json['service_name']),
      serviceId: (json['service_id'] as num?)?.toInt(),
      distanceKm: json['distance_km'] == null
          ? null
          : Json.toDouble(json['distance_km']),
      earning: json['driver_earning_amount'] == null
          ? null
          : Json.toDouble(json['driver_earning_amount']),
      pickupMinutes: json['estimated_pickup_minutes'] == null
          ? null
          : Json.toInt(json['estimated_pickup_minutes']),
      deliveryMinutes: json['estimated_delivery_minutes'] == null
          ? null
          : Json.toInt(json['estimated_delivery_minutes']),
      offerExpiresAt: _parseDate(json['offer_expires_at']),
      orderedAt: _parseDate(json['ordered_at'] ?? json['created_at']),
      deliveredAt: _parseDate(json['delivered_at']),
      cancellationReason: Json.toStringOrNull(json['cancellation_reason']),
      details: details,
      stops: _stops(json['stops']),
      cashToCollect: json['payment_method'] == 'cash'
          ? Json.toDouble(json['total'])
          : null,
      dropoffWaitStartedAt: _parseDate(json['dropoff_wait_started_at']),
      dropoffWaitMinutes: json['dropoff_wait_minutes'] == null
          ? 15
          : Json.toInt(json['dropoff_wait_minutes']),
      canDriverCancel: json['can_driver_cancel'] == true,
      paymentMethod: Json.toStringOrNull(json['payment_method']),
      payer: Json.toStringOrNull(json['payer']),
      total: json['total'] == null ? null : Json.toDouble(json['total']),
      appCommission: json['app_commission'] == null
          ? null
          : Json.toDouble(json['app_commission']),
      rushFee: Json.toDouble(json['rush_fee']),
      tipAmount: Json.toDouble(json['tip_amount']),
      isRush: json['is_rush'] == true,
      queuePosition: json['queue_position'] == null
          ? null
          : Json.toInt(json['queue_position']),
    );
  }

  static List<TripStop> _stops(Object? raw) {
    if (raw is! List) return const [];
    return raw.map((item) {
      final m = Json.asMap(item);
      final address = Json.toStringOrNull(m['address']);
      final name = Json.toStringOrNull(m['name']);
      return TripStop(
        isPickup: m['type'] == 'pickup',
        index: Json.toInt(m['index']),
        total: Json.toInt(m['total']),
        detailIds: [
          for (final id in (m['detail_ids'] as List? ?? const [])) '$id',
        ],
        name: name ?? address ?? '—',
        address: address ?? '—',
        phone: Json.toStringOrNull(m['phone']),
        notes: Json.toStringOrNull(m['notes']),
        lat: m['latitude'] == null ? null : Json.toDouble(m['latitude']),
        lng: m['longitude'] == null ? null : Json.toDouble(m['longitude']),
        done: m['done'] == true,
        buildingName: Json.toStringOrNull(m['building_name']),
        apartmentNumber: Json.toStringOrNull(m['apartment_number']),
        deliveryPreference: Json.toStringOrNull(m['delivery_preference']),
        collectPayment: m['collect_payment'] == true,
        collectAmount: m['collect_amount'] == null
            ? 0
            : Json.toDouble(m['collect_amount']),
      );
    }).toList(growable: false);
  }

  static String _address(
    Object? street,
    Object? building,
    Object? store, [
    Object? apartment,
  ]) {
    final parts = <String>[
      if (apartment != null && apartment.toString().trim().isNotEmpty)
        '#${apartment.toString().trim()}',
      if (store != null && store.toString().trim().isNotEmpty) store.toString(),
      if (building != null && building.toString().trim().isNotEmpty)
        building.toString(),
      if (street != null && street.toString().trim().isNotEmpty)
        street.toString(),
    ];
    return parts.isEmpty ? '—' : parts.join(' · ');
  }

  static DateTime? _parseDate(Object? v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString())?.toLocal();
  }
}

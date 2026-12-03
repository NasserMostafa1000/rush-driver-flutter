import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/driver_order.dart';

abstract final class DriverOrderModel {
  static DriverOrder fromJson(Map<String, dynamic> json) {
    final detailsRaw = json['details'];
    final details = <DriverOrderStop>[];
    if (detailsRaw is List) {
      for (final item in detailsRaw) {
        final m = Json.asMap(item);
        details.add(
          DriverOrderStop(
            id: Json.toInt(m['id']),
            pickupAddress: _address(
              m['pickup_address'],
              m['pickup_building_name'],
              m['store_name'],
            ),
            dropoffAddress: _address(
              m['dropoff_address'],
              m['dropoff_building_name'],
              null,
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
          ),
        );
      }
    }

    return DriverOrder(
      id: (json['id'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      serviceName: Json.toStringOrNull(json['service_name']),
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
      cancellationReason: Json.toStringOrNull(json['cancellation_reason']),
      details: details,
    );
  }

  static String _address(Object? street, Object? building, Object? store) {
    final parts = <String>[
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

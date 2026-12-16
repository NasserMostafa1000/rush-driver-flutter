import 'package:equatable/equatable.dart';

import 'trip_stop.dart';

/// One pickup→dropoff leg (request delivery can have many).
class DriverOrderStop extends Equatable {
  const DriverOrderStop({
    required this.id,
    required this.pickupAddress,
    required this.dropoffAddress,
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
    this.senderName,
    this.senderPhone,
    this.receiverName,
    this.receiverPhone,
    this.storeName,
    this.transportation,
    this.dropoffNotes,
    this.pickupNotes,
    this.deliveryPreference,
    this.insideThePackage,
    this.packageSize,
    this.collectPayment = false,
  });

  final String id;
  final String pickupAddress;
  final String dropoffAddress;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;
  final String? senderName;
  final String? senderPhone;
  final String? receiverName;
  final String? receiverPhone;
  final String? storeName;
  final String? transportation;
  final String? dropoffNotes;
  final String? pickupNotes;
  final String? deliveryPreference;
  final String? insideThePackage;
  final String? packageSize;
  final bool collectPayment;

  bool get isCar => transportation == 'car';

  @override
  List<Object?> get props => [id, pickupAddress, dropoffAddress];
}

class DriverOrder extends Equatable {
  const DriverOrder({
    required this.id,
    required this.status,
    required this.details,
    this.serviceName,
    this.serviceId,
    this.distanceKm,
    this.earning,
    this.pickupMinutes,
    this.deliveryMinutes,
    this.offerExpiresAt,
    this.orderedAt,
    this.deliveredAt,
    this.cancellationReason,
    this.stops = const [],
    this.cashToCollect,
    this.dropoffWaitStartedAt,
    this.dropoffWaitMinutes = 15,
    this.canDriverCancel = false,
    this.paymentMethod,
    this.payer,
    this.total,
    this.appCommission,
    this.rushFee = 0,
    this.tipAmount = 0,
    this.isRush = false,
    this.queuePosition,
  });

  final String id;
  final String status;
  final String? serviceName;

  /// 1 send package, 2 receive package, 3 personal shopping, 4 store delivery.
  final int? serviceId;

  /// Pickup is a shop only for shopping / store orders; packages go person to person.
  bool get pickupIsStore => serviceId == 3 || serviceId == 4;
  final double? distanceKm;
  final double? earning;
  final int? pickupMinutes;
  final int? deliveryMinutes;
  final DateTime? offerExpiresAt;
  final DateTime? orderedAt;
  final DateTime? deliveredAt;
  final String? cancellationReason;
  final List<DriverOrderStop> details;

  /// Every pickup, then every drop-off.
  final List<TripStop> stops;

  /// Amount to take in cash, or null when the order is already paid.
  final double? cashToCollect;

  final DateTime? dropoffWaitStartedAt;
  final int dropoffWaitMinutes;
  final bool canDriverCancel;

  /// cash | card. Card orders reach drivers only after they are paid.
  final String? paymentMethod;

  /// sender | receiver.
  final String? payer;
  final double? total;

  /// App commission kept by RUSH on this order.
  final double? appCommission;

  /// Flat Rush In Minutes fee kept by RUSH (0 for standard).
  final double rushFee;

  /// Customer tip (part of [total], paid to the driver).
  final double tipAmount;

  bool get paidOnline => paymentMethod == 'card';
  bool get receiverPays => payer == 'receiver';

  /// Rush orders need a free driver and block other offers.
  final bool isRush;

  /// Place in the driver's queue (1 = accepted first).
  final int? queuePosition;

  List<TripStop> get pickups =>
      stops.where((s) => s.isPickup).toList(growable: false);
  List<TripStop> get dropoffs =>
      stops.where((s) => !s.isPickup).toList(growable: false);

  /// Where to go now; null once everything is done.
  TripStop? get nextStop {
    for (final s in stops) {
      if (!s.done) return s;
    }
    return null;
  }

  bool get isOffer => status == 'awaiting_driver';
  bool get isActive => status == 'driver_assigned' || status == 'picked_up';
  bool get isCompleted => status == 'delivered';
  bool get isCancelled => status == 'cancelled';

  /// Car request-delivery: one shared pickup, many receivers/drop-offs.
  bool get hasMultipleDropoffs => details.length > 1;

  bool get isCarOrder =>
      details.any((d) => d.isCar) ||
      details.every((d) => d.transportation == null);

  DriverOrderStop? get pickupStop => details.isEmpty ? null : details.first;

  /// Single pickup label (store / address) — same origin for all receivers.
  String get pickupLabel {
    final s = pickupStop;
    if (s == null) return '—';
    final store = s.storeName?.trim();
    if (store != null && store.isNotEmpty) return store;
    return s.pickupAddress;
  }

  String get pickupAddressLine => pickupStop?.pickupAddress ?? '—';

  int get receiverCount => details.length;

  List<String> get receiverLabels => details
      .map(
        (d) => (d.receiverName?.trim().isNotEmpty ?? false)
            ? d.receiverName!.trim()
            : d.dropoffAddress.split(',').first.trim(),
      )
      .toList(growable: false);

  String get routeSummary {
    final pick = pickupLabel.split('·').first.trim();
    if (receiverCount > 1) {
      return '$pick · $receiverCount receivers';
    }
    final drop = details.isEmpty
        ? '—'
        : (details.first.receiverName?.trim().isNotEmpty ?? false)
            ? details.first.receiverName!.trim()
            : details.first.dropoffAddress.split(',').first.trim();
    return '$pick · $drop';
  }

  @override
  List<Object?> get props => [id, status, details, stops, orderedAt];
}

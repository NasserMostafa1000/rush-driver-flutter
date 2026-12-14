import 'package:equatable/equatable.dart';

/// One place to visit, in the order the server defines (`order.stops`).
/// The customer app shows the same list, so both sides always agree.
class TripStop extends Equatable {
  const TripStop({
    required this.isPickup,
    required this.index,
    required this.total,
    required this.detailIds,
    required this.name,
    required this.address,
    this.phone,
    this.notes,
    this.lat,
    this.lng,
    this.done = false,
    this.buildingName,
    this.apartmentNumber,
    this.deliveryPreference,
    this.collectPayment = false,
    this.collectAmount = 0,
  });

  final bool isPickup;

  /// 1-based position among stops of the same kind.
  final int index;
  final int total;
  final List<String> detailIds;
  final String name;
  final String address;
  /// Store or receiver to call; the delivery code goes to the receiver.
  final String? phone;
  final String? notes;
  final double? lat;
  final double? lng;
  final bool done;
  final String? buildingName;
  final String? apartmentNumber;

  /// Drop-off only: call_on_arrival, ring_the_bell, dont_knock_on_the_door, ...
  final String? deliveryPreference;

  /// Drop-off only: this receiver pays the driver (payer = receiver).
  final bool collectPayment;

  /// Drop-off only: goods value to collect here for the sender.
  final double collectAmount;

  @override
  List<Object?> get props => [isPickup, index, total, detailIds, name, done];
}

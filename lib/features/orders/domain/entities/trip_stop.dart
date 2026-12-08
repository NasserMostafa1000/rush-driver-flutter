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

  @override
  List<Object?> get props => [isPickup, index, total, detailIds, name, done];
}

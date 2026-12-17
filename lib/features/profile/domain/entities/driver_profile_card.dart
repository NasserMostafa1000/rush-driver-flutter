// driverVehicleKindProvider

class DriverProfileCard {
  const DriverProfileCard({
    required this.verified,
    this.serviceArea,
    this.vehicleTitle,
    this.vehicleColor,
    this.plateTail,
    this.transportation,
    this.rating,
    this.ratingsCount,
  });

  final bool verified;
  final String? serviceArea;
  final String? vehicleTitle;
  final String? vehicleColor;
  final String? plateTail;
  final String? transportation;
  final double? rating;
  final int? ratingsCount;
}

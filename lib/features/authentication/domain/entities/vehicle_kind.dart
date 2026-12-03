/// Driver vehicle choice during profile setup.
enum VehicleKind {
  motorcycle,
  car;

  /// Matches Rush-Backend `service_transportations.code`.
  String get apiCode => switch (this) {
        VehicleKind.motorcycle => 'motorcycle',
        VehicleKind.car => 'car',
      };

  String get displayModel => switch (this) {
        VehicleKind.motorcycle => 'Motorcycle',
        VehicleKind.car => 'Car',
      };
}

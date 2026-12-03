import '../../../../core/utils/typedefs.dart';

abstract interface class DriverOnlineRepository {
  /// `PATCH /driver/online`
  ResultFuture<bool> setOnline({
    required bool isOnline,
    double? latitude,
    double? longitude,
  });
}

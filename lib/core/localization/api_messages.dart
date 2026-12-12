import 'generated/app_localizations.dart';

/// Maps known API error codes (and their English fallbacks) to the active locale.
String localizeApiMessage(AppLocalizations l10n, String raw) {
  return switch (raw) {
    'driver_not_verified' ||
    'Driver must be approved before going online.' ||
    'Driver must be approved.' =>
      l10n.errDriverNotVerified,
    'vehicle_required' || 'Add a vehicle before going online.' =>
      l10n.errVehicleRequired,
    'location_required' || 'Location is required to go online.' =>
      l10n.errLocationRequired,
    'driver_busy' || 'Finish your current order first.' => l10n.errDriverBusy,
    'delivery_code_invalid' ||
    'delivery_code_required' =>
      l10n.errDeliveryCodeInvalid,
    'delivery_code_unavailable' => l10n.errDeliveryCodeUnavailable,
    'app_update_required' => l10n.errAppUpdateRequired,
    'order_unavailable' ||
    'not_found' =>
      l10n.errOrderUnavailable,
    'driver_offline' || 'Go online to receive and accept orders.' =>
      l10n.errDriverOffline,
    'too_far_from_stop' => l10n.errTooFarFromStop,
    'not_arrived' => l10n.errNotArrived,
    'wait_not_elapsed' => l10n.errWaitNotElapsed,
    'location_required' || 'Location is required to go online.' =>
      l10n.errLocationRequired,
    _ => raw,
  };
}

/// Prefer a known error code so the UI can localize it. Otherwise keep the message.
String apiFailureText({String? code, required String message}) {
  return switch (code) {
    'driver_not_verified' ||
    'vehicle_required' ||
    'location_required' ||
    'driver_busy' ||
    'delivery_code_invalid' ||
    'delivery_code_required' ||
    'app_update_required' ||
    'order_unavailable' ||
    'driver_offline' ||
    'too_far_from_stop' ||
    'not_arrived' ||
    'wait_not_elapsed' ||
    'location_required' =>
      code!,
    _ => message,
  };
}

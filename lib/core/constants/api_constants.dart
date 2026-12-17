/// Relative API paths for Rush-Backend (`/api/v1` via Dio [baseUrl]).
///
/// Hosts live in `ApiConfig` / `EnvConfig.apiBaseUrl` only.
/// Driver-specific endpoints will be added when features are implemented.
abstract final class ApiConstants {
  static const String headerContentType = 'Content-Type';
  static const String appVersion = '/app-version/driver';
  static const String headerAccept = 'Accept';
  static const String headerAuthorization = 'Authorization';
  static const String headerAcceptLanguage = 'Accept-Language';
  static const String contentTypeJson = 'application/json';

  // ── Auth ─────────────────────────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String phoneCheck = '/auth/phone/check';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String accountDeletionSummary = '/auth/account/deletion-summary';
  static const String accountDelete = '/auth/account/delete';
  static const String recoveryOptions = '/auth/recovery/options';
  static const String recoveryEmailCode = '/auth/recovery/email-code';
  static const String recovery = '/auth/recovery';
  static const String recoveryStatus = '/auth/recovery/status';
  static const String realtime = '/auth/realtime';
  static const String broadcastingAuth = '/auth/broadcasting/auth';
  static const String language = '/auth/language';
  static const String profile = '/auth/profile';
  static const String password = '/auth/password';
  static const String deviceTokens = '/auth/device-tokens';

  // ── Driver ops ───────────────────────────────────────────────────────────
  static const String driverProfile = '/driver/profile';
  static const String driverRatings = '/driver/ratings';
  static const String driverDocuments = '/driver/documents';
  static const String driverVehicle = '/driver/vehicle';
  static const String driverSubmit = '/driver/submit';
  static const String driverOnline = '/driver/online';
  static const String driverStatus = '/driver/status';

  /// Shared auth location endpoint (also used for customer live tracking).
  static const String driverLocation = '/auth/location';
  static const String driverOrders = '/driver/orders';
  static const String driverOrdersAvailable = '/driver/orders/available';
  static String driverOrder(String id) => '/driver/orders/$id';
  static String driverOrderAccept(String id) => '/driver/orders/$id/accept';
  static String driverOrderReject(String id) => '/driver/orders/$id/reject';
  static String driverOrderArrive(String id) => '/driver/orders/$id/arrive';
  static String driverOrderCancel(String id) => '/driver/orders/$id/cancel';
  static const String driverEarnings = '/driver/earnings';
  static const String driverWallet = '/driver/wallet';
  static const String driverWalletPayouts = '/driver/wallet/payouts';

  static const String notifications = '/notifications';
  static const String notificationsReadAll = '/notifications/read-all';
  static String notificationRead(String id) => '/notifications/$id/read';
  static const String supportTickets = '/support/tickets';

  /// Public loyalty settings (`aed_per_point`, invite rewards).
  static const String loyalty = '/loyalty';

  /// Public CMS legal docs (`audience` = customer|driver, `doc` = terms|privacy).
  static String legal(String audience, String doc) => '/legal/$audience/$doc';
}

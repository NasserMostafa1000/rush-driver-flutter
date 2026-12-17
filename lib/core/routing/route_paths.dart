/// Path constants for GoRouter. Never hard-code paths in UI.
abstract final class RoutePaths {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';
  static const String driverSetup = '/driver-setup';
  static const String home = '/home';
  static const String orders = '/orders';
  static const String earnings = '/earnings';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String editVehicle = '/edit-vehicle';
  static const String documents = '/documents';
  static const String notifications = '/notifications';
  static const String ratingsFeedback = '/ratings-feedback';
  static const String helpSupport = '/help-support';
  static const String wallet = '/wallet';
  static const String addBankAccount = '/payout/bank';
  static const String addZiinaAccount = '/payout/ziina';
  static const String loyaltyPoints = '/loyalty-points';
  static const String terms = '/terms';
  static const String privacy = '/privacy';
  static const String deleteAccount = '/delete-account';
  static const String recoverAccount = '/recover-account';
  static const String recoveryPending = '/recover-account/pending';
  static const String trip = '/trip/:orderId';

  static String tripPath(String orderId, {bool fromOffer = false}) =>
      '/trip/$orderId${fromOffer ? '?offer=1' : ''}';
}

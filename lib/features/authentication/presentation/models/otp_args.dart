import '../../domain/entities/app_user.dart';

/// Arguments passed to the OTP screen via `GoRouter.extra`.
class OtpArgs {
  const OtpArgs({
    required this.phone,
    this.isRegister = false,
    this.name = '',
    this.googleToken,
    this.socialProvider = AuthProvider.google,
  });

  final String phone;
  final bool isRegister;
  final String name;

  /// Google ID token. When set, the verified phone finishes a Google login.
  final String? googleToken;

  /// Which provider issued [googleToken] (Google or Apple).
  final AuthProvider socialProvider;
}

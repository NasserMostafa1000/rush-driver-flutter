/// Arguments passed to the OTP screen via `GoRouter.extra`.
class OtpArgs {
  const OtpArgs({
    required this.phone,
    this.isRegister = false,
    this.name = '',
  });

  final String phone;
  final bool isRegister;
  final String name;
}

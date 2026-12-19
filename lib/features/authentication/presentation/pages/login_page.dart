import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_pill_button.dart';
import '../../data/apple_sign_in.dart';
import '../../data/google_sign_in.dart';
import '../../domain/entities/app_user.dart';
import '../models/otp_args.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

/// Driver sign-in: phone OTP, Google, or Apple — no store name.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  AuthProvider? _socialLoading;
  bool _checkingPhone = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  /// The number may belong to a customer account (one phone = one account).
  Future<void> _explainMissing(String phone) async {
    final any =
        await ref.read(authRepositoryProvider).phoneExists(phone: phone);
    if (!mounted) return;
    final usedElsewhere = any.fold((_) => false, (e) => e);
    setState(
      () => _error = usedElsewhere
          ? context.l10n.phoneUsedByCustomer
          : context.l10n.accountNotFound,
    );
  }

  /// Login only: existing phone → OTP. Unknown numbers stay on this screen.
  Future<void> _continueWithPhone() async {
    if (_checkingPhone) return;
    if (!_formKey.currentState!.validate()) return;
    final phone = Formatters.uaePhone(_phone.text);
    setState(() {
      _error = null;
      _checkingPhone = true;
    });
    final result = await ref.read(authRepositoryProvider).phoneExists(
          phone: phone,
          userType: UserType.driver.name,
        );
    if (!mounted) return;
    setState(() => _checkingPhone = false);
    result.fold(
      (failure) => setState(() => _error = failure.message),
      (exists) {
        if (!exists) {
          _explainMissing(phone);
          return;
        }
        context.push(
          RoutePaths.otp,
          extra: OtpArgs(phone: phone),
        );
      },
    );
  }

  Future<void> _continueWithSocial(AuthProvider provider) async {
    if (provider == AuthProvider.apple && !appleSignInSupported) {
      setState(() {
        _socialLoading = null;
        _error = tr('Apple sign-in is available on iPhone only.');
      });
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    final phone = Formatters.uaePhone(_phone.text);
    setState(() {
      _socialLoading = provider;
      _error = null;
    });
    try {
      final google = provider == AuthProvider.apple
          ? await signInWithApple()
          : await signInWithGoogle();
      if (!mounted) return;
      if (google == null) {
        setState(() => _socialLoading = null);
        return;
      }
      final result = await ref.read(authRepositoryProvider).phoneExists(
            phone: phone,
            userType: UserType.driver.name,
          );
      if (!mounted) return;
      setState(() => _socialLoading = null);
      result.fold(
        (failure) => setState(() => _error = failure.message),
        (exists) {
          if (!exists) {
            _explainMissing(phone);
            return;
          }
          context.push(
            RoutePaths.otp,
            extra: OtpArgs(
              phone: phone,
              name: google.name ?? '',
              googleToken: google.idToken,
              socialProvider: provider,
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _socialLoading = null;
        _error = e.toString();
      });
    }
  }

  /// Create Account: verify the phone by SMS first, then continue to setup.
  void _startCreateAccount() => context.push(RoutePaths.register);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: Column(
        children: [
          AuthScreenHeader(
            logoOnly: true,
            title: l10n.welcomeBack,
            subtitle: l10n.signInSubtitle,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 24 + bottom),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PhoneField(
                      controller: _phone,
                      label: l10n.mobileNumber,
                      textInputAction: TextInputAction.done,
                      validator: (v) => Formatters.isValidUaeMobile(v ?? '')
                          ? null
                          : l10n.invalidPhone,
                    ),
                    const SizedBox(height: 22),
                    const OrDivider(),
                    const SizedBox(height: 18),
                    SocialButton(
                      label: l10n.continueWithGoogle,
                      loading: _socialLoading == AuthProvider.google,
                      leading: Image.asset(
                        AssetPaths.iconGoogle,
                        width: 24,
                        height: 24,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.g_mobiledata_rounded,
                          size: 24,
                        ),
                      ),
                      onPressed: () => _continueWithSocial(AuthProvider.google),
                    ),
                    const SizedBox(height: 12),
                    SocialButton(
                      label: l10n.continueWithApple,
                      loading: _socialLoading == AuthProvider.apple,
                      leading: Image.asset(
                        AssetPaths.iconApple,
                        width: 24,
                        height: 24,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.apple, size: 24),
                      ),
                      onPressed: () => _continueWithSocial(AuthProvider.apple),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    PrimaryPillButton(
                      label: l10n.signIn,
                      loading: _checkingPhone,
                      onPressed: _continueWithPhone,
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: TextButton(
                        onPressed: _startCreateAccount,
                        child: Text.rich(
                          TextSpan(
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.grey700,
                            ),
                            children: [
                              TextSpan(text: '${l10n.newToRush} '),
                              TextSpan(
                                text: l10n.createAccount,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            context.push(RoutePaths.recoverAccount),
                        child: Text(
                          tr('Lost access to your account?'),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.grey700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

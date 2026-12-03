import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_pill_button.dart';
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
  bool _creatingAccount = false;
  bool _checkingPhone = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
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
          setState(() => _error = context.l10n.accountNotFound);
          return;
        }
        context.push(
          RoutePaths.otp,
          extra: OtpArgs(phone: phone),
        );
      },
    );
  }

  String get _postAuthRoute {
    final setupDone = ref.read(sharedPreferencesProvider).getBool(
          StorageKeys.driverSetupCompleted,
        ) ??
        false;
    return setupDone ? RoutePaths.home : RoutePaths.driverSetup;
  }

  Future<void> _continueWithSocial(AuthProvider provider) async {
    setState(() {
      _socialLoading = provider;
      _error = null;
    });
    try {
      if (provider != AuthProvider.google) {
        setState(() {
          _socialLoading = null;
          _error = 'Apple sign-in is not available yet.';
        });
        return;
      }
      final google = await signInWithGoogle();
      if (!mounted) return;
      if (google == null) {
        setState(() => _socialLoading = null);
        return;
      }
      String? phone;
      if (Formatters.isValidUaeMobile(_phone.text)) {
        phone = Formatters.uaePhone(_phone.text);
      }
      final result = await ref.read(authRepositoryProvider).login(
            provider: AuthProvider.google,
            phone: phone,
            socialToken: google.idToken,
            userType: UserType.driver.name,
          );
      if (!mounted) return;
      setState(() => _socialLoading = null);
      result.fold(
        (failure) => setState(() => _error = failure.message),
        (session) {
          ref.read(authControllerProvider.notifier).signIn(session);
          context.go(_postAuthRoute);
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

  /// Create Account: open 3-step setup immediately (login phone field not used).
  Future<void> _startCreateAccount() async {
    if (_creatingAccount) return;
    final language =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    setState(() {
      _error = null;
      _creatingAccount = true;
    });
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(StorageKeys.driverSetupCompleted);

    // Provisional session so setup can upload docs; real phone comes in setup.
    final stamp = DateTime.now().millisecondsSinceEpoch.toString();
    final provisionalPhone = '+9715${stamp.substring(stamp.length - 8)}';
    final result = await ref.read(authRepositoryProvider).register(
          provider: AuthProvider.phone,
          name: 'Rush Captain',
          phone: provisionalPhone,
          preferredLanguage: language,
        );
    if (!mounted) return;
    setState(() => _creatingAccount = false);
    result.fold(
      (failure) => setState(() => _error = failure.message),
      (session) {
        ref.read(authControllerProvider.notifier).signIn(session);
        context.go(RoutePaths.driverSetup);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          AuthScreenHeader(
            title: l10n.welcomeBack,
            subtitle: l10n.signInSubtitle,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, 22, 24, 24 + bottom),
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
                      onPressed: () =>
                          _continueWithSocial(AuthProvider.google),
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
                      onPressed: () =>
                          _continueWithSocial(AuthProvider.apple),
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
                        onPressed:
                            _creatingAccount ? null : _startCreateAccount,
                        child: _creatingAccount
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                ),
                              )
                            : Text.rich(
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
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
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

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_pill_button.dart';
import '../models/otp_args.dart';
import '../widgets/auth_widgets.dart';

/// Driver register — name + phone only (no store fields).
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _agreed = false;
  bool _showAgreeError = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _continue() {
    final valid = _formKey.currentState!.validate();
    if (!_agreed) {
      setState(() => _showAgreeError = true);
      return;
    }
    if (!valid) return;
    context.push(
      RoutePaths.otp,
      extra: OtpArgs(
        phone: Formatters.uaePhone(_phone.text),
        isRegister: true,
        name: _name.text.trim(),
      ),
    );
  }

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
            title: l10n.registerTitle,
            subtitle: l10n.registerSubtitle,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottom),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF5E6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.pedal_bike_rounded,
                            size: 16,
                            color: Color(0xFF245501),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              l10n.registerInfo,
                              style: const TextStyle(
                                color: Color(0xFF245501),
                                fontSize: 12,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: _name,
                      label: l10n.fullName,
                      required: true,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    PhoneField(
                      controller: _phone,
                      label: l10n.mobileNumber,
                      textInputAction: TextInputAction.done,
                      validator: (v) => Formatters.isValidUaeMobile(v ?? '')
                          ? null
                          : l10n.invalidPhone,
                    ),
                    const SizedBox(height: 28),
                    _AgreeTerms(
                      value: _agreed,
                      showError: _showAgreeError,
                      onChanged: (v) => setState(() {
                        _agreed = v;
                        if (v) _showAgreeError = false;
                      }),
                    ),
                    const SizedBox(height: 22),
                    PrimaryPillButton(
                      label: l10n.createAccount,
                      onPressed: _continue,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 56,
                      child: OutlinedButton(
                        onPressed: () => context.go(RoutePaths.login),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.grey900,
                          side: const BorderSide(color: Color(0xFFE5E7E2)),
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        child: Text(l10n.alreadyHaveAccount),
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

/// Terms + privacy consent, as in the Figma sign-up screen.
class _AgreeTerms extends StatelessWidget {
  const _AgreeTerms({
    required this.value,
    required this.showError,
    required this.onChanged,
  });

  final bool value;
  final bool showError;
  final ValueChanged<bool> onChanged;

  static const _muted = Color(0xFF71806B);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const link = TextStyle(
      color: AppColors.primary,
      decoration: TextDecoration.underline,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 20,
                height: 20,
                margin: const EdgeInsetsDirectional.only(end: 10, top: 1),
                decoration: BoxDecoration(
                  color: value ? AppColors.primary : AppColors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: showError ? AppColors.error : AppColors.primary,
                    width: 1.5,
                  ),
                ),
                child: value
                    ? const Icon(Icons.check, size: 14, color: AppColors.white)
                    : null,
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                    children: [
                      TextSpan(text: l10n.agreePrefix),
                      TextSpan(
                        text: l10n.termsOfService,
                        style: link,
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => context.push(RoutePaths.terms),
                      ),
                      TextSpan(text: l10n.agreeAnd),
                      TextSpan(
                        text: l10n.privacyPolicy,
                        style: link,
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => context.push(RoutePaths.privacy),
                      ),
                      TextSpan(text: l10n.agreeSuffix),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showError) ...[
          const SizedBox(height: 6),
          Text(
            l10n.agreeRequired,
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

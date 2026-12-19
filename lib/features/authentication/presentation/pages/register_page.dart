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

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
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
            title: l10n.createAccount,
            subtitle: l10n.createAccountSubtitle,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, 22, 24, 24 + bottom),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                    PrimaryPillButton(
                      label: l10n.continueLabel,
                      onPressed: _continue,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: () => context.go(RoutePaths.login),
                        child: Text(
                          l10n.alreadyHaveAccount,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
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

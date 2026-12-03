import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/info_banner.dart';
import '../../../../shared/widgets/primary_pill_button.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/vehicle_kind.dart';
import '../models/otp_args.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/otp_digit_box.dart';

export '../models/otp_args.dart';

part 'otp_footer.dart';
part 'otp_logic.dart';

/// Verify your number via Firebase Phone Auth, then create/login the Rush session.
class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.args});

  final OtpArgs args;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends _OtpLogic {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = _controller.text;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          AuthScreenHeader(
            title: l10n.verifyNumber,
            subtitle: l10n.otpEnterCode,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, 22, 24, 24 + bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.args.phone,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.grey900,
                          ),
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          l10n.otpChangeNumber,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Stack(
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (var i = 0; i < 6; i++)
                              OtpDigitBox(
                                char: i < code.length ? code[i] : '',
                                active: i == code.length && _focus.hasFocus,
                                error: _error != null,
                              ),
                          ],
                        ),
                      ),
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0,
                          child: TextField(
                            controller: _controller,
                            focusNode: _focus,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (v) {
                              setState(() => _error = null);
                              if (v.length == 6) _verify();
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _OtpFooter(
                    seconds: _seconds,
                    timerLabel: _timerLabel,
                    onResend: _seconds == 0 && !_sending
                        ? () {
                            _sendCode();
                          }
                        : null,
                    loading: _loading || _sending,
                    canVerify: code.length == 6 && _verificationId != null,
                    onVerify: _verify,
                    showDemoHint: EnvConfig.useMock,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

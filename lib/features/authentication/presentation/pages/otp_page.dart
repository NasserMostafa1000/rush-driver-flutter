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

/// Verify your number via Firebase Phone Auth, then create/login the Rush session.
class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.args});

  final OtpArgs args;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _seconds = 60;
  bool _loading = false;
  bool _sending = false;
  String? _error;
  String? _verificationId;
  int? _resendToken;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focus.requestFocus();
      _sendCode();
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 1) t.cancel();
      if (mounted) setState(() => _seconds = (_seconds - 1).clamp(0, 99));
    });
  }

  String get _timerLabel {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _sendCode() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: widget.args.phone,
        forceResendingToken: _resendToken,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) async {
          await _finishWithCredential(credential);
        },
        verificationFailed: (e) {
          if (!mounted) return;
          setState(() {
            _sending = false;
            _error = e.message ?? e.code;
          });
        },
        codeSent: (verificationId, resendToken) {
          if (!mounted) return;
          setState(() {
            _sending = false;
            _verificationId = verificationId;
            _resendToken = resendToken;
          });
          _startTimer();
        },
        codeAutoRetrievalTimeout: (verificationId) {
          if (!mounted) return;
          setState(() => _verificationId = verificationId);
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _verify() async {
    final code = _controller.text.trim();
    final verificationId = _verificationId;
    if (code.length != 6 || verificationId == null) {
      setState(() => _error = context.l10n.invalidOtp);
      return;
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: code,
    );
    await _finishWithCredential(credential);
  }

  Future<void> _finishWithCredential(PhoneAuthCredential credential) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await FirebaseAuth.instance.signInWithCredential(credential);
      final idToken = await result.user?.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        throw Exception('Missing Firebase ID token');
      }

      final args = widget.args;
      final repo = ref.read(authRepositoryProvider);
      final sessionResult = args.isRegister
          ? await repo.register(
              provider: AuthProvider.phone,
              name: args.name.isEmpty ? 'Rush Captain' : args.name,
              phone: args.phone,
              socialToken: idToken,
              preferredLanguage: ref.read(localeProvider).languageCode,
            )
          : await repo.login(
              provider: AuthProvider.phone,
              phone: args.phone,
              socialToken: idToken,
            );
      if (!mounted) return;

      final session = sessionResult.fold(
        (failure) {
          setState(() {
            _loading = false;
            _error = failure.message;
          });
          return null;
        },
        (s) => s,
      );
      if (session == null || !mounted) return;

      ref.read(authControllerProvider.notifier).signIn(session);
      final prefs = ref.read(sharedPreferencesProvider);
      if (args.isRegister) {
        await prefs.remove(StorageKeys.driverSetupCompleted);
        await prefs.remove(StorageKeys.driverVehicleKind);
      } else if (EnvConfig.useMock) {
        await prefs.setBool(StorageKeys.driverSetupCompleted, true);
        await prefs.setString(
          StorageKeys.driverVehicleKind,
          VehicleKind.car.apiCode,
        );
      } else {
        await _markSetupIfApproved(prefs);
      }
      final setupDone = prefs.getBool(StorageKeys.driverSetupCompleted) ?? false;
      final needsSetup = args.isRegister || !setupDone;
      if (!mounted) return;
      context.go(needsSetup ? RoutePaths.driverSetup : RoutePaths.home);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message ?? e.code;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _markSetupIfApproved(SharedPreferences prefs) async {
    try {
      final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
            ApiConstants.driverProfile,
          );
      final data = res.data;
      final driver = (data?['driver'] as Map<String, dynamic>?) ?? data;
      if (driver == null || driver['verification_status'] != 'approved') {
        return;
      }
      await prefs.setBool(StorageKeys.driverSetupCompleted, true);
      final vehicle = driver['vehicle'] as Map<String, dynamic>?;
      final code = (vehicle?['transportation'] ?? vehicle?['code'] ?? 'car')
          .toString();
      await prefs.setString(
        StorageKeys.driverVehicleKind,
        code == 'motorcycle'
            ? VehicleKind.motorcycle.apiCode
            : VehicleKind.car.apiCode,
      );
    } catch (_) {
      // Keep local setup flag unchanged if profile fetch fails.
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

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

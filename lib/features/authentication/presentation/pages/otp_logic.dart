part of 'otp_page.dart';

/// SMS code sending and verification behind the OTP page.
abstract class _OtpLogic extends ConsumerState<OtpPage> {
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
      final result =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final idToken = await result.user?.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        throw Exception('Missing Firebase ID token');
      }

      final args = widget.args;
      final repo = ref.read(authRepositoryProvider);
      final googleToken = args.googleToken;
      final sessionResult = googleToken != null
          ? await repo.login(
              provider: AuthProvider.google,
              phone: args.phone,
              socialToken: googleToken,
              otpToken: idToken,
              userType: UserType.driver.name,
            )
          : args.isRegister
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
                  userType: UserType.driver.name,
                );
      if (!mounted) return;

      // Number already has an account: this is a login, not a sign-up.
      var outcome = sessionResult;
      var createdNow = args.isRegister && googleToken == null;
      final alreadyExists = outcome.fold(
        (failure) =>
            failure.code == 'account_exists' ||
            failure.message.toLowerCase().contains('already exists'),
        (_) => false,
      );
      if (createdNow && alreadyExists) {
        createdNow = false;
        outcome = await repo.login(
          provider: AuthProvider.phone,
          phone: args.phone,
          socialToken: idToken,
          userType: UserType.driver.name,
        );
        if (!mounted) return;
      }

      final session = outcome.fold(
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
      if (createdNow) {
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
      final setupDone =
          prefs.getBool(StorageKeys.driverSetupCompleted) ?? false;
      final needsSetup = createdNow || !setupDone;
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
      final code =
          (vehicle?['transportation'] ?? vehicle?['code'] ?? 'car').toString();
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
}

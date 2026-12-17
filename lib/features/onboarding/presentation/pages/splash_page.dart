import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../account/data/datasources/recovery_pending_store.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../providers/onboarding_providers.dart';
import '../widgets/rush_animated_splash.dart';

/// Same splash as the customer app — cream canvas + Rush wordmark.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  Timer? _timer;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
      RushAnimatedSplash.duration + const Duration(milliseconds: 600),
      _goNext,
    );
  }

  void _goNext() {
    if (!mounted || _left) return;
    _left = true;
    final auth = ref.read(authControllerProvider);
    final onboarded = ref.read(onboardingCompletedProvider);
    final setupDone = ref.read(sharedPreferencesProvider).getBool(
              StorageKeys.driverSetupCompleted,
            ) ??
        false;
    final waitingRecovery = !auth.isAuthenticated &&
        PendingRecovery.read(ref.read(sharedPreferencesProvider)) != null;
    if (waitingRecovery) {
      context.go(RoutePaths.recoveryPending);
    } else if (auth.isAuthenticated) {
      context.go(setupDone ? RoutePaths.home : RoutePaths.driverSetup);
    } else if (!onboarded) {
      context.go(RoutePaths.welcome);
    } else {
      context.go(RoutePaths.login);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RushAnimatedSplash.background,
      body: RushAnimatedSplash(onFinished: _goNext),
    );
  }
}

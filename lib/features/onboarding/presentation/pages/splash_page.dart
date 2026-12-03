import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../providers/onboarding_providers.dart';
import '../widgets/rush_splash_mark.dart';

/// Same splash as the customer app — cream canvas + Rush wordmark.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late final AnimationController _fade;

  static const _bg = Color(0xFFF7F7F5);

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();
    _timer = Timer(const Duration(milliseconds: 1400), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    final auth = ref.read(authControllerProvider);
    final onboarded = ref.read(onboardingCompletedProvider);
    final setupDone = ref.read(sharedPreferencesProvider).getBool(
          StorageKeys.driverSetupCompleted,
        ) ??
        false;
    if (auth.isAuthenticated) {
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
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final markWidth = (w * 0.78).clamp(240.0, 340.0);

    return Scaffold(
      backgroundColor: _bg,
      body: FadeTransition(
        opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOut),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: RushSplashMark(width: markWidth),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_config.dart';
import 'core/localization/generated/app_localizations.dart';
import 'core/localization/locale_provider.dart';
import 'core/localization/tr.dart';
import 'core/network/session_expiry.dart';
import 'core/routing/app_router.dart';
import 'core/routing/route_paths.dart';
import 'core/services/push_notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/app_update/presentation/widgets/app_update_gate.dart';
import 'features/authentication/presentation/providers/auth_providers.dart';
import 'features/orders/presentation/providers/driver_offers_realtime.dart';

/// Root application widget — Rush Driver.
class RushDriverApp extends ConsumerStatefulWidget {
  const RushDriverApp({super.key});

  @override
  ConsumerState<RushDriverApp> createState() => _RushDriverAppState();
}

class _RushDriverAppState extends ConsumerState<RushDriverApp> {
  @override
  void initState() {
    super.initState();
    ref.read(sessionExpiryProvider).onExpired = _onSessionExpired;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final push = ref.read(pushNotificationServiceProvider);
      await push.start();
      if (ref.read(authControllerProvider).isAuthenticated) {
        await push.registerCurrentToken();
      }
    });
  }

  @override
  void dispose() {
    ref.read(sessionExpiryProvider).onExpired = null;
    super.dispose();
  }

  /// Signs out and returns to sign-in when the API rejects the session.
  Future<void> _onSessionExpired() async {
    if (!mounted) return;
    if (!ref.read(authControllerProvider).isAuthenticated) return;
    await ref.read(authControllerProvider.notifier).signOut();
    if (!mounted) return;
    final router = ref.read(appRouterProvider);
    final path = router.state.uri.path;
    if (path == RoutePaths.login ||
        path == RoutePaths.register ||
        path == RoutePaths.otp ||
        path == RoutePaths.splash) {
      return;
    }
    router.go(RoutePaths.login);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (previous, next) {
      if (next.isAuthenticated && previous?.isAuthenticated != true) {
        ref.read(pushNotificationServiceProvider).registerCurrentToken();
      }
    });

    ref.watch(driverOffersRealtimeProvider);
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeProvider);
    trLanguage = locale.languageCode;

    return MaterialApp.router(
      // Remount when language changes so shell/tabs/bottom-nav pick new l10n.
      key: ValueKey('rush-driver-${locale.languageCode}'),
      title: AppConfig.displayName,
      debugShowCheckedModeBanner: AppConfig.showDebugBanner,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // The screens are designed white; following the phone's dark mode hid
      // text (white on white), so the driver app always uses the light theme.
      themeMode: ThemeMode.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: (locales, supported) {
        final code = locale.languageCode;
        for (final l in supported) {
          if (l.languageCode == code) return l;
        }
        return const Locale('en');
      },
      localeResolutionCallback: (device, supported) {
        final code = locale.languageCode;
        for (final l in supported) {
          if (l.languageCode == code) return l;
        }
        return const Locale('en');
      },
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        final overlay = AppTheme.systemUiFor(brightness);
        SystemChrome.setSystemUIOverlayStyle(overlay);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay,
          child: AppUpdateGate(child: child ?? const SizedBox.shrink()),
        );
      },
    );
  }
}

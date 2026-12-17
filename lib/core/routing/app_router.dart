import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/presentation/pages/delete_account_page.dart';
import '../../features/account/presentation/pages/recover_account_page.dart';
import '../../features/account/presentation/pages/recovery_pending_page.dart';
import '../../features/authentication/presentation/pages/driver_setup_page.dart';
import '../../features/authentication/presentation/pages/login_page.dart';
import '../../features/authentication/presentation/pages/otp_page.dart';
import '../../features/authentication/presentation/pages/register_page.dart';
import '../../features/earnings/presentation/pages/earnings_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/home_shell_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/onboarding/presentation/pages/splash_page.dart';
import '../../features/onboarding/presentation/pages/welcome_page.dart';
import '../../features/orders/presentation/pages/order_trip_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/payments/presentation/pages/loyalty_points_page.dart';
import '../../features/payments/presentation/pages/payout_account_page.dart';
import '../../features/payments/presentation/pages/wallet_page.dart';
import '../../features/profile/presentation/pages/driver_documents_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/ratings_feedback_page.dart';
import '../../features/support/presentation/pages/help_support_page.dart';
import '../../features/support/presentation/pages/legal_document_page.dart';
import '../../features/vehicle/presentation/pages/edit_vehicle_page.dart';
import 'route_names.dart';
import 'route_paths.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Splash → Welcome → Onboarding → Login → Shell (Home / Orders / …).
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: RoutePaths.welcome,
        name: RouteNames.welcome,
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: RoutePaths.onboarding,
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RoutePaths.register,
        name: RouteNames.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: RoutePaths.otp,
        name: RouteNames.otp,
        builder: (context, state) {
          final args = state.extra;
          if (args is OtpArgs) return OtpPage(args: args);
          return const LoginPage();
        },
      ),
      GoRoute(
        path: RoutePaths.driverSetup,
        name: RouteNames.driverSetup,
        builder: (context, state) => const DriverSetupPage(),
      ),
      GoRoute(
        path: RoutePaths.trip,
        name: RouteNames.trip,
        builder: (context, state) {
          final id = state.pathParameters['orderId'] ?? '';
          final fromOffer = state.uri.queryParameters['offer'] == '1';
          return OrderTripPage(orderId: id, fromOffer: fromOffer);
        },
      ),
      GoRoute(
        path: RoutePaths.editProfile,
        name: RouteNames.editProfile,
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        path: RoutePaths.wallet,
        name: RouteNames.wallet,
        builder: (context, state) => const WalletPage(),
      ),
      GoRoute(
        path: RoutePaths.addBankAccount,
        name: RouteNames.addBankAccount,
        builder: (context, state) => const PayoutAccountPage(ziina: false),
      ),
      GoRoute(
        path: RoutePaths.addZiinaAccount,
        name: RouteNames.addZiinaAccount,
        builder: (context, state) => const PayoutAccountPage(ziina: true),
      ),
      GoRoute(
        path: RoutePaths.editVehicle,
        name: RouteNames.editVehicle,
        builder: (context, state) => const EditVehiclePage(),
      ),
      GoRoute(
        path: RoutePaths.documents,
        name: RouteNames.documents,
        builder: (context, state) => const DriverDocumentsPage(),
      ),
      GoRoute(
        path: RoutePaths.notifications,
        name: RouteNames.notifications,
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: RoutePaths.ratingsFeedback,
        name: RouteNames.ratingsFeedback,
        builder: (context, state) => const RatingsFeedbackPage(),
      ),
      GoRoute(
        path: RoutePaths.helpSupport,
        name: RouteNames.helpSupport,
        builder: (context, state) => const HelpSupportPage(),
      ),
      GoRoute(
        path: RoutePaths.loyaltyPoints,
        name: RouteNames.loyaltyPoints,
        builder: (context, state) => const LoyaltyPointsPage(),
      ),
      GoRoute(
        path: RoutePaths.terms,
        name: RouteNames.terms,
        builder: (context, state) => const LegalDocumentPage(
          audience: 'driver',
          doc: 'terms',
        ),
      ),
      GoRoute(
        path: RoutePaths.privacy,
        name: RouteNames.privacy,
        builder: (context, state) => const LegalDocumentPage(
          audience: 'driver',
          doc: 'privacy',
        ),
      ),
      GoRoute(
        path: RoutePaths.deleteAccount,
        name: RouteNames.deleteAccount,
        builder: (context, state) => const DeleteAccountPage(),
      ),
      GoRoute(
        path: RoutePaths.recoverAccount,
        name: RouteNames.recoverAccount,
        builder: (context, state) => const RecoverAccountPage(),
      ),
      GoRoute(
        path: RoutePaths.recoveryPending,
        name: RouteNames.recoveryPending,
        builder: (context, state) => const RecoveryPendingPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeShellPage(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                name: RouteNames.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.orders,
                name: RouteNames.orders,
                builder: (context, state) => const OrdersPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.earnings,
                name: RouteNames.earnings,
                builder: (context, state) => const EarningsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.profile,
                name: RouteNames.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

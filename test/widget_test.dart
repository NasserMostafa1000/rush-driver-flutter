import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush_driver/app.dart';
import 'package:rush_driver/core/services/push_notification_service.dart';
import 'package:rush_driver/core/services/storage_service.dart';
import 'package:rush_driver/features/onboarding/presentation/widgets/rush_splash_mark.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps widget tests off the Firebase platform channels.
class _NoPush extends Fake implements PushNotificationService {
  @override
  Future<void> start() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Rush Driver splash matches customer mark', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          pushNotificationServiceProvider.overrideWithValue(_NoPush()),
        ],
        child: const RushDriverApp(),
      ),
    );

    await tester.pump();
    expect(find.byType(RushSplashMark), findsOneWidget);
    expect(find.textContaining('USH'), findsOneWidget);
    expect(find.textContaining('DELIVERY SERVICES'), findsOneWidget);
  });
}

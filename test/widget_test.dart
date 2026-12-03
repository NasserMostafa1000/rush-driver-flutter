import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush_driver/app.dart';
import 'package:rush_driver/core/services/storage_service.dart';
import 'package:rush_driver/features/onboarding/presentation/widgets/rush_splash_mark.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Rush Driver splash matches customer mark', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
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

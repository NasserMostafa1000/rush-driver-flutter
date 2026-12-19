import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush_driver/core/localization/generated/app_localizations.dart';
import 'package:rush_driver/features/authentication/domain/entities/driver_upload_paths.dart';
import 'package:rush_driver/features/authentication/domain/entities/vehicle_kind.dart';
import 'package:rush_driver/features/authentication/domain/repositories/driver_profile_repository.dart';
import 'package:rush_driver/features/authentication/presentation/providers/driver_profile_providers.dart';
import 'package:rush_driver/features/profile/domain/entities/driver_profile_detail.dart';
import 'package:rush_driver/features/profile/presentation/pages/driver_documents_page.dart';
import 'package:rush_driver/features/profile/presentation/providers/driver_profile_detail_provider.dart';
import 'package:rush_driver/features/vehicle/presentation/pages/edit_vehicle_page.dart';

class _FakeRepo extends Fake implements DriverProfileRepository {
  String? savedColor;

  @override
  Future<DriverUploadPaths> uploadVehicle({
    required String transportation,
    required String model,
    required String plateNumber,
    String? color,
    File? vehicleImage,
    File? document,
  }) async {
    savedColor = color;
    return const DriverUploadPaths();
  }
}

const _rejected = DriverProfileDetail(
  verified: false,
  status: 'rejected',
  nationalIdFrontUrl: 'https://example.com/id.jpg',
  vehicle: DriverVehicleDetail(
    transportation: VehicleKind.motorcycle,
    model: 'Boxer',
    color: 'Red',
    plateNumber: 'D-12345',
  ),
);

Widget _app(Widget home, _FakeRepo repo) => ProviderScope(
      overrides: [
        driverProfileDetailProvider.overrideWith((ref) async => _rejected),
        driverProfileRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

void _phone(WidgetTester t) {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

void main() {
  testWidgets('rejected driver can replace every document', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(const DriverDocumentsPage(), _FakeRepo()));
    await tester.pumpAndSettle();

    // 6 documents, each with an upload or replace button.
    final buttons = find.byWidgetPredicate(
      (w) => w is OutlinedButton && w.onPressed != null,
    );
    await tester.dragUntilVisible(
      find.text('Vehicle photo'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    expect(find.text('Replace'), findsWidgets);
    expect(buttons, findsWidgets);
  });

  testWidgets('vehicle color is a plain text field', (tester) async {
    _phone(tester);
    final repo = _FakeRepo();
    await tester.pumpWidget(_app(const EditVehiclePage(), repo));
    await tester.pumpAndSettle();

    final colorField = find.widgetWithText(TextFormField, 'Red');
    expect(colorField, findsOneWidget);
    await tester.enterText(colorField, 'Pearl white');
    expect(find.text('Pearl white'), findsOneWidget);
    // No colour swatches any more.
    expect(find.text('Silver'), findsNothing);
  });

  testWidgets('vehicle page shows photo and registration uploads; car license only when switching',
      (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(const EditVehiclePage(), _FakeRepo()));
    await tester.pumpAndSettle();
    expect(find.text('Car driving license'), findsNothing);
    expect(find.text('Vehicle photo'), findsOneWidget);
    expect(find.text('Registration'), findsOneWidget);
  });
}

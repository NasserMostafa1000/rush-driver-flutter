import 'package:flutter_test/flutter_test.dart';
import 'package:rush_driver/shared/widgets/map_marker_icons.dart';

void main() {
  testWidgets('every map avatar draws both animation frames', (tester) async {
    await tester.runAsync(() async {
      for (final kind in MapMarkerKind.values) {
        await MapMarkerIcons.load(kind);
        expect(MapMarkerIcons.cached(kind, 0), isNotNull);
        expect(MapMarkerIcons.cached(kind, 1), isNotNull);
      }
    });
  });
}

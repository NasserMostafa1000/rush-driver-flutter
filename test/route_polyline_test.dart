import 'package:flutter_test/flutter_test.dart';
import 'package:rush_driver/features/navigation/data/datasources/routes_service.dart';

void main() {
  test('decodes Google encoded polyline', () {
    final pts = decodePolyline(r'_p~iF~ps|U_ulLnnqC_mqNvxq`@');
    expect(pts.length, 3);
    expect(pts[0].latitude, closeTo(38.5, 1e-5));
    expect(pts[0].longitude, closeTo(-120.2, 1e-5));
    expect(pts[1].latitude, closeTo(40.7, 1e-5));
    expect(pts[1].longitude, closeTo(-120.95, 1e-5));
    expect(pts[2].latitude, closeTo(43.252, 1e-5));
    expect(pts[2].longitude, closeTo(-126.453, 1e-5));
  });
}

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush_driver/core/helpers/formatters.dart';

TextEditingValue _type(String text) => const UaeMobileInputFormatter()
    .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text));

void main() {
  test('UAE mobile input keeps 9 digits starting with 5', () {
    expect(_type('501234567').text, '501234567');
    expect(_type('5012345678999').text, '501234567');
    expect(_type('+971 50 123 4567').text, '501234567');
    expect(_type('0501234567').text, '501234567');
    expect(_type('4').text, '');
    expect(_type('abc').text, '');
    expect(Formatters.isValidUaeMobile('50123456'), isFalse);
    expect(Formatters.uaePhone('501234567'), '+971501234567');
  });
}

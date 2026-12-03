import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

/// Shared display formatters (currency, dates).
abstract final class Formatters {
  static final NumberFormat _aed = NumberFormat.currency(
    locale: 'en_AE',
    symbol: '${AppConstants.currencyCode} ',
    decimalDigits: 2,
  );

  static String money(num value) => _aed.format(value);

  static String shortDate(DateTime value) =>
      DateFormat.yMMMd().format(value.toLocal());

  /// Normalises a UAE mobile number to `+971XXXXXXXXX`.
  static String uaePhone(String input) {
    var digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('971')) digits = digits.substring(3);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return '+971$digits';
  }

  static bool isValidUaeMobile(String input) {
    var digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('971')) digits = digits.substring(3);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return RegExp(r'^5\d{8}$').hasMatch(digits);
  }
}

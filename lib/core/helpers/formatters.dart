import 'package:flutter/services.dart';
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

  static String dateTime(DateTime value) =>
      DateFormat('d MMM yyyy · HH:mm').format(value.toLocal());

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

/// UAE mobile input after a fixed `+971`: digits only, must start with 5,
/// at most 9 digits. Pasted `+971…` / `05…` numbers are trimmed to fit.
class UaeMobileInputFormatter extends TextInputFormatter {
  const UaeMobileInputFormatter();

  static String localDigits(String input) {
    var d = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('00971')) d = d.substring(5);
    if (d.startsWith('971')) d = d.substring(3);
    while (d.startsWith('0')) {
      d = d.substring(1);
    }
    if (d.isNotEmpty && !d.startsWith('5')) return '';
    return d.length > 9 ? d.substring(0, 9) : d;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = localDigits(newValue.text);
    if (newValue.text.isNotEmpty && digits.isEmpty) return oldValue;
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}

import 'package:intl/intl.dart';

class CurrencyUtils {
  static final NumberFormat _formatter = NumberFormat("#,##0", "en_US");
  static final NumberFormat _decimalFormatter = NumberFormat("#,##0.00", "en_US");

  static String formatPKR(double amount, {bool showDecimals = false}) {
    final absAmount = amount.abs();
    final formattedNumber = showDecimals
        ? _decimalFormatter.format(absAmount)
        : _formatter.format(absAmount);

    if (amount < 0) {
      return '- Rs. $formattedNumber';
    } else {
      return 'Rs. $formattedNumber';
    }
  }

  static String formatSignedPKR(double amount, {bool showDecimals = false}) {
    final absAmount = amount.abs();
    final formattedNumber = showDecimals
        ? _decimalFormatter.format(absAmount)
        : _formatter.format(absAmount);

    if (amount < 0) {
      return '- Rs. $formattedNumber';
    } else if (amount > 0) {
      return '+ Rs. $formattedNumber';
    } else {
      return 'Rs. 0';
    }
  }
}

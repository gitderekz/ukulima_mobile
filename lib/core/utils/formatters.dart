import 'package:intl/intl.dart';

class Formatters {
  static final _currencyFormatter = NumberFormat.currency(symbol: '\$');
  static final _dateFormatter = DateFormat('MMM dd, yyyy');
  static final _dateTimeFormatter = DateFormat('MMM dd, yyyy HH:mm');
  static final _decimalFormatter = NumberFormat('#,##0.00');

  static String formatCurrency(double amount) {
    return _currencyFormatter.format(amount);
  }

  static String formatDate(DateTime date) {
    return _dateFormatter.format(date);
  }

  static String formatDateTime(DateTime dateTime) {
    return _dateTimeFormatter.format(dateTime);
  }

  static String formatDecimal(double value, {int decimals = 2}) {
    return NumberFormat('#,##0.${'0' * decimals}').format(value);
  }

  static String formatWeight(double weight) {
    return '${_decimalFormatter.format(weight)} kg';
  }

  static String formatReceiptNumber(String prefix, int number) {
    return '$prefix${number.toString().padLeft(6, '0')}';
  }
}

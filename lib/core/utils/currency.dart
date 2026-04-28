import 'package:intl/intl.dart';

String formatTsh(num amount) {
  final formatter = NumberFormat.currency(
    locale: 'en_TZ',
    symbol: 'TZS ',
    decimalDigits: 0, // no cents in TZS
  );
  return formatter.format(amount);
}
import 'package:intl/intl.dart';

/// Indian-rupee / number formatting helpers.
class Fmt {
  Fmt._();

  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _inr2 = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String money(num v) => _inr.format(v);
  static String money2(num v) => _inr2.format(v);

  static String date(DateTime d) => DateFormat('dd MMM yyyy').format(d);
  static String gm(num v) => '${v.toStringAsFixed(2)} g';
}

/// API timestamps are UTC; the app shows local time.
extension ApiDate on String {
  String get asDate => Fmt.date(DateTime.parse(this).toLocal());
  String get asDateTime =>
      DateFormat('dd MMM yyyy HH:mm').format(DateTime.parse(this).toLocal());
}

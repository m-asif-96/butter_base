import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

/// Pure formatting helpers for prices, discounts, and dates.
class AppFormatters {
  AppFormatters._();

  static final NumberFormat _currency = NumberFormat('#,##0', 'en_US');

  static String price(num amount) =>
      '${AppConstants.currencySymbol} ${_currency.format(amount.round())}';

  static int discountPercent(num original, num sale) {
    if (original <= 0 || sale >= original) return 0;
    return (((original - sale) / original) * 100).round();
  }

  static String shortDate(DateTime date) =>
      DateFormat('dd MMM yyyy').format(date);
}

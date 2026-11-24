import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

final _currency = NumberFormat.currency(
  locale: AppConstants.locale,
  symbol: AppConstants.currencySymbol,
  decimalDigits: 2,
);

/// 1234.5 -> "₺1.234,50"
String formatMoney(num amount) => _currency.format(amount);

/// 24 Kasım 2026
String formatDate(DateTime date) =>
    DateFormat('d MMMM y', AppConstants.locale).format(date);

/// Kasım 2026
String formatMonth(DateTime date) =>
    DateFormat('MMMM y', AppConstants.locale).format(date);

import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

final _currency = NumberFormat.currency(
  locale: AppConstants.locale,
  symbol: AppConstants.currencySymbol,
  decimalDigits: 2,
);

/// SALLA-GİZLE: true iken tüm tutarlar "₺•••" gösterilir.
/// Değiştirmek için [PrivacyController] kullanılır (ekranları yeniden çizer).
bool moneyHidden = false;

const hiddenMoney = '${AppConstants.currencySymbol}•••';

/// 1234.5 -> "₺1.234,50" (gizliyken "₺•••")
String formatMoney(num amount) => moneyHidden ? hiddenMoney : _currency.format(amount);

final _amountPattern = RegExp('${AppConstants.currencySymbol}\\s?[0-9][0-9.,]*');

/// Hesaplama katmanının ürettiği cümlelerdeki tutarları gizler
/// ("yılda ₺14.400 tasarruf" -> "yılda ₺••• tasarruf").
String maskAmounts(String text) => moneyHidden ? text.replaceAll(_amountPattern, hiddenMoney) : text;

/// 24 Kasım 2026
String formatDate(DateTime date) =>
    DateFormat('d MMMM y', AppConstants.locale).format(date);

/// Kasım 2026
String formatMonth(DateTime date) =>
    DateFormat('MMMM y', AppConstants.locale).format(date);

/// Kas
String formatMonthShort(DateTime date) =>
    DateFormat('MMM', AppConstants.locale).format(date);

/// Kullanıcının yazdığı tutarı sayıya çevirir: "1.234,5" / "1234.5" -> 1234.5
/// Geçersizse null döner.
double? parseAmount(String text) {
  var s = text.trim().replaceAll(' ', '');
  if (s.isEmpty) return null;
  if (s.contains(',')) {
    // Türkçe yazım: nokta binlik ayırıcı, virgül ondalık.
    s = s.replaceAll('.', '').replaceAll(',', '.');
  }
  return double.tryParse(s);
}

/// Düzenleme ekranında alana yazılacak hali: 1234.5 -> "1234,5", 200.0 -> "200"
String amountToInput(double amount) {
  final fixed = amount.toStringAsFixed(2);
  final trimmed = fixed.endsWith('.00')
      ? fixed.substring(0, fixed.length - 3)
      : fixed.replaceFirst(RegExp(r'0$'), '');
  return trimmed.replaceAll('.', ',');
}

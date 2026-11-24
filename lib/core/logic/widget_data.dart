/// ANA EKRAN WIDGET'I için gösterilecek değerler (saf Dart).
///
/// Android widget'ı yalnızca metin gösterir; biçimlendirme burada yapılır ve
/// `home_widget` ile anahtar-değer olarak kaydedilir.
library;

import 'package:intl/intl.dart';

import '../../data/models/transaction.dart';
import 'date_utils.dart';

/// Kotlin tarafındaki anahtarlarla aynı olmalı (ButcoraWidgetProvider.kt).
class WidgetKeys {
  WidgetKeys._();

  static const score = 'score';
  static const scoreLabel = 'score_label';
  static const today = 'today';
  static const todayCaption = 'today_caption';
}

final _money = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);

/// Bugünün toplam gideri.
double todaySpending(Iterable<Transaction> transactions, DateTime now) {
  final today = dateOnly(now);
  return transactions
      .where((t) => t.isExpense && dateOnly(t.date) == today)
      .fold(0.0, (sum, t) => sum + t.amount);
}

Map<String, String> buildWidgetData({
  required int score,
  required String scoreLabel,
  required Iterable<Transaction> transactions,
  required DateTime now,
}) {
  final today = transactions.where((t) => t.isExpense && dateOnly(t.date) == dateOnly(now));
  final total = today.fold(0.0, (sum, t) => sum + t.amount);
  final count = today.length;
  return {
    WidgetKeys.score: '$score',
    WidgetKeys.scoreLabel: scoreLabel,
    WidgetKeys.today: _money.format(total),
    WidgetKeys.todayCaption: count == 0 ? 'Bugün harcama yok' : 'Bugün · $count işlem',
  };
}

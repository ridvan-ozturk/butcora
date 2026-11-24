/// KAYIT SERİSİ (saf Dart): kaç gün üst üste en az bir işlem girildi.
library;

import '../../data/models/transaction.dart';
import 'date_utils.dart';

/// Bugünden geriye doğru kesintisiz kayıt günü sayısı. Bugün henüz kayıt
/// yoksa seri dünden sayılır (gün bitmeden seri kırılmış sayılmaz).
int recordStreak(Iterable<Transaction> transactions, DateTime now) {
  final days = {for (final t in transactions) dateOnly(t.date)};
  var day = dateOnly(now);
  if (!days.contains(day)) {
    day = DateTime(day.year, day.month, day.day - 1);
  }
  var streak = 0;
  while (days.contains(day)) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

/// AY SONU TAHMİNİ (saf Dart).
///
/// Bu ayın gelirinden, bugüne kadarki günlük ortalama harcamayla ay sonuna
/// kadar harcanacak tahmini tutar düşülür. Sonuç ayı kaç ₺ artıda/eksi de
/// kapatacağını gösterir.
library;

import '../../data/models/transaction.dart';
import 'date_utils.dart';

enum ForecastStatus { comfortable, warning, negative }

class MonthEndForecast {
  const MonthEndForecast({
    required this.income,
    required this.spentSoFar,
    required this.dailyAverage,
    required this.remainingDays,
    required this.projectedExpense,
    required this.projectedNet,
    required this.status,
  });

  final double income;
  final double spentSoFar;
  final double dailyAverage;
  final int remainingDays;

  /// Ay sonuna kadar tahmini toplam gider.
  final double projectedExpense;

  /// Ay sonu tahmini: gelir - tahmini gider.
  final double projectedNet;
  final ForecastStatus status;
}

/// Ay sonunda kalan, gelirin bu oranının altındaysa "Dikkat".
/// Sağlık skorundaki %20 birikim hedefiyle aynı: ayı gelirinin %20'sinden
/// azını biriktirerek kapatacaksan dikkat.
const warningRatio = 0.20;

MonthEndForecast forecastMonthEnd(
  Iterable<Transaction> transactions,
  DateTime now,
) {
  var income = 0.0;
  var spent = 0.0;
  for (final t in transactions) {
    if (t.date.year != now.year || t.date.month != now.month) continue;
    if (t.date.isAfter(now)) continue; // ileri tarihli kayıtları sayma
    if (t.isExpense) {
      spent += t.amount;
    } else {
      income += t.amount;
    }
  }

  final elapsedDays = now.day; // bugün dahil
  final remaining = daysInMonth(now.year, now.month) - now.day;
  final dailyAverage = spent / elapsedDays;
  final projectedExpense = spent + dailyAverage * remaining;
  final net = income - projectedExpense;

  final ForecastStatus status;
  if (net < 0) {
    status = ForecastStatus.negative;
  } else if (net < income * warningRatio) {
    status = ForecastStatus.warning;
  } else {
    status = ForecastStatus.comfortable;
  }

  return MonthEndForecast(
    income: income,
    spentSoFar: spent,
    dailyAverage: dailyAverage,
    remainingDays: remaining,
    projectedExpense: projectedExpense,
    projectedNet: net,
    status: status,
  );
}

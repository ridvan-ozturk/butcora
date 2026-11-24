import 'package:butcora/core/logic/month_end_forecast.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  test('günlük ortalamayla kalan günler tahmin edilir', () {
    final now = DateTime(2026, 11, 10, 12);
    final f = forecastMonthEnd([
      income(30000, DateTime(2026, 11, 1)),
      expense(1000, DateTime(2026, 11, 5)),
    ], now);

    expect(f.income, 30000);
    expect(f.spentSoFar, 1000);
    expect(f.dailyAverage, 100); // 1000 / 10 gün
    expect(f.remainingDays, 20); // Kasım 30 gün
    expect(f.projectedExpense, 3000);
    expect(f.projectedNet, 27000);
    expect(f.status, ForecastStatus.comfortable);
  });

  test('ayın son günü: kalan gün 0, tahmin = harcanan', () {
    final now = DateTime(2026, 11, 30, 20);
    final f = forecastMonthEnd([
      income(10000, DateTime(2026, 11, 1)),
      expense(3000, DateTime(2026, 11, 30, 9)),
    ], now);

    expect(f.remainingDays, 0);
    expect(f.dailyAverage, 100);
    expect(f.projectedExpense, 3000);
    expect(f.projectedNet, 7000);
  });

  test('Şubat (28 gün) son günü', () {
    final f = forecastMonthEnd([expense(280, DateTime(2027, 2, 3))], DateTime(2027, 2, 28));
    expect(f.remainingDays, 0);
    expect(f.dailyAverage, 10);
  });

  test('sıfır gelir + harcama varsa eksi (kırmızı)', () {
    final f = forecastMonthEnd([expense(500, DateTime(2026, 11, 2))], DateTime(2026, 11, 10));
    expect(f.income, 0);
    expect(f.projectedNet, lessThan(0));
    expect(f.status, ForecastStatus.negative);
  });

  test('gelirin %20sinden azı kalacaksa Dikkat', () {
    // 15. gün, 4500 harcandı -> 30 günde 9000; 10000 - 9000 = 1000 (%10)
    final f = forecastMonthEnd([
      income(10000, DateTime(2026, 11, 1)),
      expense(4500, DateTime(2026, 11, 14)),
    ], DateTime(2026, 11, 15, 12));
    expect(f.projectedNet, closeTo(1000, 0.001));
    expect(f.status, ForecastStatus.warning);
  });

  test('tam %20 sınırında Rahatsın', () {
    // 15. gün 4000 -> 8000 tahmin; 10000 - 8000 = 2000 = %20
    final f = forecastMonthEnd([
      income(10000, DateTime(2026, 11, 1)),
      expense(4000, DateTime(2026, 11, 14)),
    ], DateTime(2026, 11, 15, 12));
    expect(f.status, ForecastStatus.comfortable);
  });

  test('başka ayların ve ileri tarihli işlemlerin etkisi yok', () {
    final now = DateTime(2026, 11, 10, 12);
    final f = forecastMonthEnd([
      expense(9999, DateTime(2026, 10, 31)),
      expense(9999, DateTime(2026, 12, 1)),
      expense(9999, DateTime(2026, 11, 25)), // bu ay ama gelecekte
    ], now);
    expect(f.spentSoFar, 0);
  });

  test('boş veri: her şey sıfır', () {
    final f = forecastMonthEnd(const [], DateTime(2026, 11, 10));
    expect(f.income, 0);
    expect(f.spentSoFar, 0);
    expect(f.projectedNet, 0);
    expect(f.status, ForecastStatus.comfortable);
  });
}

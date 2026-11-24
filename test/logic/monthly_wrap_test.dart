import 'package:butcora/core/logic/monthly_wrap.dart';
import 'package:butcora/data/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  final month = DateTime(2026, 11);
  final now = DateTime(2026, 11, 24, 15);

  MonthlyWrap wrap(List txs, {List subs = const [], double? wage = 250}) => computeMonthlyWrap(
        transactions: txs.cast(),
        subscriptions: subs.cast(),
        categoryNames: const {'market': 'Market', 'food': 'Yeme & İçme'},
        hourlyWage: wage,
        healthScore: 70,
        month: month,
        now: now,
      );

  test('boş veri: sıfırlar, yeterli veri yok, yine de tavsiye var', () {
    final w = wrap(const []);
    expect(w.totalExpense, 0);
    expect(w.expenseCount, 0);
    expect(w.hasEnoughData, isFalse);
    expect(w.topCategoryId, isNull);
    expect(w.busiestDay, isNull);
    expect(w.costliestMood, isNull);
    expect(w.laborTime, isNull);
    expect(w.topCategoryShare, 0);
    expect(w.advice, contains('Aralık'));
  });

  test('toplam, en çok harcanan kategori ve gün', () {
    final w = wrap([
      expense(1000, DateTime(2026, 11, 3), categoryId: 'market'),
      expense(500, DateTime(2026, 11, 3, 20), categoryId: 'food'),
      expense(800, DateTime(2026, 11, 10), categoryId: 'market'),
      expense(200, DateTime(2026, 11, 12), categoryId: 'food'),
      expense(9999, DateTime(2026, 10, 30), categoryId: 'food'), // başka ay
      income(42000, DateTime(2026, 11, 1)),
    ]);
    expect(w.totalExpense, 2500);
    expect(w.totalIncome, 42000);
    expect(w.expenseCount, 4);
    expect(w.topCategoryId, 'market');
    expect(w.topCategoryAmount, 1800);
    expect(w.topCategoryShare, closeTo(0.72, 1e-9));
    expect(w.busiestDay, DateTime(2026, 11, 3));
    expect(w.busiestDayAmount, 1500);
    expect(w.laborTime, const Duration(minutes: 600)); // 2500 / 250 = 10 saat
    expect(w.monthLabel, 'Kasım');
    expect(w.nextMonthLabel, 'Aralık');
  });

  test('en pahalı duygu en az 2 işlem ister', () {
    final w = wrap([
      expense(5000, DateTime(2026, 11, 2), mood: Mood.sad), // tek işlem, sayılmaz
      expense(300, DateTime(2026, 11, 3), mood: Mood.stressed),
      expense(500, DateTime(2026, 11, 4), mood: Mood.stressed),
      expense(100, DateTime(2026, 11, 5), mood: Mood.happy),
      expense(100, DateTime(2026, 11, 6), mood: Mood.happy),
    ]);
    expect(w.costliestMood, Mood.stressed);
    expect(w.costliestMoodAverage, 400);
    expect(w.hasEnoughData, isTrue);
  });

  test('ücret 0 ise emek saati yok', () {
    expect(wrap([expense(100, DateTime(2026, 11, 2))], wage: 0).laborTime, isNull);
  });

  test('abonelik payı ve kullanılmayan abonelik tavsiyesi önce gelir', () {
    final w = wrap(
      [expense(1000, DateTime(2026, 11, 2), categoryId: 'market')],
      subs: [subscription(amount: 250, next: DateTime(2026, 12, 1))], // hiç onaylanmamış
    );
    expect(w.subscriptionMonthly, 250);
    expect(w.subscriptionShare, 0.25);
    expect(w.advice, 'Aralık başında Abonelik s1 aboneliğini iptal et: yılda ₺3.000 cebinde kalır.');
  });

  test('gelirden fazla harcandıysa uyarı, yoksa kategori %10 tavsiyesi', () {
    final over = wrap([
      income(1000, DateTime(2026, 11, 1)),
      expense(1500, DateTime(2026, 11, 2), categoryId: 'market'),
    ]);
    expect(over.advice, contains('₺500 fazla'));

    final normal = wrap([
      income(10000, DateTime(2026, 11, 1)),
      expense(1500, DateTime(2026, 11, 2), categoryId: 'market'),
    ]);
    expect(normal.advice, "Aralık'ta Market harcamanı %10 azaltırsan ₺150 biriktirirsin.");
  });

  test('Aralık özetinin tavsiyesi Ocak der', () {
    final w = computeMonthlyWrap(
      transactions: const [],
      subscriptions: const [],
      categoryNames: const {},
      hourlyWage: null,
      healthScore: 0,
      month: DateTime(2026, 12),
      now: DateTime(2026, 12, 31),
    );
    expect(w.nextMonthLabel, 'Ocak');
  });

  test('en çok kategori ve gün sabit giderleri hariç tutar; pay esnek toplama göre', () {
    final w = computeMonthlyWrap(
      transactions: [
        expense(15000, DateTime(2026, 11, 2), categoryId: 'rent'),
        expense(1000, DateTime(2026, 11, 5), categoryId: 'market'),
        expense(600, DateTime(2026, 11, 6), categoryId: 'food'),
        expense(600, DateTime(2026, 11, 6), categoryId: 'food'),
      ],
      subscriptions: const [],
      categoryNames: const {},
      hourlyWage: null,
      healthScore: 50,
      month: month,
      now: now,
      fixedCategoryIds: const {'rent'},
    );
    expect(w.totalExpense, 17200, reason: 'toplam harcama sabitleri içerir');
    expect(w.flexibleExpense, 2200);
    expect(w.topCategoryId, 'food');
    expect(w.topCategoryShare, closeTo(1200 / 2200, 1e-9));
    expect(w.busiestDay, DateTime(2026, 11, 6));
    expect(w.busiestDayAmount, 1200);
  });
}

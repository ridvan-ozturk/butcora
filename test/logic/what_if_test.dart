import 'package:butcora/core/logic/what_if.dart';
import 'package:butcora/data/models/budget.dart';
import 'package:butcora/data/models/enums.dart';
import 'package:butcora/data/models/savings_goal.dart';
import 'package:butcora/data/models/subscription.dart';
import 'package:butcora/data/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  final now = DateTime(2026, 11, 24, 15);

  SavingsGoal goal({DateTime? deadline, double saved = 0, double target = 3000}) => SavingsGoal(
        id: 'g',
        name: 'Tatil',
        targetAmount: target,
        savedAmount: saved,
        iconKey: 'beach',
        colorValue: 0,
        createdAt: DateTime(2026, 1, 1),
        deadline: deadline,
      );

  WhatIfResult run({
    List<Transaction> tx = const [],
    List<Subscription> subs = const [],
    List<SavingsGoal> goals = const [],
    List<Budget> budgets = const [],
    Set<String> off = const {},
    Map<String, double> cuts = const {},
    double? wage = 250,
  }) =>
      simulateWhatIf(
        transactions: tx,
        budgets: budgets,
        subscriptions: subs,
        goals: goals,
        categoryNames: const {'market': 'Market', 'subs': 'Abonelikler'},
        hourlyWage: wage,
        disabledSubscriptionIds: off,
        categoryCuts: cuts,
        now: now,
      );

  test('boş veri, değişiklik yok: tasarruf 0, skor aynı', () {
    final r = run();
    expect(r.monthlySaving, 0);
    expect(r.yearlySaving, 0);
    expect(r.hasChange, isFalse);
    expect(r.scoreAfter, r.scoreBefore);
    expect(r.yearlyLabor, isNull);
  });

  test('kategori temeli son 30 gün, abonelik kategorisi hariç', () {
    final b = categoryBaselines([
      expense(1000, DateTime(2026, 11, 20), categoryId: 'market'),
      expense(500, DateTime(2026, 10, 1), categoryId: 'market'), // 30 günden eski
      expense(200, DateTime(2026, 11, 20), categoryId: 'subs'),
    ], [subscription(next: DateTime(2026, 12, 1))], now);
    expect(b, {'market': 1000});
  });

  test('abonelik kapatma + kategori %20 azaltma tasarrufu ve emek saati', () {
    final r = run(
      tx: [expense(2000, DateTime(2026, 11, 20), categoryId: 'market')],
      subs: [
        subscription(id: 'gym', amount: 1200, next: DateTime(2026, 12, 10)),
        subscription(id: 'tv', amount: 100, next: DateTime(2026, 12, 8)),
      ],
      off: {'gym'},
      cuts: {'market': 0.2},
    );
    expect(r.subscriptionSaving, 1200);
    expect(r.categorySaving, 400);
    expect(r.monthlySaving, 1600);
    expect(r.yearlySaving, 19200);
    expect(r.yearlyLabor, const Duration(hours: 76, minutes: 48)); // 19200 / 250
  });

  test('ücret 0 ise emek saati yok; pasif abonelik tasarruf sayılmaz', () {
    final r = run(
      subs: [subscription(id: 'old', amount: 500, next: DateTime(2026, 12, 1), active: false)],
      off: {'old'},
      wage: 0,
    );
    expect(r.monthlySaving, 0);
    expect(r.yearlyLabor, isNull);
  });

  test('skor iyileşir: bütçe aşımı ve abonelik yükü düşer', () {
    final r = run(
      tx: [
        income(10000, DateTime(2026, 11, 1)),
        expense(1500, DateTime(2026, 11, 5), categoryId: 'market'),
        expense(1500, DateTime(2026, 11, 10), categoryId: 'subs', note: 'Spor Salonu'),
      ],
      subs: [
        Subscription(
          id: 'gym',
          name: 'Spor Salonu',
          amount: 1500,
          billingCycle: BillingCycle.monthly,
          nextPaymentDate: DateTime(2026, 12, 10),
          categoryId: 'subs',
          accountId: 'card',
          iconKey: 'gym',
          colorValue: 0,
        ),
      ],
      budgets: const [Budget(id: 'b', categoryId: 'market', limit: 1000, year: 2026, month: 11)],
      off: {'gym'},
      cuts: {'market': 0.4}, // 1500 -> 900, bütçe artık aşılmıyor
    );
    expect(r.scoreAfter, greaterThan(r.scoreBefore));
  });

  test('abonelik ödemesi eşleşmesi: kategori + notta ad', () {
    final s = subscription(next: now); // adı "Abonelik s1"
    expect(isSubscriptionPayment(expense(1, now, categoryId: 'subs', note: 'Abonelik s1'), s), isTrue);
    expect(isSubscriptionPayment(expense(1, now, categoryId: 'subs', note: 'Başka'), s), isFalse);
    expect(isSubscriptionPayment(expense(1, now, categoryId: 'market', note: 'Abonelik s1'), s), isFalse);
  });

  test('Kumbara: tarihli hedef kaç gün erken biter', () {
    // 3000 ₺ kaldı, 100 gün var -> günde 30 ₺. Aylık 900 ₺ tasarruf = günde +30 ₺
    // -> 3000 / 60 = 50 gün, yani 50 gün erken.
    final r = run(
      tx: [expense(900, DateTime(2026, 11, 20), categoryId: 'market')],
      goals: [goal(deadline: DateTime(2027, 3, 4))],
      cuts: {'market': 1},
    );
    final impact = r.goals.single;
    expect(impact.daysBefore, 100);
    expect(impact.daysAfter, 50);
    expect(impact.daysEarlier, 50);
  });

  test('Kumbara: tarihsiz hedef yalnızca tasarrufla; tamamlanan hedef listelenmez', () {
    final r = run(
      tx: [expense(900, DateTime(2026, 11, 20), categoryId: 'market')],
      goals: [goal(), goal(saved: 3000)],
      cuts: {'market': 1},
    );
    expect(r.goals, hasLength(1));
    expect(r.goals.single.daysBefore, isNull);
    expect(r.goals.single.daysAfter, 100); // 3000 / 30
    expect(r.goals.single.daysEarlier, isNull);
  });

  test('tasarruf yoksa tarihli hedefin süresi değişmez', () {
    final r = run(goals: [goal(deadline: DateTime(2027, 3, 4))]);
    expect(r.goals.single.daysEarlier, 0);
  });
}

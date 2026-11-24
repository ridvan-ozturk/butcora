import 'package:butcora/core/logic/future_projection.dart';
import 'package:butcora/data/models/savings_goal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

SavingsGoal goal(String id, double need, {DateTime? deadline}) => SavingsGoal(
      id: id,
      name: id,
      targetAmount: need,
      savedAmount: 0,
      iconKey: 'x',
      colorValue: 0,
      createdAt: DateTime(2026),
      deadline: deadline,
    );

void main() {
  final now = DateTime(2026, 11, 24);

  test('son 90 günün 30 günlük ortalaması; daha eski ve gelecek işlemler hariç', () {
    final avg = monthlyAverages([
      income(30000, DateTime(2026, 11, 1)),
      income(30000, DateTime(2026, 10, 1)),
      income(30000, DateTime(2026, 9, 1)),
      income(99999, DateTime(2026, 6, 1)), // 90 günden eski
      expense(60000, DateTime(2026, 10, 15)),
      expense(9999, DateTime(2026, 12, 1)), // gelecek
    ], now);
    expect(avg.income, closeTo(30000, 1e-6));
    expect(avg.expense, closeTo(20000, 1e-6));
    expect(avg.net, closeTo(10000, 1e-6));
  });

  test('boş veri: birikim yok, hedeflere ulaşılamıyor, bakiye korunur', () {
    final p = projectFuture(
      transactions: const [],
      subscriptions: const [],
      goals: [goal('a', 1000)],
      startBalance: 5000,
      now: now,
    );
    expect(p.isSaving, isFalse);
    expect(p.years.map((y) => y.savings), [5000, 5000, 5000]);
    expect(p.goals.single.reachedAt, isNull);
    expect(p.years.every((y) => y.goalsReached == 0), isTrue);
  });

  test('1/5/10 yıl birikim ve abonelik maliyeti', () {
    final p = projectFuture(
      transactions: [
        for (var m = 0; m < 3; m++) income(9000, DateTime(2026, 11, 20).subtract(Duration(days: 30 * m))),
      ],
      subscriptions: [subscription(amount: 100, next: DateTime(2026, 12, 1))],
      goals: const [],
      startBalance: 1000,
      now: now,
    );
    expect(p.monthlySaving, closeTo(9000, 1e-6));
    expect(p.years.map((y) => y.years), [1, 5, 10]);
    expect(p.years[0].savings, closeTo(1000 + 9000 * 12, 1e-6));
    expect(p.years[2].savings, closeTo(1000 + 9000 * 120, 1e-6));
    expect(p.years[1].subscriptionCost, 6000);
  });

  test('hedefler sırayla dolar: tarihi yakın önce, tarihsiz sonra', () {
    final p = projectFuture(
      transactions: [for (var m = 0; m < 3; m++) income(1000, now.subtract(Duration(days: 1 + 30 * m)))],
      subscriptions: const [],
      goals: [
        goal('tarihsiz', 6000),
        goal('yakin', 3000, deadline: DateTime(2027, 6, 1)),
      ],
      startBalance: 0,
      now: now,
    );
    // aylık 1000: "yakın" 3 ayda, "tarihsiz" ardından 6 ay daha (toplam 9)
    expect(p.goals.map((g) => g.goal.id), ['yakin', 'tarihsiz']);
    expect(p.goals[0].reachedAt, DateTime(2027, 2, 24));
    expect(p.goals[1].reachedAt, DateTime(2027, 8, 24));
    expect(p.years[0].goalsReached, 2);
  });

  test('simülatörden gelen ek tasarruf eklenir; eksi bütçe artıya dönebilir', () {
    final base = projectFuture(
      transactions: [expense(3000, now.subtract(const Duration(days: 5)))],
      subscriptions: const [],
      goals: [goal('a', 1200)],
      startBalance: 0,
      now: now,
    );
    expect(base.isSaving, isFalse);
    final withExtra = projectFuture(
      transactions: [expense(3000, now.subtract(const Duration(days: 5)))],
      subscriptions: const [],
      goals: [goal('a', 1200)],
      startBalance: 0,
      now: now,
      extraMonthlySaving: 1600, // -1000 + 1600 = 600/ay
    );
    expect(withExtra.monthlySaving, closeTo(600, 1e-6));
    expect(withExtra.goals.single.reachedAt, DateTime(2027, 1, 24));
  });

  test('ay sonu: 31 Ocak + 1 ay = 28 Şubat', () {
    final p = projectFuture(
      transactions: [for (var m = 0; m < 3; m++) income(1000, DateTime(2027, 1, 30).subtract(Duration(days: 30 * m)))],
      subscriptions: const [],
      goals: [goal('a', 1000)],
      startBalance: 0,
      now: DateTime(2027, 1, 31),
    );
    expect(p.goals.single.reachedAt, DateTime(2027, 2, 28));
  });

  test('senaryoda kapatılan abonelik "Aboneliklere" maliyetinden düşer', () {
    final subs = [
      subscription(id: 'gym', amount: 1200, next: DateTime(2026, 12, 10)),
      subscription(id: 'tv', amount: 100, next: DateTime(2026, 12, 8)),
    ];
    final base = projectFuture(
      transactions: const [],
      subscriptions: subs,
      goals: const [],
      startBalance: 0,
      now: now,
    );
    final scenario = projectFuture(
      transactions: const [],
      subscriptions: subs,
      goals: const [],
      startBalance: 0,
      now: now,
      extraMonthlySaving: 1200,
      cancelledSubscriptionIds: {'gym'},
    );
    expect(base.years.map((y) => y.subscriptionCost), [15600, 78000, 156000]);
    expect(scenario.years.map((y) => y.subscriptionCost), [1200, 6000, 12000]);
    expect(scenario.years.first.savings, 14400);
  });
}

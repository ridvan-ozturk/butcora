import 'package:butcora/core/logic/health_score.dart';
import 'package:butcora/data/models/budget.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

HealthComponent _component(HealthScore h, HealthComponentKind kind) =>
    h.components.firstWhere((c) => c.kind == kind);

void main() {
  final now = DateTime(2026, 11, 20, 18);

  test('ağırlıklar toplamı 1 (35 + 30 + 15 + 20)', () {
    final h = computeHealthScore(
      transactions: const [],
      budgets: const [],
      subscriptions: const [],
      categoryNames: const {},
      now: now,
    );
    final total = h.components.fold(0.0, (s, c) => s + c.weight);
    expect(total, closeTo(1, 1e-9));
    expect(h.components.map((c) => (c.weight * 100).round()), [35, 30, 15, 20]);
  });

  test('boş veri: bütçe nötr (0,5), birikim 0, abonelik tam, düzen 0', () {
    final h = computeHealthScore(
      transactions: const [],
      budgets: const [],
      subscriptions: const [],
      categoryNames: const {},
      now: now,
    );
    expect(_component(h, HealthComponentKind.budget).value, 0.5);
    expect(_component(h, HealthComponentKind.savings).value, 0);
    expect(_component(h, HealthComponentKind.subscriptions).value, 1);
    expect(_component(h, HealthComponentKind.regularity).value, 0);
    expect(h.score, inInclusiveRange(32, 33)); // 17,5 + 15
    expect(h.label, 'Riskli');
    expect(h.tips, hasLength(3));
  });

  test('ideal durum 100 puan', () {
    final tx = [
      income(10000, now.subtract(const Duration(days: 1))),
      // Son 10 günün her birinde 500 ₺ -> birikim %50, düzen tam
      for (var i = 0; i < 10; i++) expense(500, now.subtract(Duration(days: i))),
    ];
    final h = computeHealthScore(
      transactions: tx,
      budgets: const [Budget(id: 'b', categoryId: 'c1', limit: 10000, year: 2026, month: 11)],
      subscriptions: const [],
      categoryNames: const {'c1': 'Market'},
      now: now,
    );
    expect(h.score, 100);
    expect(h.label, 'Çok iyi');
  });

  test('bütçe %20 aşılırsa bütçe bileşeni 0,6 ve öneri kategoriyi söyler', () {
    final h = computeHealthScore(
      transactions: [expense(1200, DateTime(2026, 11, 5), categoryId: 'giyim')],
      budgets: const [Budget(id: 'b', categoryId: 'giyim', limit: 1000, year: 2026, month: 11)],
      subscriptions: const [],
      categoryNames: const {'giyim': 'Giyim'},
      now: now,
    );
    final budget = _component(h, HealthComponentKind.budget);
    expect(budget.value, closeTo(0.6, 1e-9));
    expect(budget.tip, contains('Giyim bütçeni %20 aştın'));
  });

  test('başka ayın bütçesi bu ayı etkilemez', () {
    final h = computeHealthScore(
      transactions: [expense(5000, DateTime(2026, 11, 5))],
      budgets: const [Budget(id: 'b', categoryId: 'c1', limit: 100, year: 2026, month: 10)],
      subscriptions: const [],
      categoryNames: const {},
      now: now,
    );
    expect(_component(h, HealthComponentKind.budget).value, 0.5);
  });

  test('sıfır gelir: birikim 0, abonelik varsa abonelik yükü 0', () {
    final h = computeHealthScore(
      transactions: [expense(300, now)],
      budgets: const [],
      subscriptions: [subscription(next: DateTime(2026, 12, 1), lastUsed: now)],
      categoryNames: const {},
      now: now,
    );
    final savings = _component(h, HealthComponentKind.savings);
    expect(savings.value, 0);
    expect(savings.detail, contains('gelir kaydı yok'));
    expect(_component(h, HealthComponentKind.subscriptions).value, 0);
  });

  test('abonelik yükü: gelirin %5i tam puan, %20si sıfır', () {
    HealthScore withSubs(double monthly) => computeHealthScore(
          transactions: [income(10000, now)],
          budgets: const [],
          subscriptions: [subscription(amount: monthly, next: DateTime(2026, 12, 1), lastUsed: now)],
          categoryNames: const {},
          now: now,
        );
    expect(_component(withSubs(500), HealthComponentKind.subscriptions).value, 1);
    expect(_component(withSubs(2000), HealthComponentKind.subscriptions).value, 0);
    expect(_component(withSubs(1250), HealthComponentKind.subscriptions).value, closeTo(0.5, 1e-9));
  });

  test('kullanılmayan abonelik önerisi en pahalıyı söyler', () {
    final h = computeHealthScore(
      transactions: [income(1000, now)],
      budgets: const [],
      subscriptions: [
        subscription(id: 'ucuz', amount: 50, next: DateTime(2026, 12, 1)),
        subscription(id: 'pahali', amount: 900, next: DateTime(2026, 12, 1)),
      ],
      categoryNames: const {},
      now: now,
    );
    expect(_component(h, HealthComponentKind.subscriptions).tip, contains('Abonelik pahali'));
  });

  test('skor her zaman 0-100 arasında', () {
    final h = computeHealthScore(
      transactions: [expense(1e9, now)],
      budgets: const [Budget(id: 'b', categoryId: 'c1', limit: 1, year: 2026, month: 11)],
      subscriptions: [subscription(amount: 1e9, next: DateTime(2026, 12, 1))],
      categoryNames: const {},
      now: now,
    );
    expect(h.score, inInclusiveRange(0, 100));
  });
}

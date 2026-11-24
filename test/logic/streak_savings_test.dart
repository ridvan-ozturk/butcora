import 'package:butcora/core/logic/savings_logic.dart';
import 'package:butcora/core/logic/streak.dart';
import 'package:butcora/data/models/savings_goal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

SavingsGoal goal({double target = 30000, double saved = 18000, DateTime? deadline}) => SavingsGoal(
      id: 'g',
      name: 'Tatil',
      targetAmount: target,
      savedAmount: saved,
      iconKey: 'beach',
      colorValue: 0,
      createdAt: DateTime(2026, 1, 1),
      deadline: deadline,
    );

void main() {
  group('recordStreak', () {
    final now = DateTime(2026, 11, 24, 15);

    test('boş veri 0', () {
      expect(recordStreak(const [], now), 0);
    });

    test('bugün dahil kesintisiz günler', () {
      expect(
        recordStreak([
          expense(1, DateTime(2026, 11, 24, 9)),
          expense(1, DateTime(2026, 11, 24, 18)), // aynı gün iki kez sayılmaz
          expense(1, DateTime(2026, 11, 23)),
          expense(1, DateTime(2026, 11, 22)),
          expense(1, DateTime(2026, 11, 20)), // boşluk
        ], now),
        3,
      );
    });

    test('bugün henüz kayıt yoksa seri dünden sayılır', () {
      expect(
        recordStreak([expense(1, DateTime(2026, 11, 23)), expense(1, DateTime(2026, 11, 22))], now),
        2,
      );
    });

    test('dün de yoksa seri kırılmıştır', () {
      expect(recordStreak([expense(1, DateTime(2026, 11, 22))], now), 0);
    });

    test('ay sınırını geçer', () {
      expect(
        recordStreak([
          expense(1, DateTime(2026, 12, 1)),
          expense(1, DateTime(2026, 11, 30)),
          expense(1, DateTime(2026, 11, 29)),
        ], DateTime(2026, 12, 1, 20)),
        3,
      );
    });
  });

  group('Kumbara', () {
    final now = DateTime(2026, 11, 24, 15);

    test('günlük ayırma = kalan tutar / kalan gün', () {
      // 12.000 ₺ kaldı, 100 gün var -> günde 120 ₺
      expect(dailySavingNeeded(goal(deadline: DateTime(2027, 3, 4)), now), 120);
    });

    test('tarih yoksa, hedef tamamlandıysa veya süre bittiyse null', () {
      expect(dailySavingNeeded(goal(), now), isNull);
      expect(dailySavingNeeded(goal(saved: 30000, deadline: DateTime(2027, 1, 1)), now), isNull);
      expect(dailySavingNeeded(goal(deadline: DateTime(2026, 11, 24)), now), isNull); // bugün
      expect(dailySavingNeeded(goal(deadline: DateTime(2026, 11, 1)), now), isNull);
    });

    test('süresi geçmiş ve tamamlanmamış hedef gecikmiş sayılır', () {
      expect(isOverdue(goal(deadline: DateTime(2026, 11, 1)), now), isTrue);
      expect(isOverdue(goal(saved: 30000, deadline: DateTime(2026, 11, 1)), now), isFalse);
      expect(isOverdue(goal(), now), isFalse);
    });

    test('konfeti yalnızca hedef bu eklemeyle tamamlanınca', () {
      expect(reachesGoal(savedBefore: 29000, savedAfter: 30000, target: 30000), isTrue);
      expect(reachesGoal(savedBefore: 29000, savedAfter: 29999, target: 30000), isFalse);
      expect(reachesGoal(savedBefore: 30000, savedAfter: 31000, target: 30000), isFalse);
    });

    test('ilerleme 0-1 arasında sınırlanır, hedef 0 ise 0', () {
      expect(goal(saved: 45000).progress, 1);
      expect(goal(target: 0).progress, 0);
      expect(goal().progress, 0.6);
    });
  });
}

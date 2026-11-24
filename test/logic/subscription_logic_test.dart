import 'package:butcora/core/logic/subscription_logic.dart';
import 'package:butcora/data/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  var ids = 0;
  String newId() => 'r${ids++}';

  group('toplamlar', () {
    test('aylık ve yıllık toplam, yıllık abonelik 12ye bölünür', () {
      final subs = [
        subscription(id: 'a', amount: 100, next: DateTime(2026, 12, 1)),
        subscription(id: 'b', amount: 1200, cycle: BillingCycle.yearly, next: DateTime(2027, 3, 1)),
        subscription(id: 'c', amount: 999, next: DateTime(2026, 12, 1), active: false),
      ];
      expect(monthlySubscriptionTotal(subs), 200);
      expect(yearlySubscriptionTotal(subs), 2400);
    });

    test('boş liste sıfır', () {
      expect(monthlySubscriptionTotal(const []), 0);
      expect(yearlySubscriptionTotal(const []), 0);
    });
  });

  group('isPossiblyUnused (30 gün)', () {
    final now = DateTime(2026, 11, 24, 15);

    test('hiç onaylanmadıysa şüpheli', () {
      expect(isPossiblyUnused(subscription(next: now), now), isTrue);
    });

    test('29 gün önce onaylandıysa değil, 30 gün olunca şüpheli', () {
      expect(
        isPossiblyUnused(subscription(next: now, lastUsed: DateTime(2026, 10, 26, 23)), now),
        isFalse,
      );
      expect(
        isPossiblyUnused(subscription(next: now, lastUsed: DateTime(2026, 10, 25, 1)), now),
        isTrue,
      );
    });
  });

  group('processRenewals', () {
    final now = DateTime(2026, 11, 24, 15);

    test('ödeme günü bugünse 1 işlem ve tarih 1 ay ileri', () {
      final s = subscription(amount: 229.99, next: DateTime(2026, 11, 24, 9));
      final r = processRenewals([s], now, newId: newId);

      expect(r.transactions, hasLength(1));
      final t = r.transactions.single;
      expect(t.amount, 229.99);
      expect(t.type, TransactionType.expense);
      expect(t.categoryId, 'subs');
      expect(t.accountId, 'card');
      expect(t.date, DateTime(2026, 11, 24, 9));
      expect(t.note, contains('otomatik yenileme'));
      expect(r.subscriptions.single.nextPaymentDate, DateTime(2026, 12, 24, 9));
    });

    test('kaçırılan her dönem için ayrı işlem', () {
      final s = subscription(next: DateTime(2026, 9, 15));
      final r = processRenewals([s], now, newId: newId);
      expect(r.transactions.map((t) => t.date), [
        DateTime(2026, 9, 15),
        DateTime(2026, 10, 15),
        DateTime(2026, 11, 15),
      ]);
      expect(r.subscriptions.single.nextPaymentDate, DateTime(2026, 12, 15));
      expect(r.transactions.map((t) => t.id).toSet(), hasLength(3));
    });

    test('ödeme günü gelmediyse veya abonelik pasifse işlem yok', () {
      final r = processRenewals([
        subscription(id: 'yarin', next: DateTime(2026, 11, 25)),
        subscription(id: 'pasif', next: DateTime(2026, 11, 1), active: false),
      ], now, newId: newId);
      expect(r.isEmpty, isTrue);
      expect(r.subscriptions, isEmpty);
    });

    test('yıllık abonelik 12 ay ileri alınır', () {
      final s = subscription(cycle: BillingCycle.yearly, next: DateTime(2026, 11, 1));
      final r = processRenewals([s], now, newId: newId);
      expect(r.subscriptions.single.nextPaymentDate, DateTime(2027, 11, 1));
    });

    test("ayın 31'i: Şubat'ta ayın son gününe çekilir", () {
      final s = subscription(next: DateTime(2027, 1, 31));
      final r = processRenewals([s], DateTime(2027, 2, 1), newId: newId);
      expect(r.subscriptions.single.nextPaymentDate, DateTime(2027, 2, 28));
    });

    test('boş liste', () {
      expect(processRenewals(const [], now, newId: newId).isEmpty, isTrue);
    });
  });

  test('hatırlatma ödemeden 1 gün önce 10:00', () {
    final s = subscription(next: DateTime(2026, 12, 8, 9));
    expect(reminderTimeFor(s), DateTime(2026, 12, 7, 10));
    // Ayın 1'i -> önceki ayın son günü
    expect(reminderTimeFor(subscription(next: DateTime(2027, 3, 1))), DateTime(2027, 2, 28, 10));
  });
}

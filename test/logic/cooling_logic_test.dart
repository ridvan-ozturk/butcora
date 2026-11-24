import 'package:butcora/core/logic/cooling_logic.dart';
import 'package:butcora/data/models/enums.dart';
import 'package:butcora/data/models/wish_item.dart';
import 'package:flutter_test/flutter_test.dart';

WishItem wish({
  String id = 'w',
  double amount = 2000,
  int hours = 48,
  DateTime? created,
  WishStatus status = WishStatus.cooling,
}) =>
    WishItem(
      id: id,
      name: 'Kulaklık',
      amount: amount,
      categoryId: 'fun',
      createdAt: created ?? DateTime(2026, 11, 24, 10),
      coolingHours: hours,
      status: status,
    );

void main() {
  final created = DateTime(2026, 11, 24, 10);

  test('kalan süre ve hazır olma 48 saat sonra', () {
    final w = wish(created: created);
    expect(w.readyAt, DateTime(2026, 11, 26, 10));
    expect(remainingCooling(w, DateTime(2026, 11, 25, 10)), const Duration(hours: 24));
    expect(isReadyToDecide(w, DateTime(2026, 11, 26, 9, 59)), isFalse);
    expect(isReadyToDecide(w, DateTime(2026, 11, 26, 10)), isTrue);
    expect(remainingCooling(w, DateTime(2026, 11, 27)), Duration.zero);
  });

  test('karar verilmiş istek hazır sayılmaz', () {
    expect(isReadyToDecide(wish(created: created, status: WishStatus.bought), DateTime(2027)), isFalse);
  });

  test('ilerleme 0-1 arasında', () {
    final w = wish(created: created, hours: 24);
    expect(coolingProgress(w, created), 0);
    expect(coolingProgress(w, created.add(const Duration(hours: 12))), 0.5);
    expect(coolingProgress(w, created.add(const Duration(days: 9))), 1);
    expect(coolingProgress(w, created.subtract(const Duration(hours: 1))), 0);
  });

  test('kalan süre biçimi', () {
    expect(formatRemaining(const Duration(hours: 23, minutes: 14)), '23 sa 14 dk');
    expect(formatRemaining(const Duration(hours: 5)), '5 sa');
    expect(formatRemaining(const Duration(minutes: 45)), '45 dk');
    expect(formatRemaining(const Duration(seconds: 20)), '1 dk');
    expect(formatRemaining(Duration.zero), 'Süre doldu');
  });

  test('kurtarılan para yalnızca vazgeçilenlerden; boş liste 0', () {
    expect(totalRescued(const []), 0);
    expect(
      totalRescued([
        wish(id: 'a', amount: 1000, status: WishStatus.skipped),
        wish(id: 'b', amount: 450, status: WishStatus.skipped),
        wish(id: 'c', amount: 9999, status: WishStatus.bought),
        wish(id: 'd', amount: 9999),
      ]),
      1450,
    );
  });

  test('aktif istekler en yakın biten önce', () {
    final list = activeWishes([
      wish(id: 'uzun', hours: 72, created: created),
      wish(id: 'bitti', status: WishStatus.skipped),
      wish(id: 'kisa', hours: 24, created: created),
    ]);
    expect(list.map((w) => w.id), ['kisa', 'uzun']);
  });

  test('Aldım: istek tutarında, kategorisinde gider işlemi', () {
    final t = purchaseTransaction(wish(), id: 'tx', accountId: 'card', now: DateTime(2026, 11, 26, 12));
    expect(t.type, TransactionType.expense);
    expect(t.amount, 2000);
    expect(t.categoryId, 'fun');
    expect(t.accountId, 'card');
    expect(t.note, 'Kulaklık (Soğuma Odası)');
  });
}

import 'package:butcora/core/logic/reminders.dart';
import 'package:butcora/data/models/wish_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  final now = DateTime(2026, 11, 24, 15);

  WishItem wish(String id, {required int hoursAgo, int hours = 24, WishStatus status = WishStatus.cooling}) =>
      WishItem(
        id: id,
        name: 'İstek $id',
        amount: 1500,
        categoryId: 'fun',
        createdAt: now.subtract(Duration(hours: hoursAgo)),
        coolingHours: hours,
        status: status,
      );

  test('boş veri: hatırlatma yok', () {
    expect(buildReminders(subscriptions: const [], wishes: const [], now: now), isEmpty);
  });

  test('abonelik + soğuyan istek, geçmişte kalanlar ve kararı verilenler hariç, zamana göre sıralı', () {
    final list = buildReminders(
      subscriptions: [
        subscription(id: 'gym', amount: 1200, next: DateTime(2026, 12, 10, 9)),
        subscription(id: 'eski', next: DateTime(2026, 11, 24)), // hatırlatma zamanı geçti
        subscription(id: 'pasif', next: DateTime(2026, 12, 1), active: false),
      ],
      wishes: [
        wish('a', hoursAgo: 2), // 22 saat sonra hazır
        wish('b', hoursAgo: 30), // süresi geçti
        wish('c', hoursAgo: 1, status: WishStatus.skipped),
      ],
      now: now,
    );
    expect(list, hasLength(2));
    expect(list.first.channel, ReminderChannel.cooling);
    expect(list.first.payload, '/cooling');
    expect(list.first.title, '🧊 Soğuma bitti: İstek a');
    expect(list.first.body, '₺1.500. Hâlâ istiyor musun?');
    expect(list.last.channel, ReminderChannel.subscriptions);
    expect(list.last.when, DateTime(2026, 12, 9, 10));
    expect(list.last.body, contains('₺1.200'));
  });

  test('pişmanlık hatırlatması kategori adıyla', () {
    final t = expense(850, DateTime(2026, 11, 23, 12), categoryId: 'giyim');
    final list = buildReminders(
      subscriptions: const [],
      wishes: const [],
      regretPending: [t],
      categoryNames: const {'giyim': 'Giyim'},
      regretTimeOf: (t) => t.date.add(const Duration(days: 3)),
      now: now,
    );
    expect(list.single.channel, ReminderChannel.regret);
    expect(list.single.body, "₺850'lik Giyim harcamandan memnun musun?");
    expect(list.single.payload, '/regret');
  });

  test("kimlikler özellikler arasında çakışmaz", () {
    final list = buildReminders(
      subscriptions: [subscription(id: 'x', next: DateTime(2026, 12, 10))],
      wishes: [wish('x', hoursAgo: 1)],
      now: now,
    );
    expect(list.map((r) => r.id).toSet(), hasLength(2));
  });
}

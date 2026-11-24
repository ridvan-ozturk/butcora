import 'package:butcora/core/logic/widget_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  final now = DateTime(2026, 11, 24, 15);

  test('bugünün giderleri toplanır, dün ve gelirler sayılmaz', () {
    final tx = [
      expense(275, DateTime(2026, 11, 24, 9)),
      expense(1250.4, DateTime(2026, 11, 24, 14)),
      expense(999, DateTime(2026, 11, 23, 23, 59)),
      income(42000, DateTime(2026, 11, 24, 10)),
    ];
    expect(todaySpending(tx, now), closeTo(1525.4, 1e-9));

    final data = buildWidgetData(score: 69, scoreLabel: 'İyi', transactions: tx, now: now);
    expect(data[WidgetKeys.score], '69');
    expect(data[WidgetKeys.scoreLabel], 'İyi');
    expect(data[WidgetKeys.today], '₺1.525');
    expect(data[WidgetKeys.todayCaption], 'Bugün · 2 işlem');
  });

  test('boş veri: ₺0 ve "harcama yok"', () {
    final data = buildWidgetData(score: 0, scoreLabel: 'Riskli', transactions: const [], now: now);
    expect(todaySpending(const [], now), 0);
    expect(data[WidgetKeys.today], '₺0');
    expect(data[WidgetKeys.todayCaption], 'Bugün harcama yok');
  });

  test('gece yarısı sınırı', () {
    final tx = [expense(100, DateTime(2026, 11, 25, 0, 0))];
    expect(todaySpending(tx, DateTime(2026, 11, 24, 23, 59)), 0);
    expect(todaySpending(tx, DateTime(2026, 11, 25, 0, 1)), 100);
  });
}

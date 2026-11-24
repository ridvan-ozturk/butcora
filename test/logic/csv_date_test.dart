import 'package:butcora/core/logic/csv_export.dart';
import 'package:butcora/core/logic/date_utils.dart';
import 'package:butcora/data/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('date_utils', () {
    test('addMonths ay sonunu korur (artık yıl dahil)', () {
      expect(addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
      expect(addMonths(DateTime(2028, 1, 31), 1), DateTime(2028, 2, 29));
      expect(addMonths(DateTime(2026, 12, 15, 9), 1), DateTime(2027, 1, 15, 9));
      expect(addMonths(DateTime(2026, 11, 30), 12), DateTime(2027, 11, 30));
    });

    test('daysInMonth', () {
      expect(daysInMonth(2026, 11), 30);
      expect(daysInMonth(2027, 2), 28);
      expect(daysInMonth(2028, 2), 29);
    });

    test('daysBetween saatleri yok sayar', () {
      expect(daysBetween(DateTime(2026, 11, 24, 23), DateTime(2026, 11, 25, 1)), 1);
      expect(daysBetween(DateTime(2026, 11, 30), DateTime(2026, 12, 1)), 1);
      expect(daysBetween(DateTime(2026, 11, 25), DateTime(2026, 11, 24)), -1);
    });
  });

  group('transactionsToCsv', () {
    test('boş veri: yalnızca BOM ve başlık', () {
      final csv = transactionsToCsv(const [], categoryNames: const {}, accountNames: const {});
      expect(csv.codeUnitAt(0), 0xFEFF);
      expect(csv.trim().split('\n'), hasLength(1));
      expect(csv, contains('Tarih;Tür;Kategori;Hesap;Tutar;Not;Duygu'));
    });

    test('tarihe göre sıralı, giderler eksi, Türkçe ondalık, özel karakter tırnaklı', () {
      final csv = transactionsToCsv(
        [
          expense(1234.5, DateTime(2026, 11, 5, 9, 7), note: 'Market; "büyük"', mood: Mood.stressed),
          income(42000, DateTime(2026, 11, 1, 9)),
        ],
        categoryNames: const {'c1': 'Market', 'salary': 'Maaş'},
        accountNames: const {'a1': 'Kart'},
      );
      final lines = csv.trim().split('\n');
      expect(lines[1], '2026-11-01 09:00;Gelir;Maaş;Kart;42000,00;;');
      expect(lines[2], '2026-11-05 09:07;Gider;Market;Kart;-1234,50;"Market; ""büyük""";Stresli');
    });
  });
}

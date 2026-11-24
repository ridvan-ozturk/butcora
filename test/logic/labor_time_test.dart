import 'package:butcora/core/logic/labor_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('laborTimeFor', () {
    test('tutarı saatlik ücrete bölüp dakikaya çevirir', () {
      // 833,33 ₺ / 250 ₺ = 3,33 saat = 200 dk
      expect(laborTimeFor(833.33, 250), const Duration(minutes: 200));
      expect(laborTimeFor(1000, 250), const Duration(hours: 4));
    });

    test('saatlik ücret 0, negatif veya girilmemişse null', () {
      expect(laborTimeFor(1000, 0), isNull);
      expect(laborTimeFor(1000, -50), isNull);
      expect(laborTimeFor(1000, null), isNull);
    });

    test('tutar 0 veya negatifse null', () {
      expect(laborTimeFor(0, 250), isNull);
      expect(laborTimeFor(-10, 250), isNull);
    });
  });

  group('formatLaborTime', () {
    test('saat ve dakika', () {
      expect(formatLaborTime(const Duration(minutes: 200)), '3 sa 20 dk');
    });

    test('yalnız dakika / yalnız saat', () {
      expect(formatLaborTime(const Duration(minutes: 45)), '45 dk');
      expect(formatLaborTime(const Duration(hours: 2)), '2 sa');
    });

    test('1 dakikanın altı', () {
      expect(formatLaborTime(Duration.zero), "1 dk'dan az");
      expect(formatLaborTime(const Duration(seconds: 30)), "1 dk'dan az");
    });
  });

  group('formatHours', () {
    test('tek ondalık, Türkçe virgül, gereksiz ,0 yok', () {
      expect(formatHours(const Duration(minutes: 750)), '12,5');
      expect(formatHours(const Duration(hours: 2)), '2');
    });

    test('100 saat ve üstü ondalıksız', () {
      expect(formatHours(const Duration(minutes: 6390)), '107');
    });
  });
}

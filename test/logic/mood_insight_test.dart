import 'package:butcora/core/logic/mood_insight.dart';
import 'package:butcora/data/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  final day = DateTime(2026, 11, 10);

  test('boş veri: sıfır istatistik ve yönlendirici mesaj', () {
    final a = analyzeMoods(const []);
    expect(a.taggedCount, 0);
    expect(a.stats, hasLength(Mood.values.length));
    expect(a.stats.every((s) => s.average == 0), isTrue);
    expect(a.insight, contains('duygu etiketi ekledikçe'));
  });

  test('4ten az etiketli işlemde içgörü yok', () {
    final a = analyzeMoods([
      expense(100, day, mood: Mood.stressed),
      expense(100, day, mood: Mood.neutral),
      expense(100, day, mood: Mood.neutral),
    ]);
    expect(a.insight, contains('duygu etiketi ekledikçe'));
  });

  test('nötre göre yüzde fark hesaplanır', () {
    final a = analyzeMoods([
      expense(100, day, mood: Mood.neutral),
      expense(100, day, mood: Mood.neutral),
      expense(140, day, mood: Mood.stressed),
      expense(140, day, mood: Mood.stressed),
    ]);
    expect(
      a.insight,
      'Stresliyken nötr olduğun zamanlara göre ortalama %40 daha fazla harcıyorsun.',
    );
    final stressed = a.stats.firstWhere((s) => s.mood == Mood.stressed);
    expect(stressed.total, 280);
    expect(stressed.count, 2);
    expect(stressed.average, 140);
  });

  test('nötr yetersizse etiketsiz + nötr ortalaması taban olur', () {
    final a = analyzeMoods([
      expense(100, day),
      expense(100, day),
      expense(150, day, mood: Mood.sad),
      expense(150, day, mood: Mood.sad),
      expense(100, day, mood: Mood.happy),
      expense(100, day, mood: Mood.happy),
    ]);
    expect(a.insight, 'Üzgünken genel ortalamana göre ortalama %50 daha fazla harcıyorsun.');
  });

  test('%10dan küçük fark "belirgin değil" sayılır', () {
    final a = analyzeMoods([
      expense(100, day, mood: Mood.neutral),
      expense(100, day, mood: Mood.neutral),
      expense(105, day, mood: Mood.happy),
      expense(105, day, mood: Mood.happy),
    ]);
    expect(a.insight, contains('belirgin bir fark'));
  });

  test('gelirler ve [from] öncesi giderler sayılmaz', () {
    final a = analyzeMoods([
      income(100000, day, mood: Mood.happy),
      expense(500, DateTime(2026, 1, 1), mood: Mood.sad),
      expense(50, day, mood: Mood.sad),
    ], from: DateTime(2026, 10, 1));
    expect(a.taggedCount, 1);
    expect(a.stats.firstWhere((s) => s.mood == Mood.happy).count, 0);
    expect(a.stats.firstWhere((s) => s.mood == Mood.sad).total, 50);
  });
}

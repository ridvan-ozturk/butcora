import 'package:butcora/core/logic/fixed_costs.dart';
import 'package:butcora/core/logic/regret_logic.dart';
import 'package:butcora/core/logic/tr_suffix.dart';
import 'package:butcora/data/models/category.dart';
import 'package:butcora/data/models/enums.dart';
import 'package:butcora/data/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Transaction answered(double amount, String cat, RegretAnswer a, {Mood? mood}) =>
    expense(amount, DateTime(2026, 11, 1), categoryId: cat, mood: mood).copyWith(regret: a);

void main() {
  final now = DateTime(2026, 11, 24, 15);
  const fixed = {'rent'};

  group('sorulacak harcamalar', () {
    test('eşiğin üstü, 3 gün geçmiş, 30 günden yeni, sabit gider değil, cevapsız', () {
      final list = pendingRegretChecks(
        [
          expense(850, DateTime(2026, 11, 20, 12), categoryId: 'giyim'), // ✓
          expense(500, DateTime(2026, 11, 20), categoryId: 'giyim'), // eşitlik: sorulmaz
          expense(900, DateTime(2026, 11, 22), categoryId: 'giyim'), // 3 gün olmadı
          expense(15000, DateTime(2026, 11, 2), categoryId: 'rent'), // sabit gider
          expense(700, DateTime(2026, 10, 1), categoryId: 'giyim'), // 30 günden eski
          answered(950, 'giyim', RegretAnswer.worth), // cevaplanmış
          income(42000, DateTime(2026, 11, 1)),
        ],
        threshold: 500,
        fixedIds: fixed,
        now: now,
      );
      expect(list.map((t) => t.amount), [850]);
    });

    test('tam 3. gün aynı saatte sorulur', () {
      final t = expense(600, DateTime(2026, 11, 21, 15), categoryId: 'x');
      expect(pendingRegretChecks([t], threshold: 500, fixedIds: const {}, now: now), hasLength(1));
      expect(upcomingRegretChecks([t], threshold: 500, fixedIds: const {}, now: now), isEmpty);
    });

    test('yaklaşan kontroller bildirim için', () {
      final t = expense(600, DateTime(2026, 11, 23), categoryId: 'x');
      final up = upcomingRegretChecks([t], threshold: 500, fixedIds: const {}, now: now);
      expect(up.single.id, t.id);
      expect(regretAskTime(t), DateTime(2026, 11, 26));
    });

    test('boş veri', () {
      expect(pendingRegretChecks(const [], threshold: 500, fixedIds: const {}, now: now), isEmpty);
    });
  });

  group('analiz', () {
    test('boş veri: oran 0, içgörü yok', () {
      final a = analyzeRegrets(const [], categoryNames: const {});
      expect(a.answeredCount, 0);
      expect(a.overallRatio, 0);
      expect(a.categoryInsight, isNull);
      expect(a.moodInsight, isNull);
    });

    test('kategori ve duygu içgörüsü; kararsızım pişmanlık sayılmaz', () {
      final a = analyzeRegrets([
        answered(1000, 'giyim', RegretAnswer.regret, mood: Mood.stressed),
        answered(1000, 'giyim', RegretAnswer.regret, mood: Mood.stressed),
        answered(1000, 'giyim', RegretAnswer.regret, mood: Mood.sad),
        answered(1000, 'giyim', RegretAnswer.worth, mood: Mood.stressed),
        answered(1000, 'giyim', RegretAnswer.unsure),
        answered(1000, 'market', RegretAnswer.worth, mood: Mood.happy),
        answered(1000, 'market', RegretAnswer.regret, mood: Mood.happy),
        answered(1000, 'tek', RegretAnswer.regret), // tek cevap: içgörüye girmez
      ], categoryNames: const {'giyim': 'Giyim', 'market': 'Market'});

      expect(a.answeredCount, 8);
      expect(a.regretCount, 5);
      expect(a.categoryInsight, "Giyim harcamalarının %60'ından pişman oluyorsun.");
      expect(a.moodInsight, "Stresliyken yaptığın harcamaların %67'sinden pişmansın.");
      final giyim = a.byCategory.firstWhere((s) => s.key == 'giyim');
      expect(giyim.answered, 5);
      expect(giyim.regretted, 3);
    });

    test('hiç pişmanlık yoksa içgörü yok', () {
      final a = analyzeRegrets([
        answered(1000, 'giyim', RegretAnswer.worth, mood: Mood.happy),
        answered(1000, 'giyim', RegretAnswer.worth, mood: Mood.happy),
      ], categoryNames: const {'giyim': 'Giyim'});
      expect(a.categoryInsight, isNull);
      expect(a.moodInsight, isNull);
    });
  });

  test('Türkçe yüzde eki', () {
    expect(percentAblative(60), "%60'ından");
    expect(percentAblative(67), "%67'sinden");
    expect(percentAblative(70), "%70'inden");
    expect(percentAblative(100), "%100'ünden");
    expect(percentAblative(33), "%33'ünden");
    expect(percentAblative(50), "%50'sinden");
    expect(percentAblative(25), "%25'inden");
    expect(percentAblative(40), "%40'ından");
    expect(percentAblative(9), "%9'undan");
    expect(percentAblative(10), "%10'undan");
    expect(percentAblative(0), "%0'ından");
  });

  test('Türkçe yüzde iyelik ve belirtme ekleri', () {
    expect(percentPossessive(4), "%4'ü");
    expect(percentPossessive(16), "%16'sı");
    expect(percentPossessive(60), "%60'ı");
    expect(percentPossessive(7), "%7'si");
    expect(percentAccusative(7), "%7'sini");
    expect(percentAccusative(35), "%35'ini");
    expect(percentAccusative(89), "%89'unu");
    expect(percentAccusative(60), "%60'ını");
    expect(percentAccusative(100), "%100'ünü");
    expect(percentAccusative(20), "%20'sini");
  });

  test('sabit gider kategorileri: kira, fatura, abonelik ikonları + abonelik kategorisi', () {
    Category c(String id, String icon) =>
        Category(id: id, name: id, type: TransactionType.expense, iconKey: icon, colorValue: 0);
    final ids = fixedCategoryIds(
      [c('kira', 'home'), c('fatura', 'receipt'), c('market', 'cart'), c('abone', 'subscriptions')],
      [subscription(next: now)], // kategori 'subs'
    );
    expect(ids, {'kira', 'fatura', 'abone', 'subs'});
  });
}

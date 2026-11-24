/// PİŞMANLIK TESTİ (saf Dart): büyük harcamalardan 3 gün sonra "memnun
/// musun?" diye sorulur; cevaplardan kategori ve duygu bazında pişmanlık
/// oranı ve içgörü çıkar.
library;

import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';

/// Harcamadan kaç gün sonra sorulur.
const regretDelay = Duration(days: 3);

/// Bundan eski harcamalar artık sorulmaz (biriken sorularla boğmasın).
const regretMaxAge = Duration(days: 30);

/// İçgörü için bir grupta gereken en az cevap.
const minAnswersForInsight = 2;

DateTime regretAskTime(Transaction t) => t.date.add(regretDelay);

bool _isCandidate(Transaction t, double threshold, Set<String> fixedIds) =>
    t.isExpense && t.amount > threshold && !fixedIds.contains(t.categoryId);

/// Sorma zamanı gelmiş, cevaplanmamış harcamalar (en eskisi önce).
List<Transaction> pendingRegretChecks(
  Iterable<Transaction> transactions, {
  required double threshold,
  required Set<String> fixedIds,
  required DateTime now,
}) {
  return transactions
      .where((t) =>
          t.regret == null &&
          _isCandidate(t, threshold, fixedIds) &&
          !regretAskTime(t).isAfter(now) &&
          now.difference(t.date) <= regretMaxAge)
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date));
}

/// Henüz sorma zamanı gelmemiş adaylar (bildirim kurulur).
List<Transaction> upcomingRegretChecks(
  Iterable<Transaction> transactions, {
  required double threshold,
  required Set<String> fixedIds,
  required DateTime now,
}) {
  return transactions
      .where((t) => t.regret == null && _isCandidate(t, threshold, fixedIds) && regretAskTime(t).isAfter(now))
      .toList();
}

class RegretStat {
  const RegretStat({required this.key, required this.answered, required this.regretted});

  /// Kategori id'si veya Mood.
  final Object key;
  final int answered;
  final int regretted;

  double get ratio => answered == 0 ? 0 : regretted / answered;
}

List<RegretStat> _group(Iterable<Transaction> answered, Object? Function(Transaction) keyOf) {
  final total = <Object, int>{};
  final bad = <Object, int>{};
  for (final t in answered) {
    final key = keyOf(t);
    if (key == null) continue;
    total[key] = (total[key] ?? 0) + 1;
    if (t.regret == RegretAnswer.regret) bad[key] = (bad[key] ?? 0) + 1;
  }
  return [
    for (final e in total.entries) RegretStat(key: e.key, answered: e.value, regretted: bad[e.key] ?? 0),
  ]..sort((a, b) {
      final r = b.ratio.compareTo(a.ratio);
      return r != 0 ? r : b.answered.compareTo(a.answered);
    });
}

class RegretAnalysis {
  const RegretAnalysis({
    required this.answeredCount,
    required this.regretCount,
    required this.byCategory,
    required this.byMood,
    required this.categoryInsight,
    required this.moodInsight,
  });

  final int answeredCount;
  final int regretCount;
  final List<RegretStat> byCategory;
  final List<RegretStat> byMood;
  final String? categoryInsight;
  final String? moodInsight;

  double get overallRatio => answeredCount == 0 ? 0 : regretCount / answeredCount;
}

RegretAnalysis analyzeRegrets(
  Iterable<Transaction> transactions, {
  required Map<String, String> categoryNames,
}) {
  final answered = transactions.where((t) => t.isExpense && t.regret != null).toList();
  final byCategory = _group(answered, (t) => t.categoryId);
  final byMood = _group(answered, (t) => t.mood);

  String? categoryInsight;
  final topCategory = byCategory.where((s) => s.answered >= minAnswersForInsight).firstOrNull;
  if (topCategory != null && topCategory.regretted > 0) {
    final name = categoryNames[topCategory.key] ?? 'Bu kategori';
    categoryInsight =
        '$name harcamalarının ${percentAblative((topCategory.ratio * 100).round())} pişman oluyorsun.';
  }

  String? moodInsight;
  final topMood = byMood.where((s) => s.answered >= minAnswersForInsight).firstOrNull;
  if (topMood != null && topMood.regretted > 0) {
    final mood = topMood.key as Mood;
    moodInsight =
        '${mood.whileLabel} yaptığın harcamaların ${percentAblative((topMood.ratio * 100).round())} pişmansın.';
  }

  return RegretAnalysis(
    answeredCount: answered.length,
    regretCount: answered.where((t) => t.regret == RegretAnswer.regret).length,
    byCategory: byCategory,
    byMood: byMood,
    categoryInsight: categoryInsight,
    moodInsight: moodInsight,
  );
}

/// "%60'ından", "%67'sinden", "%100'ünden": sayının okunuşuna göre
/// iyelik + ayrılma eki (Türkçe ünlü uyumu).
String percentAblative(int p) {
  final n = p.abs();
  final String suffix;
  if (n == 0) {
    suffix = 'ından'; // sıfır
  } else if (n % 1000000 == 0) {
    suffix = 'undan'; // milyon
  } else if (n % 1000 == 0) {
    suffix = 'inden'; // bin
  } else if (n % 100 == 0) {
    suffix = 'ünden'; // yüz
  } else if (n % 10 == 0) {
    suffix = const {
      1: 'undan', // on
      2: 'sinden', // yirmi
      3: 'undan', // otuz
      4: 'ından', // kırk
      5: 'sinden', // elli
      6: 'ından', // altmış
      7: 'inden', // yetmiş
      8: 'inden', // seksen
      9: 'ından', // doksan
    }[(n ~/ 10) % 10]!;
  } else {
    suffix = const {
      1: 'inden', // bir
      2: 'sinden', // iki
      3: 'ünden', // üç
      4: 'ünden', // dört
      5: 'inden', // beş
      6: 'sından', // altı
      7: 'sinden', // yedi
      8: 'inden', // sekiz
      9: 'undan', // dokuz
    }[n % 10]!;
  }
  return "%$p'$suffix";
}

/// DUYGU ANALİZİ (saf Dart): duygu etiketli giderlerden istatistik ve
/// gerçek veriye dayanan tek cümlelik içgörü.
library;

import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';

class MoodStat {
  const MoodStat({required this.mood, required this.total, required this.count});

  final Mood mood;
  final double total;
  final int count;

  double get average => count == 0 ? 0 : total / count;
}

class MoodAnalysis {
  const MoodAnalysis({required this.stats, required this.insight, required this.taggedCount});

  /// Her duygu için (sırası Mood.values ile aynı).
  final List<MoodStat> stats;

  /// "Stresliyken ortalama %40 daha fazla harcıyorsun" gibi.
  final String insight;
  final int taggedCount;
}

/// Anlamlı bir içgörü için gereken en az etiketli işlem sayısı.
const minTaggedForInsight = 4;

/// Bu oranın altındaki farklar "belirgin değil" sayılır.
const minDifferenceRatio = 0.10;

/// [from] verilirse yalnızca o tarihten sonraki giderler kullanılır.
MoodAnalysis analyzeMoods(Iterable<Transaction> transactions, {DateTime? from}) {
  final expenses = transactions.where(
    (t) => t.isExpense && (from == null || !t.date.isBefore(from)),
  );

  final totals = {for (final m in Mood.values) m: 0.0};
  final counts = {for (final m in Mood.values) m: 0};
  var untaggedTotal = 0.0;
  var untaggedCount = 0;
  for (final t in expenses) {
    final mood = t.mood;
    if (mood == null) {
      untaggedTotal += t.amount;
      untaggedCount++;
    } else {
      totals[mood] = totals[mood]! + t.amount;
      counts[mood] = counts[mood]! + 1;
    }
  }

  final stats = [
    for (final m in Mood.values) MoodStat(mood: m, total: totals[m]!, count: counts[m]!),
  ];
  final tagged = stats.fold(0, (sum, s) => sum + s.count);

  return MoodAnalysis(
    stats: stats,
    taggedCount: tagged,
    insight: _insight(stats, tagged, untaggedTotal, untaggedCount),
  );
}

String _insight(List<MoodStat> stats, int tagged, double untaggedTotal, int untaggedCount) {
  if (tagged < minTaggedForInsight) {
    return 'Harcamalarına duygu etiketi ekledikçe burada sana özel bir içgörü göreceksin.';
  }

  // Karşılaştırma tabanı: "Nötr" işlemler yeterliyse onlar, yoksa
  // etiketsiz + nötr tüm giderlerin ortalaması.
  final neutral = stats.firstWhere((s) => s.mood == Mood.neutral);
  final double baseline;
  final String baselineLabel;
  if (neutral.count >= 2) {
    baseline = neutral.average;
    baselineLabel = 'nötr olduğun zamanlara göre';
  } else {
    final count = neutral.count + untaggedCount;
    baseline = count == 0 ? 0 : (neutral.total + untaggedTotal) / count;
    baselineLabel = 'genel ortalamana göre';
  }
  if (baseline <= 0) {
    return 'Karşılaştırma için yeterli veri yok; birkaç "Nötr" harcama da etiketle.';
  }

  // Nötr dışındaki, en az 2 işlemi olan duygular arasında en yüksek ortalama.
  final candidates = stats.where((s) => s.mood != Mood.neutral && s.count >= 2).toList()
    ..sort((a, b) => b.average.compareTo(a.average));
  if (candidates.isEmpty) {
    return 'Duygularına göre harcamanda belirgin bir fark görünmüyor.';
  }

  final top = candidates.first;
  final ratio = top.average / baseline - 1;
  if (ratio < minDifferenceRatio) {
    return 'Duygularına göre harcamanda belirgin bir fark görünmüyor. Güzel bir denge!';
  }
  final percent = (ratio * 100).round();
  return '${top.mood.whileLabel} $baselineLabel ortalama %$percent daha fazla harcıyorsun.';
}

/// AYLIK ÖZET ("Wrapped") hesapları (saf Dart).
library;

import '../../data/models/enums.dart';
import '../../data/models/subscription.dart';
import '../../data/models/transaction.dart';
import 'date_utils.dart';
import 'labor_time.dart';
import 'subscription_logic.dart';

const turkishMonths = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

const turkishWeekdays = [
  'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar',
];

String monthName(int month) => turkishMonths[(month - 1) % 12];

/// Özet kartının görünmesi için ayda gereken en az gider sayısı.
const minExpensesForWrap = 5;

class MonthlyWrap {
  const MonthlyWrap({
    required this.month,
    required this.totalExpense,
    required this.totalIncome,
    required this.expenseCount,
    required this.topCategoryId,
    required this.topCategoryAmount,
    required this.laborTime,
    required this.costliestMood,
    required this.costliestMoodAverage,
    required this.busiestDay,
    required this.busiestDayAmount,
    required this.subscriptionMonthly,
    required this.healthScore,
    required this.advice,
    this.flexibleExpense = 0,
  });

  /// Ayın ilk günü.
  final DateTime month;
  final double totalExpense;
  final double totalIncome;
  final int expenseCount;

  final String? topCategoryId;
  final double topCategoryAmount;

  /// Toplam harcamanın emek karşılığı (ücret yoksa null).
  final Duration? laborTime;

  /// Ortalama harcaması en yüksek duygu (en az 2 işlem). Yoksa null.
  final Mood? costliestMood;
  final double costliestMoodAverage;

  /// En çok harcanan takvim günü.
  final DateTime? busiestDay;
  final double busiestDayAmount;

  final double subscriptionMonthly;
  final int healthScore;

  /// Gelecek ay için tek cümlelik tavsiye.
  final String advice;

  String get monthLabel => monthName(month.month);
  String get nextMonthLabel => monthName(month.month + 1);

  /// Sabit giderler (kira, fatura, abonelik) hariç toplam harcama.
  final double flexibleExpense;

  /// En çok harcanan kategorinin, sabit giderler hariç toplamdaki payı (0-1).
  double get topCategoryShare => flexibleExpense <= 0 ? 0 : topCategoryAmount / flexibleExpense;

  /// Aboneliklerin bu ayki giderdeki payı (0-1).
  double get subscriptionShare =>
      totalExpense <= 0 ? 0 : (subscriptionMonthly / totalExpense).clamp(0.0, 1.0);

  bool get hasEnoughData => expenseCount >= minExpensesForWrap;
}

MonthlyWrap computeMonthlyWrap({
  required Iterable<Transaction> transactions,
  required Iterable<Subscription> subscriptions,
  required Map<String, String> categoryNames,
  required double? hourlyWage,
  required int healthScore,
  required DateTime month,
  required DateTime now,
  Set<String> fixedCategoryIds = const {},
}) {
  final expenses = transactions
      .where((t) => t.isExpense && t.date.year == month.year && t.date.month == month.month)
      .toList();
  final totalIncome = transactions
      .where((t) => !t.isExpense && t.date.year == month.year && t.date.month == month.month)
      .fold(0.0, (s, t) => s + t.amount);
  final total = expenses.fold(0.0, (s, t) => s + t.amount);

  // "En çok" kartlarında sabit giderler (kira, fatura, abonelik) hariç:
  // her ay zaten aynı oldukları için bir şey anlatmazlar.
  final flexible = expenses.where((t) => !fixedCategoryIds.contains(t.categoryId)).toList();
  final flexibleTotal = flexible.fold(0.0, (s, t) => s + t.amount);

  // En çok harcanan kategori
  final byCategory = <String, double>{};
  for (final t in flexible) {
    byCategory[t.categoryId] = (byCategory[t.categoryId] ?? 0) + t.amount;
  }
  final topCategory = _maxEntry(byCategory);

  // En pahalı duygu: ortalaması en yüksek, en az 2 işlemli
  final moodTotals = <Mood, double>{};
  final moodCounts = <Mood, int>{};
  for (final t in expenses) {
    final m = t.mood;
    if (m == null) continue;
    moodTotals[m] = (moodTotals[m] ?? 0) + t.amount;
    moodCounts[m] = (moodCounts[m] ?? 0) + 1;
  }
  Mood? costliestMood;
  var costliestAvg = 0.0;
  for (final m in Mood.values) {
    final count = moodCounts[m] ?? 0;
    if (count < 2) continue;
    final avg = moodTotals[m]! / count;
    if (avg > costliestAvg) {
      costliestAvg = avg;
      costliestMood = m;
    }
  }

  // En çok harcanan gün
  final byDay = <DateTime, double>{};
  for (final t in flexible) {
    final d = dateOnly(t.date);
    byDay[d] = (byDay[d] ?? 0) + t.amount;
  }
  final busiest = _maxEntry(byDay);

  final subsMonthly = monthlySubscriptionTotal(subscriptions);

  return MonthlyWrap(
    month: DateTime(month.year, month.month),
    totalExpense: total,
    totalIncome: totalIncome,
    flexibleExpense: flexibleTotal,
    expenseCount: expenses.length,
    topCategoryId: topCategory?.key,
    topCategoryAmount: topCategory?.value ?? 0,
    laborTime: laborTimeFor(total, hourlyWage),
    costliestMood: costliestMood,
    costliestMoodAverage: costliestAvg,
    busiestDay: busiest?.key,
    busiestDayAmount: busiest?.value ?? 0,
    subscriptionMonthly: subsMonthly,
    healthScore: healthScore,
    advice: _advice(
      subscriptions: subscriptions,
      topCategoryName: topCategory == null ? null : categoryNames[topCategory.key],
      topCategoryAmount: topCategory?.value ?? 0,
      costliestMood: costliestMood,
      totalIncome: totalIncome,
      totalExpense: total,
      nextMonth: monthName(month.month + 1),
      now: now,
    ),
  );
}

MapEntry<K, double>? _maxEntry<K>(Map<K, double> map) {
  MapEntry<K, double>? best;
  for (final e in map.entries) {
    if (best == null || e.value > best.value) best = e;
  }
  return best;
}

String _money(double v) {
  final rounded = v.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < rounded.length; i++) {
    if (i > 0 && (rounded.length - i) % 3 == 0) buffer.write('.');
    buffer.write(rounded[i]);
  }
  return '₺$buffer';
}

/// Öncelik: kullanılmayan abonelik > gelirden fazla harcama > en büyük
/// kategoriyi %10 azaltma > duygu > genel.
String _advice({
  required Iterable<Subscription> subscriptions,
  required String? topCategoryName,
  required double topCategoryAmount,
  required Mood? costliestMood,
  required double totalIncome,
  required double totalExpense,
  required String nextMonth,
  required DateTime now,
}) {
  final unused = subscriptions.where((s) => s.isActive && isPossiblyUnused(s, now)).toList()
    ..sort((a, b) => b.yearlyCost.compareTo(a.yearlyCost));
  if (unused.isNotEmpty) {
    final s = unused.first;
    return '$nextMonth başında ${s.name} aboneliğini iptal et: '
        'yılda ${_money(s.yearlyCost)} cebinde kalır.';
  }
  if (totalIncome > 0 && totalExpense > totalIncome) {
    return '$nextMonth\'ta gelirinden ${_money(totalExpense - totalIncome)} fazla harcamamak '
        'için her harcamadan önce Emek Saati\'ne bir bak.';
  }
  if (topCategoryName != null && topCategoryAmount > 0) {
    return '$nextMonth\'ta $topCategoryName harcamanı %10 azaltırsan '
        '${_money(topCategoryAmount * 0.10)} biriktirirsin.';
  }
  if (costliestMood != null) {
    return '${costliestMood.whileLabel} alışverişi ertele; $nextMonth\'ta bir gece beklemeyi dene.';
  }
  return '$nextMonth\'ta her gün en az bir kayıt girerek seriyi koru.';
}

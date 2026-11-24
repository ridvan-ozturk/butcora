/// FİNANSAL SAĞLIK SKORU (0-100), saf Dart.
///
/// Bileşenler ve ağırlıkları:
///  - Bütçeye uyum        %35  bu ayın bütçeleri ne kadar aşılmadı
///  - Birikim oranı       %30  son 30 günde (gelir - gider) / gelir, %20 = tam puan
///  - Abonelik yükü       %15  aylık abonelik / aylık gelir, ≤%5 tam, ≥%20 sıfır
///  - Kayıt düzenliliği   %20  son 14 günün kaçında kayıt girildi, 10 gün = tam
library;

import 'package:intl/intl.dart';

import '../../data/models/budget.dart';
import '../../data/models/subscription.dart';
import '../../data/models/transaction.dart';
import 'date_utils.dart';
import 'subscription_logic.dart';
import 'tr_suffix.dart';

enum HealthComponentKind { budget, savings, subscriptions, regularity }

class HealthComponent {
  const HealthComponent({
    required this.kind,
    required this.title,
    required this.weight,
    required this.value,
    required this.detail,
    required this.tip,
  });

  final HealthComponentKind kind;
  final String title;

  /// 0-1 arası ağırlık (toplamı 1).
  final double weight;

  /// 0-1 arası puan.
  final double value;

  /// Kullanıcıya gösterilen açıklama ("Gelirinin %18'ini biriktirdin").
  final String detail;

  /// Bu bileşen zayıfsa gösterilecek kişisel öneri.
  final String tip;

  /// Toplam skora katkısı (0-100 ölçeğinde).
  double get points => value * weight * 100;
}

class HealthScore {
  const HealthScore({required this.score, required this.components, required this.tips});

  final int score;
  final List<HealthComponent> components;

  /// En zayıf bileşenlerden 2-3 öneri.
  final List<String> tips;

  String get label => switch (score) {
        >= 80 => 'Çok iyi',
        >= 60 => 'İyi',
        >= 40 => 'Geliştirilebilir',
        _ => 'Riskli',
      };
}

const _weightBudget = 0.35;
const _weightSavings = 0.30;
const _weightSubscriptions = 0.15;
const _weightRegularity = 0.20;

const targetSavingsRate = 0.20;
const regularityWindowDays = 14;
const regularityFullDays = 10;

/// Puan kaybı eşitse önerilerin sırası (en somut öneriler önce).
const _tipPriority = [
  HealthComponentKind.budget,
  HealthComponentKind.subscriptions,
  HealthComponentKind.savings,
  HealthComponentKind.regularity,
];

String _pct(double ratio) => '%${_p(ratio)}';

int _p(double ratio) => (ratio * 100).round();

// Flutter'a bağımlı olmamak için formatters.dart yerine intl doğrudan.
final _money = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);

HealthScore computeHealthScore({
  required Iterable<Transaction> transactions,
  required Iterable<Budget> budgets,
  required Iterable<Subscription> subscriptions,
  required Map<String, String> categoryNames,
  required DateTime now,
}) {
  final components = [
    _budgetComponent(transactions, budgets, categoryNames, now),
    _savingsComponent(transactions, now),
    _subscriptionComponent(transactions, subscriptions, now),
    _regularityComponent(transactions, now),
  ];

  final total = components.fold(0.0, (sum, c) => sum + c.points);

  // Öneriler: en çok puan kaybedilen 3 bileşenin önerisi. Eşitlikte
  // [_tipPriority] sırası kullanılır (List.sort kararlı değil).
  final sorted = [...components]..sort((a, b) {
      final lost = ((1 - b.value) * b.weight).compareTo((1 - a.value) * a.weight);
      if (lost != 0) return lost;
      return _tipPriority.indexOf(a.kind).compareTo(_tipPriority.indexOf(b.kind));
    });
  final tips = sorted.take(3).map((c) => c.tip).toList();

  return HealthScore(
    score: total.round().clamp(0, 100),
    components: components,
    tips: tips,
  );
}

HealthComponent _budgetComponent(
  Iterable<Transaction> transactions,
  Iterable<Budget> budgets,
  Map<String, String> categoryNames,
  DateTime now,
) {
  final current = budgets.where((b) => b.isFor(now)).toList();
  if (current.isEmpty) {
    return const HealthComponent(
      kind: HealthComponentKind.budget,
      title: 'Bütçeye uyum',
      weight: _weightBudget,
      value: 0.5,
      detail: 'Bu ay için bütçe yok.',
      tip: 'Bu ay için birkaç kategoriye bütçe koy; harcamalarını kontrol etmek kolaylaşır.',
    );
  }

  final spent = <String, double>{};
  for (final t in transactions) {
    if (!t.isExpense || t.date.year != now.year || t.date.month != now.month) continue;
    spent[t.categoryId] = (spent[t.categoryId] ?? 0) + t.amount;
  }

  // Her bütçe için: aşılmadıysa 1; aşıldıysa aşım oranının iki katı kadar
  // düşer (%20 aşım -> 0,6; %50 ve üzeri aşım -> 0).
  var sum = 0.0;
  String? worstName;
  var worstRatio = 0.0;
  var overCount = 0;
  for (final b in current) {
    final s = spent[b.categoryId] ?? 0;
    final ratio = b.limit <= 0 ? 0.0 : s / b.limit;
    sum += ratio <= 1 ? 1 : (1 - (ratio - 1) * 2).clamp(0.0, 1.0);
    if (ratio > 1) overCount++;
    if (ratio > worstRatio) {
      worstRatio = ratio;
      worstName = categoryNames[b.categoryId];
    }
  }
  final value = sum / current.length;

  final String tip;
  if (worstRatio > 1) {
    tip = '${worstName ?? 'Bir kategori'} bütçeni ${_pct(worstRatio - 1)} aştın; '
        'ay bitene kadar bu kategoride harcamayı durdurmayı dene.';
  } else if (worstRatio >= 0.8) {
    tip = '${worstName ?? 'Bir kategori'} bütçenin ${percentAccusative(_p(worstRatio))} kullandın; '
        'kalan günlerde dikkatli ol.';
  } else {
    tip = 'Bütçelerine uyuyorsun; bir sonraki ay limitleri biraz düşürmeyi deneyebilirsin.';
  }

  return HealthComponent(
    kind: HealthComponentKind.budget,
    title: 'Bütçeye uyum',
    weight: _weightBudget,
    value: value,
    detail: overCount == 0
        ? '${current.length} bütçenin hiçbiri aşılmadı.'
        : '${current.length} bütçeden $overCount tanesi aşıldı.',
    tip: tip,
  );
}

({double income, double expense}) _last30Days(Iterable<Transaction> transactions, DateTime now) {
  final from = now.subtract(const Duration(days: 30));
  var income = 0.0;
  var expense = 0.0;
  for (final t in transactions) {
    if (t.date.isBefore(from) || t.date.isAfter(now)) continue;
    if (t.isExpense) {
      expense += t.amount;
    } else {
      income += t.amount;
    }
  }
  return (income: income, expense: expense);
}

HealthComponent _savingsComponent(Iterable<Transaction> transactions, DateTime now) {
  final totals = _last30Days(transactions, now);
  final rate = totals.income <= 0 ? -1.0 : (totals.income - totals.expense) / totals.income;
  final value = (rate / targetSavingsRate).clamp(0.0, 1.0);

  return HealthComponent(
    kind: HealthComponentKind.savings,
    title: 'Birikim oranı',
    weight: _weightSavings,
    value: value,
    detail: totals.income <= 0
        ? 'Son 30 günde gelir kaydı yok.'
        : rate < 0
            ? 'Son 30 günde gelirinden ${_pct(-rate)} fazla harcadın.'
            : 'Son 30 günde gelirinin ${percentAccusative(_p(rate))} biriktirdin.',
    tip: totals.income <= 0
        ? 'Gelirlerini de kaydet; birikim oranını ancak böyle hesaplayabiliriz.'
        : rate < targetSavingsRate
            ? 'Hedef, gelirin en az %20\'sini biriktirmek. Maaş gelir gelmez bir kısmını '
                'Kumbara\'ya ayırmayı dene.'
            : 'Gelirinin ${percentAccusative(_p(rate))} biriktiriyorsun, çok iyi! Fazlasını '
                'Kumbara\'daki bir hedefe aktararak paranı bir amaca bağla.',
  );
}

HealthComponent _subscriptionComponent(
  Iterable<Transaction> transactions,
  Iterable<Subscription> subscriptions,
  DateTime now,
) {
  final monthlySubs = monthlySubscriptionTotal(subscriptions);
  final income = _last30Days(transactions, now).income;
  final ratio = income <= 0 ? (monthlySubs > 0 ? 1.0 : 0.0) : monthlySubs / income;
  // ≤%5 tam puan, ≥%20 sıfır, arası doğrusal.
  final value = (1 - (ratio - 0.05) / 0.15).clamp(0.0, 1.0);

  final unused = subscriptions.where((s) => s.isActive && isPossiblyUnused(s, now)).toList()
    ..sort((a, b) => b.yearlyCost.compareTo(a.yearlyCost));

  return HealthComponent(
    kind: HealthComponentKind.subscriptions,
    title: 'Abonelik yükü',
    weight: _weightSubscriptions,
    value: value,
    detail: income <= 0
        ? 'Gelir kaydı olmadan oran hesaplanamadı.'
        : 'Abonelikler aylık gelirinin ${percentPossessive(_p(ratio))}.',
    tip: unused.isNotEmpty
        ? '${unused.first.name} uzun süredir kullanılmıyor olabilir; iptal edersen '
            'yılda ${_money.format(unused.first.yearlyCost)} tasarruf edersin.'
        : 'Aboneliklerini yılda bir gözden geçir; kullanmadığını hemen iptal et.',
  );
}

HealthComponent _regularityComponent(Iterable<Transaction> transactions, DateTime now) {
  final today = dateOnly(now);
  final days = <DateTime>{};
  for (final t in transactions) {
    final d = dateOnly(t.date);
    final diff = daysBetween(d, today);
    if (diff >= 0 && diff < regularityWindowDays) days.add(d);
  }
  final value = (days.length / regularityFullDays).clamp(0.0, 1.0);

  return HealthComponent(
    kind: HealthComponentKind.regularity,
    title: 'Kayıt düzenliliği',
    weight: _weightRegularity,
    value: value,
    detail: 'Son $regularityWindowDays günün ${days.length} gününde kayıt girdin.',
    tip: 'Her akşam 1 dakikanı ayırıp günün harcamalarını gir; düzenli kayıt, '
        'doğru tahminin temeli.',
  );
}

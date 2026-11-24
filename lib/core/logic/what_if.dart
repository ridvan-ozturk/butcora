/// "YA OLSAYDI?" SİMÜLATÖRÜ (saf Dart). Veriyi değiştirmez; kopyası
/// üzerinde senaryo hesaplar.
library;

import '../../data/models/budget.dart';
import '../../data/models/savings_goal.dart';
import '../../data/models/subscription.dart';
import '../../data/models/transaction.dart';
import 'date_utils.dart';
import 'health_score.dart';
import 'labor_time.dart';

/// Kategori harcama temelinin hesaplandığı dönem.
const baselineDays = 30;

/// Son 30 günün kategori bazında gideri. Abonelik kategorileri hariç
/// (onlar abonelik anahtarlarıyla simüle edilir, iki kez sayılmasın).
Map<String, double> categoryBaselines(
  Iterable<Transaction> transactions,
  Iterable<Subscription> subscriptions,
  DateTime now,
) {
  final excluded = {for (final s in subscriptions) s.categoryId};
  final from = now.subtract(const Duration(days: baselineDays));
  final result = <String, double>{};
  for (final t in transactions) {
    if (!t.isExpense || t.date.isBefore(from) || t.date.isAfter(now)) continue;
    if (excluded.contains(t.categoryId)) continue;
    result[t.categoryId] = (result[t.categoryId] ?? 0) + t.amount;
  }
  return result;
}

/// "Ya Olsaydı?" → "Gelecekteki Sen" geçişinde taşınan senaryo.
class WhatIfScenario {
  const WhatIfScenario({required this.monthlySaving, required this.cancelledSubscriptionIds});

  final double monthlySaving;
  final Set<String> cancelledSubscriptionIds;
}

class GoalImpact {
  const GoalImpact({
    required this.goal,
    required this.daysBefore,
    required this.daysAfter,
  });

  final SavingsGoal goal;

  /// Mevcut planla hedefe kalan gün (tarih yoksa null).
  final int? daysBefore;

  /// Tasarrufun tamamı bu hedefe ayrılırsa kalan gün (tasarruf yoksa null).
  final int? daysAfter;

  /// Kaç gün erken ulaşılır (hesaplanamıyorsa null).
  int? get daysEarlier =>
      daysBefore == null || daysAfter == null ? null : (daysBefore! - daysAfter!).clamp(0, daysBefore!);
}

class WhatIfResult {
  const WhatIfResult({
    required this.monthlySaving,
    required this.subscriptionSaving,
    required this.categorySaving,
    required this.yearlyLabor,
    required this.scoreBefore,
    required this.scoreAfter,
    required this.goals,
  });

  final double monthlySaving;
  final double subscriptionSaving;
  final double categorySaving;
  double get yearlySaving => monthlySaving * 12;

  /// Yıllık tasarrufun emek karşılığı (ücret yoksa null).
  final Duration? yearlyLabor;

  final int scoreBefore;
  final int scoreAfter;
  final List<GoalImpact> goals;

  bool get hasChange => monthlySaving > 0;
}

/// Bir işlem bu aboneliğin ödemesi mi? Aynı kategori ve notunda abonelik adı.
bool isSubscriptionPayment(Transaction t, Subscription s) =>
    t.isExpense && t.categoryId == s.categoryId && (t.note ?? '').contains(s.name);

WhatIfResult simulateWhatIf({
  required List<Transaction> transactions,
  required List<Budget> budgets,
  required List<Subscription> subscriptions,
  required List<SavingsGoal> goals,
  required Map<String, String> categoryNames,
  required double? hourlyWage,
  required Set<String> disabledSubscriptionIds,
  required Map<String, double> categoryCuts,
  required DateTime now,
}) {
  final disabled = subscriptions
      .where((s) => s.isActive && disabledSubscriptionIds.contains(s.id))
      .toList();
  final subscriptionSaving = disabled.fold(0.0, (sum, s) => sum + s.monthlyCost);

  final baselines = categoryBaselines(transactions, subscriptions, now);
  var categorySaving = 0.0;
  categoryCuts.forEach((id, cut) {
    categorySaving += (baselines[id] ?? 0) * cut.clamp(0.0, 1.0);
  });
  final monthlySaving = subscriptionSaving + categorySaving;

  // Skor: aynı veri, senaryo uygulanmış kopya ile yeniden hesaplanır.
  final before = computeHealthScore(
    transactions: transactions,
    budgets: budgets,
    subscriptions: subscriptions,
    categoryNames: categoryNames,
    now: now,
  );
  final simulatedTransactions = <Transaction>[];
  for (final t in transactions) {
    if (disabled.any((s) => isSubscriptionPayment(t, s))) continue;
    final cut = t.isExpense ? (categoryCuts[t.categoryId] ?? 0).clamp(0.0, 1.0) : 0.0;
    simulatedTransactions.add(cut == 0
        ? t
        : Transaction(
            id: t.id,
            amount: t.amount * (1 - cut),
            type: t.type,
            categoryId: t.categoryId,
            accountId: t.accountId,
            date: t.date,
            note: t.note,
            mood: t.mood,
            regret: t.regret,
          ));
  }
  final after = computeHealthScore(
    transactions: simulatedTransactions,
    budgets: budgets,
    subscriptions: [
      for (final s in subscriptions)
        disabledSubscriptionIds.contains(s.id) ? s.copyWith(isActive: false) : s,
    ],
    categoryNames: categoryNames,
    now: now,
  );

  // Kumbara: tasarruf günlük ayırmaya eklenirse kaç günde biter?
  final extraDaily = monthlySaving / 30;
  final impacts = <GoalImpact>[];
  for (final g in goals.where((g) => !g.isCompleted)) {
    final remaining = g.targetAmount - g.savedAmount;
    final deadline = g.deadline;
    final daysLeft = deadline == null ? null : daysBetween(now, deadline);
    int? daysAfter;
    if (daysLeft != null && daysLeft > 0) {
      // Mevcut plan: hedefe tam tarihinde ulaşacak hızda biriktirmek.
      final pace = remaining / daysLeft;
      daysAfter = (remaining / (pace + extraDaily)).ceil();
    } else if (extraDaily > 0) {
      daysAfter = (remaining / extraDaily).ceil();
    }
    impacts.add(GoalImpact(
      goal: g,
      daysBefore: daysLeft != null && daysLeft > 0 ? daysLeft : null,
      daysAfter: extraDaily > 0 || daysLeft != null ? daysAfter : null,
    ));
  }

  return WhatIfResult(
    monthlySaving: monthlySaving,
    subscriptionSaving: subscriptionSaving,
    categorySaving: categorySaving,
    yearlyLabor: laborTimeFor(monthlySaving * 12, hourlyWage),
    scoreBefore: before.score,
    scoreAfter: after.score,
    goals: impacts,
  );
}

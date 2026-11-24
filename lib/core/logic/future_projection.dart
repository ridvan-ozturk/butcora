/// GELECEKTEKİ SEN (saf Dart): son 90 günün aylık ortalamalarıyla 1, 5 ve
/// 10 yıllık projeksiyon. Enflasyon/faiz hesaba katılmaz (bugünün parasıyla).
library;

import '../../data/models/savings_goal.dart';
import '../../data/models/subscription.dart';
import '../../data/models/transaction.dart';
import 'subscription_logic.dart';

const projectionYears = [1, 5, 10];
const averagingDays = 90;

class MonthlyAverages {
  const MonthlyAverages({required this.income, required this.expense});

  final double income;
  final double expense;
  double get net => income - expense;
}

/// Son [averagingDays] günün 30 günlük ortalaması.
MonthlyAverages monthlyAverages(Iterable<Transaction> transactions, DateTime now) {
  final from = now.subtract(const Duration(days: averagingDays));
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
  const factor = 30 / averagingDays;
  return MonthlyAverages(income: income * factor, expense: expense * factor);
}

class GoalEta {
  const GoalEta({required this.goal, required this.reachedAt});

  final SavingsGoal goal;

  /// null: bu gidişle ulaşılamıyor.
  final DateTime? reachedAt;
}

class YearProjection {
  const YearProjection({
    required this.years,
    required this.savings,
    required this.subscriptionCost,
    required this.goalsReached,
  });

  final int years;

  /// Bugünkü bakiye + birikimler.
  final double savings;

  /// Bu süre boyunca aboneliklere ödenecek toplam.
  final double subscriptionCost;

  /// Bu süre içinde tamamlanan hedef sayısı.
  final int goalsReached;
}

class FutureProjection {
  const FutureProjection({
    required this.averages,
    required this.monthlySaving,
    required this.startBalance,
    required this.years,
    required this.goals,
  });

  final MonthlyAverages averages;

  /// Aylık birikim (ortalama net + simülatörden gelen ek tasarruf).
  final double monthlySaving;
  final double startBalance;
  final List<YearProjection> years;
  final List<GoalEta> goals;

  bool get isSaving => monthlySaving > 0;
}

/// [a]'ya [months] ay ekler (gün ay sonuna sıkıştırılır).
DateTime _addMonths(DateTime a, int months) {
  final target = DateTime(a.year, a.month + months);
  final lastDay = DateTime(target.year, target.month + 1, 0).day;
  return DateTime(target.year, target.month, a.day > lastDay ? lastDay : a.day);
}

FutureProjection projectFuture({
  required Iterable<Transaction> transactions,
  required Iterable<Subscription> subscriptions,
  required Iterable<SavingsGoal> goals,
  required double startBalance,
  required DateTime now,
  double extraMonthlySaving = 0,
  Set<String> cancelledSubscriptionIds = const {},
}) {
  final avg = monthlyAverages(transactions, now);
  final monthly = avg.net + extraMonthlySaving;
  // Senaryoda kapatılan abonelikler maliyete dahil edilmez.
  final subsMonthly = monthlySubscriptionTotal(
    subscriptions.where((s) => !cancelledSubscriptionIds.contains(s.id)),
  );

  // Hedefler sırayla doldurulur: tarihi yakın olan önce, tarihsizler sona.
  final open = goals.where((g) => !g.isCompleted).toList()
    ..sort((a, b) {
      final da = a.deadline, db = b.deadline;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });
  final etas = <GoalEta>[];
  var cumulativeNeed = 0.0;
  for (final g in open) {
    cumulativeNeed += g.targetAmount - g.savedAmount;
    if (monthly <= 0) {
      etas.add(GoalEta(goal: g, reachedAt: null));
    } else {
      final months = (cumulativeNeed / monthly).ceil();
      etas.add(GoalEta(goal: g, reachedAt: _addMonths(now, months)));
    }
  }

  final years = [
    for (final y in projectionYears)
      YearProjection(
        years: y,
        savings: startBalance + monthly * 12 * y,
        subscriptionCost: subsMonthly * 12 * y,
        goalsReached: etas
            .where((e) => e.reachedAt != null && !e.reachedAt!.isAfter(_addMonths(now, 12 * y)))
            .length,
      ),
  ];

  return FutureProjection(
    averages: avg,
    monthlySaving: monthly,
    startBalance: startBalance,
    years: years,
    goals: etas,
  );
}

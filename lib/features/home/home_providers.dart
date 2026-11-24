import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logic/health_score.dart';
import '../../core/logic/month_end_forecast.dart';
import '../../core/logic/monthly_wrap.dart';
import '../../core/logic/streak.dart';
import '../../data/calculations.dart';
import '../../data/providers.dart';

typedef MonthSummary = ({double income, double expense});

/// Bu ayın toplam geliri ve gideri.
final currentMonthSummaryProvider = Provider<MonthSummary>((ref) {
  return monthTotals(ref.watch(transactionsProvider), DateTime.now());
});

/// Finansal sağlık skoru.
final healthScoreProvider = Provider<HealthScore>((ref) {
  return computeHealthScore(
    transactions: ref.watch(transactionsProvider),
    budgets: ref.watch(budgetsProvider),
    subscriptions: ref.watch(subscriptionsProvider),
    categoryNames: {
      for (final c in ref.watch(categoriesProvider)) c.id: c.name,
    },
    now: DateTime.now(),
  );
});

/// Bu ayın özeti (Wrapped).
final monthlyWrapProvider = Provider<MonthlyWrap>((ref) {
  final now = DateTime.now();
  return computeMonthlyWrap(
    transactions: ref.watch(transactionsProvider),
    subscriptions: ref.watch(subscriptionsProvider),
    categoryNames: {for (final c in ref.watch(categoriesProvider)) c.id: c.name},
    hourlyWage: ref.watch(settingsProvider).hourlyWage,
    healthScore: ref.watch(healthScoreProvider).score,
    month: DateTime(now.year, now.month),
    now: now,
  );
});

/// Kaç gün üst üste kayıt girildi.
final recordStreakProvider = Provider<int>((ref) {
  return recordStreak(ref.watch(transactionsProvider), DateTime.now());
});

/// Ay sonu tahmini (işlemler değişince yeniden hesaplanır).
final monthEndForecastProvider = Provider<MonthEndForecast>((ref) {
  return forecastMonthEnd(ref.watch(transactionsProvider), DateTime.now());
});

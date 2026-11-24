import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logic/month_end_forecast.dart';
import '../../data/calculations.dart';
import '../../data/providers.dart';

typedef MonthSummary = ({double income, double expense});

/// Bu ayın toplam geliri ve gideri.
final currentMonthSummaryProvider = Provider<MonthSummary>((ref) {
  return monthTotals(ref.watch(transactionsProvider), DateTime.now());
});

/// Ay sonu tahmini (işlemler değişince yeniden hesaplanır).
final monthEndForecastProvider = Provider<MonthEndForecast>((ref) {
  return forecastMonthEnd(ref.watch(transactionsProvider), DateTime.now());
});

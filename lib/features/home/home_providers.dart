import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

typedef MonthSummary = ({double income, double expense});

/// Bu ayın toplam geliri ve gideri.
final currentMonthSummaryProvider = Provider<MonthSummary>((ref) {
  final now = DateTime.now();
  var income = 0.0;
  var expense = 0.0;
  for (final t in ref.watch(transactionsProvider)) {
    if (t.date.year != now.year || t.date.month != now.month) continue;
    if (t.isExpense) {
      expense += t.amount;
    } else {
      income += t.amount;
    }
  }
  return (income: income, expense: expense);
});

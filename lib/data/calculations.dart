import 'models/transaction.dart';

bool isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

/// Ayın ilk günü (ay seçicilerde kullanılan değer).
DateTime monthStart(DateTime date) => DateTime(date.year, date.month);

/// Seçilen aydaki giderlerin kategori id'sine göre toplamı.
Map<String, double> expensesByCategory(
  Iterable<Transaction> transactions,
  DateTime month,
) {
  final result = <String, double>{};
  for (final t in transactions) {
    if (!t.isExpense || !isSameMonth(t.date, month)) continue;
    result[t.categoryId] = (result[t.categoryId] ?? 0) + t.amount;
  }
  return result;
}

/// Seçilen ayın toplam geliri ve gideri.
({double income, double expense}) monthTotals(
  Iterable<Transaction> transactions,
  DateTime month,
) {
  var income = 0.0;
  var expense = 0.0;
  for (final t in transactions) {
    if (!isSameMonth(t.date, month)) continue;
    if (t.isExpense) {
      expense += t.amount;
    } else {
      income += t.amount;
    }
  }
  return (income: income, expense: expense);
}

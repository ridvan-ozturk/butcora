import 'enums.dart';

class Transaction {
  const Transaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.accountId,
    required this.date,
    this.note,
    this.mood,
  });

  final String id;

  /// Her zaman pozitif; yönü [type] belirler.
  final double amount;
  final TransactionType type;
  final String categoryId;
  final String accountId;
  final DateTime date;
  final String? note;

  /// Duygu Etiketi (opsiyonel).
  final Mood? mood;

  bool get isExpense => type == TransactionType.expense;

  /// Bakiyeye etkisi: gelir +, gider -.
  double get signedAmount => isExpense ? -amount : amount;
}

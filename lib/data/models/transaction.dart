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
    this.regret,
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

  /// Pişmanlık testinin cevabı (henüz sorulmadı/cevaplanmadıysa null).
  final RegretAnswer? regret;

  Transaction copyWith({RegretAnswer? regret}) => Transaction(
        id: id,
        amount: amount,
        type: type,
        categoryId: categoryId,
        accountId: accountId,
        date: date,
        note: note,
        mood: mood,
        regret: regret ?? this.regret,
      );

  bool get isExpense => type == TransactionType.expense;

  /// Bakiyeye etkisi: gelir +, gider -.
  double get signedAmount => isExpense ? -amount : amount;
}

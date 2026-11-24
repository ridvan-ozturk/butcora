import 'package:butcora/data/models/enums.dart';
import 'package:butcora/data/models/subscription.dart';
import 'package:butcora/data/models/transaction.dart';

var _counter = 0;

/// Test için kısa işlem oluşturucu.
Transaction expense(
  double amount,
  DateTime date, {
  String categoryId = 'c1',
  Mood? mood,
  String? note,
}) =>
    Transaction(
      id: 't${_counter++}',
      amount: amount,
      type: TransactionType.expense,
      categoryId: categoryId,
      accountId: 'a1',
      date: date,
      mood: mood,
      note: note,
    );

Transaction income(double amount, DateTime date, {Mood? mood}) => Transaction(
      id: 't${_counter++}',
      amount: amount,
      type: TransactionType.income,
      categoryId: 'salary',
      accountId: 'a1',
      date: date,
      mood: mood,
    );

Subscription subscription({
  String id = 's1',
  double amount = 100,
  BillingCycle cycle = BillingCycle.monthly,
  required DateTime next,
  DateTime? lastUsed,
  bool active = true,
}) =>
    Subscription(
      id: id,
      name: 'Abonelik $id',
      amount: amount,
      billingCycle: cycle,
      nextPaymentDate: next,
      categoryId: 'subs',
      accountId: 'card',
      iconKey: 'tv',
      colorValue: 0,
      lastUsedConfirmedAt: lastUsed,
      isActive: active,
    );

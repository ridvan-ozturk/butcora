/// ABONELİK RADARI hesapları (saf Dart).
library;

import '../../data/models/enums.dart';
import '../../data/models/subscription.dart';
import '../../data/models/transaction.dart';
import 'date_utils.dart';

/// Bu kadar gün "Kullanıyorum" onayı yoksa abonelik şüpheli sayılır.
const unusedThresholdDays = 30;

Iterable<Subscription> _active(Iterable<Subscription> subs) =>
    subs.where((s) => s.isActive);

/// Aktif aboneliklerin aylık toplamı (yıllıklar 12'ye bölünür).
double monthlySubscriptionTotal(Iterable<Subscription> subs) =>
    _active(subs).fold(0.0, (sum, s) => sum + s.monthlyCost);

/// "Yılda ₺X ödüyorsun" projeksiyonu.
double yearlySubscriptionTotal(Iterable<Subscription> subs) =>
    _active(subs).fold(0.0, (sum, s) => sum + s.yearlyCost);

/// 30 gündür kullanım onayı yoksa (veya hiç onaylanmadıysa) true.
bool isPossiblyUnused(Subscription s, DateTime now) {
  final confirmed = s.lastUsedConfirmedAt;
  if (confirmed == null) return true;
  return daysBetween(confirmed, now) >= unusedThresholdDays;
}

/// Bir sonraki ödeme tarihi.
DateTime nextBillingAfter(DateTime date, BillingCycle cycle) =>
    addMonths(date, cycle == BillingCycle.yearly ? 12 : 1);

/// Yenileme bildirimi zamanı: ödemeden 1 gün önce saat 10:00.
DateTime reminderTimeFor(Subscription s) {
  final dayBefore = dateOnly(s.nextPaymentDate).subtract(const Duration(days: 1));
  return DateTime(dayBefore.year, dayBefore.month, dayBefore.day, 10);
}

class RenewalResult {
  const RenewalResult({required this.subscriptions, required this.transactions});

  /// Tarihi ileri alınan abonelikler (yalnızca değişenler).
  final List<Subscription> subscriptions;

  /// Oluşturulan gider işlemleri.
  final List<Transaction> transactions;

  bool get isEmpty => transactions.isEmpty;
}

/// Ödeme günü gelmiş/geçmiş her aktif abonelik için gider işlemi oluşturur
/// ve ödeme tarihini ileri alır. Uygulama birkaç dönem açılmadıysa kaçırılan
/// her dönem için ayrı işlem oluşur.
RenewalResult processRenewals(
  Iterable<Subscription> subs,
  DateTime now, {
  required String Function() newId,
}) {
  final today = dateOnly(now);
  final updated = <Subscription>[];
  final transactions = <Transaction>[];

  for (final s in _active(subs)) {
    var due = s.nextPaymentDate;
    if (dateOnly(due).isAfter(today)) continue;

    while (!dateOnly(due).isAfter(today)) {
      transactions.add(Transaction(
        id: newId(),
        amount: s.amount,
        type: TransactionType.expense,
        categoryId: s.categoryId,
        accountId: s.accountId,
        date: due,
        note: '${s.name} (otomatik yenileme)',
      ));
      due = nextBillingAfter(due, s.billingCycle);
    }
    updated.add(s.copyWith(nextPaymentDate: due));
  }

  return RenewalResult(subscriptions: updated, transactions: transactions);
}

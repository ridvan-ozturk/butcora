/// SOĞUMA ODASI hesapları (saf Dart).
library;

import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';
import '../../data/models/wish_item.dart';

const coolingOptions = [24, 48, 72];

/// Kalan süre; süre dolduysa Duration.zero.
Duration remainingCooling(WishItem wish, DateTime now) {
  final left = wish.readyAt.difference(now);
  return left.isNegative ? Duration.zero : left;
}

/// Soğuma süresi doldu, karar bekleniyor.
bool isReadyToDecide(WishItem wish, DateTime now) =>
    wish.status == WishStatus.cooling && !now.isBefore(wish.readyAt);

/// Geçen sürenin oranı (0-1), ilerleme halkası için.
double coolingProgress(WishItem wish, DateTime now) {
  final total = wish.coolingHours * 60;
  if (total <= 0) return 1;
  final passed = now.difference(wish.createdAt).inMinutes;
  return (passed / total).clamp(0.0, 1.0);
}

/// "23 sa 14 dk", "45 dk", "Süre doldu"
String formatRemaining(Duration d) {
  if (d <= Duration.zero) return 'Süre doldu';
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return '${m == 0 ? 1 : m} dk';
  return m == 0 ? '$h sa' : '$h sa $m dk';
}

/// "Vazgeçtim" denen isteklerin toplamı.
double totalRescued(Iterable<WishItem> wishes) => wishes
    .where((w) => w.status == WishStatus.skipped)
    .fold(0.0, (sum, w) => sum + w.amount);

/// Hâlâ soğuyan (karar verilmemiş) istekler, en yakın biten önce.
List<WishItem> activeWishes(Iterable<WishItem> wishes) =>
    wishes.where((w) => w.status == WishStatus.cooling).toList()
      ..sort((a, b) => a.readyAt.compareTo(b.readyAt));

/// "Aldım" denince oluşacak gider işlemi.
Transaction purchaseTransaction(
  WishItem wish, {
  required String id,
  required String accountId,
  required DateTime now,
}) =>
    Transaction(
      id: id,
      amount: wish.amount,
      type: TransactionType.expense,
      categoryId: wish.categoryId,
      accountId: accountId,
      date: now,
      note: '${wish.name} (Soğuma Odası)',
    );

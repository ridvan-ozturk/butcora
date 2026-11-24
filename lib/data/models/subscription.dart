import 'enums.dart';

class Subscription {
  const Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.billingCycle,
    required this.nextPaymentDate,
    required this.categoryId,
    required this.accountId,
    required this.iconKey,
    required this.colorValue,
    this.lastUsedConfirmedAt,
    this.isActive = true,
  });

  final String id;
  final String name;
  final double amount;
  final BillingCycle billingCycle;
  final DateTime nextPaymentDate;
  final String categoryId;
  final String accountId;
  final String iconKey;
  final int colorValue;

  /// Abonelik Radarı: kullanıcının "hâlâ kullanıyorum" dediği son tarih.
  /// Uzun süre onaylanmayan abonelikler "unutulmuş olabilir" diye işaretlenir.
  final DateTime? lastUsedConfirmedAt;
  final bool isActive;

  /// Aylık maliyet (yıllık abonelikler 12'ye bölünür).
  double get monthlyCost =>
      billingCycle == BillingCycle.yearly ? amount / 12 : amount;
}

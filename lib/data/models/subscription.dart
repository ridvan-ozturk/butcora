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

  /// Yıllık maliyet.
  double get yearlyCost =>
      billingCycle == BillingCycle.yearly ? amount : amount * 12;

  Subscription copyWith({
    String? name,
    double? amount,
    BillingCycle? billingCycle,
    DateTime? nextPaymentDate,
    String? categoryId,
    String? accountId,
    String? iconKey,
    int? colorValue,
    DateTime? lastUsedConfirmedAt,
    bool? isActive,
  }) {
    return Subscription(
      id: id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      billingCycle: billingCycle ?? this.billingCycle,
      nextPaymentDate: nextPaymentDate ?? this.nextPaymentDate,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      lastUsedConfirmedAt: lastUsedConfirmedAt ?? this.lastUsedConfirmedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

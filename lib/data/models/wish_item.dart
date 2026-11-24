/// SOĞUMA ODASI: almadan önce bekletilen istek.
enum WishStatus { cooling, bought, skipped }

class WishItem {
  const WishItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.categoryId,
    required this.createdAt,
    required this.coolingHours,
    this.status = WishStatus.cooling,
    this.decidedAt,
    this.rescuedToGoalId,
  });

  final String id;
  final String name;
  final double amount;
  final String categoryId;
  final DateTime createdAt;

  /// 24, 48 veya 72.
  final int coolingHours;
  final WishStatus status;
  final DateTime? decidedAt;

  /// "Vazgeçtim" denip para bir kumbara hedefine aktarıldıysa o hedef.
  final String? rescuedToGoalId;

  DateTime get readyAt => createdAt.add(Duration(hours: coolingHours));

  WishItem copyWith({
    WishStatus? status,
    DateTime? decidedAt,
    String? rescuedToGoalId,
  }) {
    return WishItem(
      id: id,
      name: name,
      amount: amount,
      categoryId: categoryId,
      createdAt: createdAt,
      coolingHours: coolingHours,
      status: status ?? this.status,
      decidedAt: decidedAt ?? this.decidedAt,
      rescuedToGoalId: rescuedToGoalId ?? this.rescuedToGoalId,
    );
  }
}

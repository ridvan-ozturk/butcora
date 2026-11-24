class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
    required this.iconKey,
    required this.colorValue,
    required this.createdAt,
    this.deadline,
    this.emoji,
  });

  final String id;
  final String name;
  final double targetAmount;
  final double savedAmount;
  final String iconKey;
  final int colorValue;
  final DateTime createdAt;
  final DateTime? deadline;

  /// Kumbara görseli. Eski kayıtlarda yok (null), arayüz varsayılan gösterir.
  final String? emoji;

  double get progress =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0, 1);

  bool get isCompleted => savedAmount >= targetAmount;

  SavingsGoal copyWith({
    String? name,
    double? targetAmount,
    double? savedAmount,
    DateTime? deadline,
    String? emoji,
    int? colorValue,
  }) {
    return SavingsGoal(
      id: id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      iconKey: iconKey,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt,
      deadline: deadline ?? this.deadline,
      emoji: emoji ?? this.emoji,
    );
  }
}

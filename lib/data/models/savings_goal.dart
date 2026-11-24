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
  });

  final String id;
  final String name;
  final double targetAmount;
  final double savedAmount;
  final String iconKey;
  final int colorValue;
  final DateTime createdAt;
  final DateTime? deadline;

  double get progress =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0, 1);
}

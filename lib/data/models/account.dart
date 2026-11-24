import 'enums.dart';

class Account {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.iconKey,
    required this.colorValue,
  });

  final String id;
  final String name;
  final AccountType type;

  /// Hesap açılırken girilen bakiye. Güncel bakiye = initialBalance + işlemler.
  final double initialBalance;
  final String iconKey;
  final int colorValue;
}

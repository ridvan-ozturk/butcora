import 'enums.dart';

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorValue,
  });

  final String id;
  final String name;

  /// Kategori gelir mi gider mi için kullanılıyor.
  final TransactionType type;
  final String iconKey;
  final int colorValue;
}

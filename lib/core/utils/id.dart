import 'dart:math';

final _random = Random();

/// Kayıtlar için kısa, benzersiz bir id.
String newId() {
  final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final suffix = _random.nextInt(1 << 20).toRadixString(36);
  return '$time$suffix';
}

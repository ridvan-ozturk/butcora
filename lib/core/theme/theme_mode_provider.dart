import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

/// Seçili tema; ayarlarda (Hive) saklanır, uygulama kapanınca kaybolmaz.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final index = ref.watch(settingsProvider).themeModeIndex;
  return ThemeMode.values[index.clamp(0, ThemeMode.values.length - 1)];
});

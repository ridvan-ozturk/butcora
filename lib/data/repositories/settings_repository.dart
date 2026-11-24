import 'package:hive_ce/hive_ce.dart';

import '../models/user_settings.dart';

/// Ayarlar tek bir kayıt olarak saklanır.
class SettingsRepository {
  SettingsRepository(this.box);

  static const _key = 'settings';

  final Box<UserSettings> box;

  UserSettings get() => box.get(_key) ?? const UserSettings();

  Future<void> save(UserSettings settings) => box.put(_key, settings);
}

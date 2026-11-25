import 'dart:io';

import 'package:butcora/data/local_database.dart';
import 'package:butcora/data/models/user_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('clearAllData: veriler silinir, kategoriler + tek Nakit hesap kalır, ayarlar korunur', () async {
    final dir = await Directory.systemTemp.createTemp('butcora_clear');
    final db = await LocalDatabase.open(path: dir.path);
    await db.settings.save(const UserSettings(
      hourlyWage: 300,
      themeModeIndex: 2,
      onboardingDone: true,
      regretThreshold: 1000,
    ));
    await db.seedDemo();
    expect(db.transactions.getAll(), isNotEmpty);

    await db.clearAllData();

    expect(db.transactions.getAll(), isEmpty);
    expect(db.budgets.getAll(), isEmpty);
    expect(db.subscriptions.getAll(), isEmpty);
    expect(db.goals.getAll(), isEmpty);
    expect(db.wishes.getAll(), isEmpty);
    expect(db.categories.getAll().length, greaterThanOrEqualTo(10));
    final accounts = db.accounts.getAll();
    expect(accounts, hasLength(1));
    expect(accounts.single.name, 'Nakit');
    expect(accounts.single.initialBalance, 0);

    final s = db.settings.get();
    expect(s.hourlyWage, 300);
    expect(s.themeModeIndex, 2);
    expect(s.regretThreshold, 1000);
    expect(s.onboardingDone, isTrue);
    expect(s.hasSeeded, isTrue);

    // Demo verisi kendiliğinden geri gelmez.
    await db.seedDemo();
    expect(db.transactions.getAll(), isEmpty);
  });
}

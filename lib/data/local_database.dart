import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../core/logic/subscription_logic.dart';
import '../core/utils/id.dart';
import 'hive/hive_registrar.g.dart';
import 'models/account.dart';
import 'models/budget.dart';
import 'models/category.dart';
import 'models/savings_goal.dart';
import 'models/subscription.dart';
import 'models/transaction.dart';
import 'repositories/hive_repository.dart';
import 'repositories/settings_repository.dart';
import 'seed/seed_data.dart';

/// Uygulamanın tüm yerel verisi. main() içinde bir kez açılır ve
/// Riverpod'a [databaseProvider] üzerinden verilir.
class LocalDatabase {
  LocalDatabase._({
    required this.accounts,
    required this.categories,
    required this.transactions,
    required this.budgets,
    required this.subscriptions,
    required this.goals,
    required this.settings,
  });

  final HiveRepository<Account> accounts;
  final HiveRepository<Category> categories;
  final HiveRepository<Transaction> transactions;
  final HiveRepository<Budget> budgets;
  final HiveRepository<Subscription> subscriptions;
  final HiveRepository<SavingsGoal> goals;
  final SettingsRepository settings;

  /// [path] yalnızca testlerde verilir; uygulamada Hive.initFlutter kullanılır.
  static Future<LocalDatabase> open({String? path}) async {
    if (path == null) {
      await Hive.initFlutter();
    } else {
      Hive.init(path);
    }
    Hive.registerAdapters();

    final db = LocalDatabase._(
      accounts: HiveRepository(await Hive.openBox('accounts'), (a) => a.id),
      categories: HiveRepository(await Hive.openBox('categories'), (c) => c.id),
      transactions:
          HiveRepository(await Hive.openBox('transactions'), (t) => t.id),
      budgets: HiveRepository(await Hive.openBox('budgets'), (b) => b.id),
      subscriptions:
          HiveRepository(await Hive.openBox('subscriptions'), (s) => s.id),
      goals: HiveRepository(await Hive.openBox('goals'), (g) => g.id),
      settings: SettingsRepository(await Hive.openBox('settings')),
    );

    await _seedIfNeeded(db);
    await db.applySubscriptionRenewals(DateTime.now());
    return db;
  }

  /// Ödeme günü geçen abonelikler için gider işlemi oluşturur ve
  /// sonraki ödeme tarihini ileri alır. Oluşan işlem sayısını döner.
  Future<int> applySubscriptionRenewals(DateTime now) async {
    final result = processRenewals(subscriptions.getAll(), now, newId: newId);
    if (result.isEmpty) return 0;
    await transactions.saveAll(result.transactions);
    await subscriptions.saveAll(result.subscriptions);
    return result.transactions.length;
  }

  static Future<void> _seedIfNeeded(LocalDatabase db) async {
    final settings = db.settings.get();
    if (settings.hasSeeded) return;

    final seed = SeedData(DateTime.now());
    await db.accounts.saveAll(seed.accounts);
    await db.categories.saveAll(seed.categories);
    await db.transactions.saveAll(seed.transactions);
    await db.budgets.saveAll(seed.budgets);
    await db.subscriptions.saveAll(seed.subscriptions);
    await db.goals.saveAll(seed.goals);
    await db.settings.save(
      settings.copyWith(hourlyWage: seed.hourlyWage, hasSeeded: true),
    );
  }
}

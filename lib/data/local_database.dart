import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../core/logic/subscription_logic.dart';
import '../core/utils/id.dart';
import 'hive/hive_registrar.g.dart';
import 'models/account.dart';
import 'models/budget.dart';
import 'models/enums.dart';
import 'models/category.dart';
import 'models/savings_goal.dart';
import 'models/subscription.dart';
import 'models/transaction.dart';
import 'models/user_settings.dart';
import 'models/wish_item.dart';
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
    required this.wishes,
    required this.settings,
  });

  final HiveRepository<Account> accounts;
  final HiveRepository<Category> categories;
  final HiveRepository<Transaction> transactions;
  final HiveRepository<Budget> budgets;
  final HiveRepository<Subscription> subscriptions;
  final HiveRepository<SavingsGoal> goals;
  final HiveRepository<WishItem> wishes;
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
      wishes: HiveRepository(await Hive.openBox('wishes'), (w) => w.id),
      settings: SettingsRepository(await Hive.openBox('settings')),
    );

    // Onboarding'den önceki sürümlerde demo verisi yüklenmiş kullanıcılar
    // tanıtımı tekrar görmesin.
    final settings = db.settings.get();
    if (settings.hasSeeded && !settings.onboardingDone) {
      await db.settings.save(settings.copyWith(onboardingDone: true));
    }

    // Demo verisi artık burada değil, onboarding bitince yüklenir.
    await db.applySubscriptionRenewals(DateTime.now());
    return db;
  }

  /// Demo verisini yükler (henüz yüklenmediyse). Kullanıcının girdiği
  /// saatlik ücret korunur.
  Future<void> seedDemo() async {
    final settings = this.settings.get();
    if (settings.hasSeeded) return;

    final seed = SeedData(DateTime.now());
    await accounts.saveAll(seed.accounts);
    await categories.saveAll(seed.categories);
    await transactions.saveAll(seed.transactions);
    await budgets.saveAll(seed.budgets);
    await subscriptions.saveAll(seed.subscriptions);
    await goals.saveAll(seed.goals);
    await wishes.saveAll(seed.wishes);
    await this.settings.save(settings.copyWith(
      hourlyWage: settings.hourlyWage ?? seed.hourlyWage,
      hasSeeded: true,
    ));
  }

  /// Tüm kayıtları siler ve demo verisini yeniden yükler.
  /// Tema ve saatlik ücret korunur.
  Future<void> resetToDemo() async {
    await accounts.box.clear();
    await categories.box.clear();
    await transactions.box.clear();
    await budgets.box.clear();
    await subscriptions.box.clear();
    await goals.box.clear();
    await wishes.box.clear();
    final settings = this.settings.get();
    await this.settings.save(UserSettings(
      hourlyWage: settings.hourlyWage,
      themeModeIndex: settings.themeModeIndex,
      onboardingDone: true,
      regretThreshold: settings.regretThreshold,
      shakeToHide: settings.shakeToHide,
    ));
    await seedDemo();
  }

  /// Tüm kullanıcı verisini siler ve boş ama kullanılabilir bir başlangıç
  /// kurar: varsayılan kategoriler + tek "Nakit" hesabı (bakiye 0).
  /// Tema, saatlik ücret, pişmanlık eşiği, Salla-Gizle ve onboarding korunur.
  /// hasSeeded true kalır ki demo verisi kendiliğinden yüklenmesin.
  /// Planlanmış bildirimler, liste provider'ları yenilenince
  /// remindersProvider boş liste ürettiği için iptal edilir (reloadAllData).
  Future<void> clearAllData() async {
    await transactions.box.clear();
    await budgets.box.clear();
    await subscriptions.box.clear();
    await goals.box.clear();
    await wishes.box.clear();
    await accounts.box.clear();
    await categories.box.clear();

    await categories.saveAll(SeedData(DateTime.now()).categories);
    await accounts.save(const Account(
      id: 'acc_cash',
      name: 'Nakit',
      type: AccountType.cash,
      initialBalance: 0,
      iconKey: 'wallet',
      colorValue: 0xFFF59E0B,
    ));

    final settings = this.settings.get();
    await this.settings.save(settings.copyWith(onboardingDone: true, hasSeeded: true));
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
}

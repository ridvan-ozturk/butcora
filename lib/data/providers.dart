import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_database.dart';
import 'models/account.dart';
import 'models/budget.dart';
import 'models/category.dart';
import 'models/savings_goal.dart';
import 'models/subscription.dart';
import 'models/transaction.dart';
import 'models/user_settings.dart';
import 'models/wish_item.dart';
import 'repositories/hive_repository.dart';

/// main() içinde açılan veritabanı ile override edilir.
final databaseProvider = Provider<LocalDatabase>(
  (ref) => throw UnimplementedError('databaseProvider main() içinde verilmeli'),
);

/// Bir repository'deki kayıtların listesi. Kaydet/sil sonrası liste yenilenir,
/// onu izleyen tüm ekranlar otomatik güncellenir.
class RepositoryListNotifier<T> extends Notifier<List<T>> {
  RepositoryListNotifier(this._select, {this.compare});

  final HiveRepository<T> Function(LocalDatabase db) _select;
  final int Function(T a, T b)? compare;

  HiveRepository<T> get _repo => _select(ref.read(databaseProvider));

  List<T> _load() {
    final items = _repo.getAll();
    if (compare != null) items.sort(compare);
    return items;
  }

  @override
  List<T> build() => _load();

  Future<void> save(T item) async {
    await _repo.save(item);
    state = _load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    state = _load();
  }
}

final accountsProvider =
    NotifierProvider<RepositoryListNotifier<Account>, List<Account>>(
  () => RepositoryListNotifier((db) => db.accounts),
);

final categoriesProvider =
    NotifierProvider<RepositoryListNotifier<Category>, List<Category>>(
  () => RepositoryListNotifier(
    (db) => db.categories,
    compare: (a, b) => a.name.compareTo(b.name),
  ),
);

/// En yeni işlem en üstte.
final transactionsProvider =
    NotifierProvider<RepositoryListNotifier<Transaction>, List<Transaction>>(
  () => RepositoryListNotifier(
    (db) => db.transactions,
    compare: (a, b) => b.date.compareTo(a.date),
  ),
);

final budgetsProvider =
    NotifierProvider<RepositoryListNotifier<Budget>, List<Budget>>(
  () => RepositoryListNotifier((db) => db.budgets),
);

/// En yakın ödeme en üstte.
final subscriptionsProvider =
    NotifierProvider<RepositoryListNotifier<Subscription>, List<Subscription>>(
  () => RepositoryListNotifier(
    (db) => db.subscriptions,
    compare: (a, b) => a.nextPaymentDate.compareTo(b.nextPaymentDate),
  ),
);

final goalsProvider =
    NotifierProvider<RepositoryListNotifier<SavingsGoal>, List<SavingsGoal>>(
  () => RepositoryListNotifier((db) => db.goals),
);

/// Soğuma Odası istekleri (yeni eklenen önce).
final wishesProvider =
    NotifierProvider<RepositoryListNotifier<WishItem>, List<WishItem>>(
  () => RepositoryListNotifier(
    (db) => db.wishes,
    compare: (a, b) => b.createdAt.compareTo(a.createdAt),
  ),
);

// ------------------------------------------------------------------ Ayarlar

class SettingsNotifier extends Notifier<UserSettings> {
  @override
  UserSettings build() => ref.read(databaseProvider).settings.get();

  Future<void> update(UserSettings settings) async {
    await ref.read(databaseProvider).settings.save(settings);
    state = settings;
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, UserSettings>(SettingsNotifier.new);

/// Veritabanı toplu değişince (demo yükleme, sıfırlama) tüm listeleri
/// Hive'dan yeniden okut.
void reloadAllData(WidgetRef ref) {
  ref.invalidate(accountsProvider);
  ref.invalidate(categoriesProvider);
  ref.invalidate(transactionsProvider);
  ref.invalidate(budgetsProvider);
  ref.invalidate(subscriptionsProvider);
  ref.invalidate(goalsProvider);
  ref.invalidate(wishesProvider);
  ref.invalidate(settingsProvider);
}

// ------------------------------------------------------ Türetilmiş değerler

final categoriesByIdProvider = Provider<Map<String, Category>>((ref) {
  return {for (final c in ref.watch(categoriesProvider)) c.id: c};
});

final accountsByIdProvider = Provider<Map<String, Account>>((ref) {
  return {for (final a in ref.watch(accountsProvider)) a.id: a};
});

/// Hesap id -> güncel bakiye (başlangıç bakiyesi + tüm işlemler).
final accountBalancesProvider = Provider<Map<String, double>>((ref) {
  final balances = {
    for (final a in ref.watch(accountsProvider)) a.id: a.initialBalance,
  };
  for (final t in ref.watch(transactionsProvider)) {
    if (balances.containsKey(t.accountId)) {
      balances[t.accountId] = balances[t.accountId]! + t.signedAmount;
    }
  }
  return balances;
});

final totalBalanceProvider = Provider<double>((ref) {
  return ref
      .watch(accountBalancesProvider)
      .values
      .fold(0.0, (sum, value) => sum + value);
});

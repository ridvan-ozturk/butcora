import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_icons.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import 'widgets/transaction_tile.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _categoryId;
  String? _accountId;

  bool get _hasFilter =>
      _query.isNotEmpty || _categoryId != null || _accountId != null;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _categoryId = null;
      _accountId = null;
    });
  }

  List<Transaction> _filter(List<Transaction> all) {
    final categories = ref.read(categoriesByIdProvider);
    final q = _query.toLowerCase();
    return all.where((t) {
      if (_categoryId != null && t.categoryId != _categoryId) return false;
      if (_accountId != null && t.accountId != _accountId) return false;
      if (q.isEmpty) return true;
      final note = (t.note ?? '').toLowerCase();
      final category = (categories[t.categoryId]?.name ?? '').toLowerCase();
      return note.contains(q) || category.contains(q);
    }).toList();
  }

  Future<void> _delete(Transaction t) async {
    await ref.read(transactionsProvider.notifier).delete(t.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('İşlem silindi'),
          // Butonlu SnackBar varsayılan olarak kapanmıyor; 4 sn sonra kapansın.
          persist: false,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Geri al',
            onPressed: () => ref.read(transactionsProvider.notifier).save(t),
          ),
        ),
      );
  }

  Future<void> _pickFilter({
    required String title,
    required List<({String id, String name, String iconKey, int color})> options,
    required ValueChanged<String?> onPicked,
  }) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      // Alt menünün üstünde açılsın.
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
            ),
            ListTile(
              leading: const Icon(Icons.clear_all_rounded),
              title: const Text('Tümü'),
              onTap: () => Navigator.pop(context, ''),
            ),
            for (final o in options)
              ListTile(
                leading: Icon(AppIcons.of(o.iconKey), color: Color(o.color)),
                title: Text(o.name),
                onTap: () => Navigator.pop(context, o.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return; // sayfa kapatıldı
    onPicked(picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(transactionsProvider);
    final categories = ref.watch(categoriesProvider);
    final accounts = ref.watch(accountsProvider);
    final categoryName =
        ref.watch(categoriesByIdProvider)[_categoryId]?.name ?? 'Kategori';
    final accountName =
        ref.watch(accountsByIdProvider)[_accountId]?.name ?? 'Hesap';
    final transactions = _filter(all);

    return Scaffold(
      appBar: AppBar(title: const Text('İşlemler')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: 'Not veya kategori ara',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Temizle',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  avatar: const Icon(Icons.category_rounded, size: 18),
                  label: Text(categoryName),
                  selected: _categoryId != null,
                  onSelected: (_) => _pickFilter(
                    title: 'Kategoriye göre filtrele',
                    options: [
                      for (final c in categories)
                        (id: c.id, name: c.name, iconKey: c.iconKey, color: c.colorValue),
                    ],
                    onPicked: (id) => setState(() => _categoryId = id),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.account_balance_wallet_rounded, size: 18),
                  label: Text(accountName),
                  selected: _accountId != null,
                  onSelected: (_) => _pickFilter(
                    title: 'Hesaba göre filtrele',
                    options: [
                      for (final a in accounts)
                        (id: a.id, name: a.name, iconKey: a.iconKey, color: a.colorValue),
                    ],
                    onPicked: (id) => setState(() => _accountId = id),
                  ),
                ),
                if (_hasFilter) ...[
                  const SizedBox(width: 8),
                  TextButton(onPressed: _clearFilters, child: const Text('Temizle')),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(child: _buildList(all, transactions)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'transactions_fab',
        onPressed: () => context.push('/transaction/new'),
        tooltip: 'İşlem ekle',
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildList(List<Transaction> all, List<Transaction> transactions) {
    if (all.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_rounded,
        title: 'Henüz işlem yok',
        message: 'İlk gelirini veya giderini ekleyerek başla.',
        actionLabel: 'İşlem ekle',
        onAction: () => context.push('/transaction/new'),
      );
    }
    if (transactions.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'Sonuç bulunamadı',
        message: 'Aramanı veya filtreleri değiştirmeyi dene.',
        actionLabel: 'Filtreleri temizle',
        onAction: _clearFilters,
      );
    }

    // Liste tarihe göre sıralı; gün değişince başlık ve günlük toplam ekle.
    final children = <Widget>[];
    DateTime? currentDay;
    for (final t in transactions) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      if (day != currentDay) {
        currentDay = day;
        final dayTotal = transactions
            .where((x) =>
                x.date.year == day.year &&
                x.date.month == day.month &&
                x.date.day == day.day)
            .fold(0.0, (sum, x) => sum + x.signedAmount);
        children.add(_DayHeader(day: day, total: dayTotal));
      }
      children.add(
        Dismissible(
          key: ValueKey(t.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            color: AppColors.expense,
            child: const Icon(Icons.delete_rounded, color: Colors.white),
          ),
          onDismissed: (_) => _delete(t),
          child: TransactionTile(
            transaction: t,
            onTap: () => context.push('/transaction/${t.id}'),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: children,
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.total});

  final DateTime day;
  final double total;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Expanded(child: Text(formatDate(day), style: style)),
          Text(
            '${total < 0 ? '-' : '+'}${formatMoney(total.abs())}',
            style: style,
          ),
        ],
      ),
    );
  }
}

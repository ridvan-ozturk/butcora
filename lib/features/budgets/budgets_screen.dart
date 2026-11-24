import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_icons.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/month_selector.dart';
import '../../data/calculations.dart';
import '../../data/models/budget.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../data/providers.dart';

/// Harcama oranına göre renk: %80'de turuncu, %100'de kırmızı.
Color budgetColor(double ratio, ColorScheme scheme) {
  if (ratio >= 1) return AppColors.expense;
  if (ratio >= 0.8) return AppColors.warning;
  return scheme.primary;
}

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  DateTime _month = monthStart(DateTime.now());

  Future<void> _copyFromPreviousMonth(List<Budget> all) async {
    final previous = DateTime(_month.year, _month.month - 1);
    final toCopy = all.where((b) => b.isFor(previous)).toList();
    if (toCopy.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geçen ay için de bütçe bulunamadı.')),
      );
      return;
    }
    final notifier = ref.read(budgetsProvider.notifier);
    for (final b in toCopy) {
      await notifier.save(Budget(
        id: newId(),
        categoryId: b.categoryId,
        limit: b.limit,
        year: _month.year,
        month: _month.month,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final allBudgets = ref.watch(budgetsProvider);
    final budgets = allBudgets.where((b) => b.isFor(_month)).toList();
    final categories = ref.watch(categoriesByIdProvider);
    final spent = expensesByCategory(ref.watch(transactionsProvider), _month);
    final expenseCategories = ref
        .watch(categoriesProvider)
        .where((c) => c.type == TransactionType.expense)
        .toList();
    final unbudgeted = expenseCategories
        .where((c) => budgets.every((b) => b.categoryId != c.id))
        .toList();

    final totalLimit = budgets.fold(0.0, (s, b) => s + b.limit);
    final totalSpent =
        budgets.fold(0.0, (s, b) => s + (spent[b.categoryId] ?? 0));

    return Scaffold(
      appBar: AppBar(title: const Text('Bütçeler')),
      body: Column(
        children: [
          MonthSelector(
            month: _month,
            onChanged: (m) => setState(() => _month = m),
          ),
          Expanded(
            child: budgets.isEmpty
                ? EmptyState(
                    icon: Icons.savings_rounded,
                    title: 'Bu ay için bütçe yok',
                    message:
                        'Kategorilere aylık limit koy, %80\'e yaklaşınca seni uyaralım.',
                    actionLabel: 'Geçen aydan kopyala',
                    onAction: () => _copyFromPreviousMonth(allBudgets),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    children: [
                      _BudgetCard(
                        title: 'Toplam',
                        icon: Icons.donut_large_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        spent: totalSpent,
                        limit: totalLimit,
                      ),
                      const SizedBox(height: 16),
                      for (final b in budgets) ...[
                        _BudgetCard(
                          title: categories[b.categoryId]?.name ?? 'Silinmiş kategori',
                          icon: AppIcons.of(categories[b.categoryId]?.iconKey ?? ''),
                          color: Color(categories[b.categoryId]?.colorValue ?? 0xFF64748B),
                          spent: spent[b.categoryId] ?? 0,
                          limit: b.limit,
                          onTap: () => _showBudgetForm(
                            budget: b,
                            options: [?categories[b.categoryId]],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: unbudgeted.isEmpty
          ? null
          : FloatingActionButton(
              heroTag: 'budgets_fab',
              tooltip: 'Bütçe ekle',
              onPressed: () => _showBudgetForm(options: unbudgeted),
              child: const Icon(Icons.add_rounded),
            ),
    );
  }

  Future<void> _showBudgetForm({Budget? budget, required List<Category> options}) {
    return showModalBottomSheet(
      context: context,
      // Alt menünün üstünde açılsın.
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _BudgetForm(month: _month, budget: budget, options: options),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.spent,
    required this.limit,
    this.onTap,
  });

  final String title;
  final IconData icon;
  final Color color;
  final double spent;
  final double limit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final ratio = limit <= 0 ? 0.0 : spent / limit;
    final barColor = budgetColor(ratio, scheme);
    final remaining = limit - spent;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, style: textTheme.titleSmall)),
                  Text(
                    // Aşağı yuvarla: %79,9 "%80" görünüp renk değişmemiş olmasın.
                    '%${(ratio * 100).floor()}',
                    style: textTheme.titleSmall?.copyWith(color: barColor),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: ratio.clamp(0, 1),
                  minHeight: 10,
                  color: barColor,
                  backgroundColor: barColor.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${formatMoney(spent)} / ${formatMoney(limit)}',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Text(
                    remaining >= 0
                        ? '${formatMoney(remaining)} kaldı'
                        : '${formatMoney(-remaining)} aşıldı',
                    style: textTheme.bodySmall?.copyWith(
                      color: remaining >= 0 ? scheme.onSurfaceVariant : AppColors.expense,
                      fontWeight: remaining >= 0 ? null : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetForm extends ConsumerStatefulWidget {
  const _BudgetForm({required this.month, required this.options, this.budget});

  final DateTime month;
  final List<Category> options;
  final Budget? budget;

  @override
  ConsumerState<_BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends ConsumerState<_BudgetForm> {
  late final _limitController = TextEditingController(
    text: widget.budget == null ? '' : amountToInput(widget.budget!.limit),
  );
  late String? _categoryId =
      widget.budget?.categoryId ?? widget.options.firstOrNull?.id;

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final limit = parseAmount(_limitController.text);
    if (_categoryId == null || limit == null || limit <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori ve geçerli bir limit girin.')),
      );
      return;
    }
    await ref.read(budgetsProvider.notifier).save(Budget(
          id: widget.budget?.id ?? newId(),
          categoryId: _categoryId!,
          limit: limit,
          year: widget.month.year,
          month: widget.month.month,
        ));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    await ref.read(budgetsProvider.notifier).delete(widget.budget!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${widget.budget == null ? 'Yeni bütçe' : 'Bütçeyi düzenle'} · ${formatMonth(widget.month)}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: [
              for (final c in widget.options)
                DropdownMenuItem(
                  value: c.id,
                  child: Row(
                    children: [
                      Icon(AppIcons.of(c.iconKey), color: Color(c.colorValue), size: 20),
                      const SizedBox(width: 8),
                      Text(c.name),
                    ],
                  ),
                ),
            ],
            onChanged: widget.budget == null
                ? (id) => setState(() => _categoryId = id)
                : null,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _limitController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Aylık limit',
              prefixText: '${AppConstants.currencySymbol} ',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: const Text('Kaydet'),
          ),
          if (widget.budget != null)
            TextButton(
              onPressed: _delete,
              style: TextButton.styleFrom(foregroundColor: AppColors.expense),
              child: const Text('Bütçeyi sil'),
            ),
        ],
      ),
    );
  }
}

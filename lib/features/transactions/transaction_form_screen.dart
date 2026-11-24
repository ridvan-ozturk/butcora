import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_icons.dart';
import '../../core/logic/labor_time.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';

/// İşlem ekleme ve düzenleme. [transactionId] verilirse düzenleme modudur.
class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, this.transactionId});

  final String? transactionId;

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  Transaction? _editing;
  TransactionType _type = TransactionType.expense;
  String? _categoryId;
  String? _accountId;
  DateTime _date = DateTime.now();
  Mood? _mood;

  @override
  void initState() {
    super.initState();
    final id = widget.transactionId;
    if (id != null) {
      _editing = ref.read(databaseProvider).transactions.getById(id);
    }
    final t = _editing;
    if (t != null) {
      _amountController.text = amountToInput(t.amount);
      _noteController.text = t.note ?? '';
      _type = t.type;
      _categoryId = t.categoryId;
      _accountId = t.accountId;
      _date = t.date;
      _mood = t.mood;
    } else {
      final accounts = ref.read(accountsProvider);
      if (accounts.isNotEmpty) _accountId = accounts.first.id;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    final amount = parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      return _showError('Lütfen geçerli bir tutar girin.');
    }
    if (_categoryId == null) return _showError('Lütfen bir kategori seçin.');
    if (_accountId == null) return _showError('Lütfen bir hesap seçin.');

    final note = _noteController.text.trim();
    final transaction = Transaction(
      id: _editing?.id ?? newId(),
      amount: amount,
      type: _type,
      categoryId: _categoryId!,
      accountId: _accountId!,
      date: _date,
      note: note.isEmpty ? null : note,
      // Duygu etiketi yalnızca giderlerde anlamlı.
      mood: _type == TransactionType.expense ? _mood : null,
      // Düzenlemede pişmanlık testi cevabı korunur.
      regret: _type == TransactionType.expense ? _editing?.regret : null,
    );
    await ref.read(transactionsProvider.notifier).save(transaction);
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İşlem silinsin mi?'),
        content: const Text('Bu işlem kalıcı olarak silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(transactionsProvider.notifier).delete(_editing!.id);
    if (mounted) context.pop();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    // Saati koru, böylece aynı gündeki sıralama bozulmaz.
    setState(() {
      _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _date.hour,
        _date.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isExpense = _type == TransactionType.expense;
    final typeColor = isExpense ? AppColors.expense : AppColors.income;
    final categories =
        ref.watch(categoriesProvider).where((c) => c.type == _type).toList();
    final accounts = ref.watch(accountsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? 'Yeni işlem' : 'İşlemi düzenle'),
        actions: [
          if (_editing != null)
            IconButton(
              tooltip: 'Sil',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SegmentedButton<TransactionType>(
            segments: const [
              ButtonSegment(
                value: TransactionType.expense,
                icon: Icon(Icons.north_east_rounded),
                label: Text('Gider'),
              ),
              ButtonSegment(
                value: TransactionType.income,
                icon: Icon(Icons.south_west_rounded),
                label: Text('Gelir'),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() {
              _type = s.first;
              // Seçili kategori diğer türe aitse temizle.
              final selected = ref.read(categoriesByIdProvider)[_categoryId];
              if (selected?.type != _type) _categoryId = null;
            }),
          ),
          const SizedBox(height: 24),

          // Tutar: büyük giriş alanı; ₺ işareti rakamla birlikte ortalanır.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                AppConstants.currencySymbol,
                style: textTheme.headlineMedium?.copyWith(color: typeColor),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: IntrinsicWidth(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 48),
                    child: TextField(
                      controller: _amountController,
                      autofocus: _editing == null,
                      // Emek saati satırı canlı güncellensin.
                      onChanged: (_) => setState(() {}),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      style: textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: typeColor,
                      ),
                      decoration: const InputDecoration(
                        hintText: '0',
                        filled: false,
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (isExpense) _LaborTimeHint(amountText: _amountController.text),
          const Divider(),
          const SizedBox(height: 12),

          _SectionTitle('Kategori'),
          if (categories.isEmpty)
            Text(
              'Bu tür için kategori yok. Daha Fazla > Kategoriler bölümünden ekleyebilirsin.',
              style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            )
          else
            _CategoryGrid(
              categories: categories,
              selectedId: _categoryId,
              onSelected: (id) => setState(() => _categoryId = id),
            ),
          const SizedBox(height: 20),

          _SectionTitle('Hesap'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in accounts)
                ChoiceChip(
                  avatar: Icon(AppIcons.of(a.iconKey), size: 18),
                  label: Text(a.name),
                  selected: a.id == _accountId,
                  onSelected: (_) => setState(() => _accountId = a.id),
                ),
            ],
          ),
          const SizedBox(height: 20),

          _SectionTitle('Tarih'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today_rounded),
              title: Text(formatDate(_date)),
              trailing: const Icon(Icons.edit_calendar_rounded),
              onTap: _pickDate,
            ),
          ),
          const SizedBox(height: 20),

          _SectionTitle('Not'),
          TextField(
            controller: _noteController,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 80,
            decoration: const InputDecoration(hintText: 'Örn. Haftalık market'),
          ),

          if (isExpense) ...[
            const SizedBox(height: 8),
            _SectionTitle('Bu harcamayı yaparken nasıl hissediyordun?'),
            Wrap(
              spacing: 8,
              children: [
                for (final mood in Mood.values)
                  ChoiceChip(
                    label: Text('${mood.emoji}  ${mood.label}'),
                    selected: _mood == mood,
                    // Aynı duyguya tekrar dokununca seçim kalkar.
                    onSelected: (selected) =>
                        setState(() => _mood = selected ? mood : null),
                  ),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: _save,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Kaydet'),
          ),
        ),
      ),
    );
  }
}

/// "⏱ = 3 sa 20 dk çalışma". Ücret girilmemişse ayarlara yönlendirir.
class _LaborTimeHint extends ConsumerWidget {
  const _LaborTimeHint({required this.amountText});

  final String amountText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wage = ref.watch(settingsProvider).hourlyWage;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );

    if (wage == null) {
      return Center(
        child: TextButton(
          onPressed: () => context.push('/settings'),
          child: const Text('⏱ Emek saatini görmek için saatlik ücretini gir'),
        ),
      );
    }
    final duration = laborTimeFor(parseAmount(amountText) ?? 0, wage);
    if (duration == null) return const SizedBox(height: 8);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        '⏱ = ${formatLaborTime(duration)} çalışma',
        textAlign: TextAlign.center,
        style: style,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 0.85,
      children: [
        for (final c in categories)
          _CategoryCell(
            category: c,
            selected: c.id == selectedId,
            onTap: () => onSelected(c.id),
            scheme: scheme,
          ),
      ],
    );
  }
}

class _CategoryCell extends StatelessWidget {
  const _CategoryCell({
    required this.category,
    required this.selected,
    required this.onTap,
    required this.scheme,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final color = Color(category.colorValue);
    return InkWell(
      borderRadius: BorderRadius.circular(AppConstants.radius),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.radius),
          color: selected ? color.withValues(alpha: 0.15) : null,
          border: Border.all(
            color: selected ? color : scheme.outlineVariant.withValues(alpha: 0.5),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withValues(alpha: 0.18),
              child: Icon(AppIcons.of(category.iconKey), color: color, size: 20),
            ),
            const SizedBox(height: 6),
            // Uzun tek kelimeler bölünmesin diye sığmazsa küçült.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                category.name,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

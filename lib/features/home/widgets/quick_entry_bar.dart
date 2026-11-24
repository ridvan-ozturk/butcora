import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/logic/quick_entry_parser.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/transaction.dart';
import '../../../data/providers.dart';

/// AKILLI HIZLI GİRİŞ: "kahve 85 dün" yaz, önizlemeyi gör, kaydet.
class QuickEntryBar extends ConsumerStatefulWidget {
  const QuickEntryBar({super.key});

  @override
  ConsumerState<QuickEntryBar> createState() => _QuickEntryBarState();
}

class _QuickEntryBarState extends ConsumerState<QuickEntryBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  String? _categoryOverride;
  String? _accountId;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    _focus.unfocus();
    setState(() {
      _categoryOverride = null;
      _accountId = null;
    });
  }

  Future<void> _save(QuickEntry e) async {
    final accounts = ref.read(accountsProvider);
    final accountId = _accountId ?? accounts.firstOrNull?.id;
    final categoryId = _categoryOverride ?? e.categoryId;
    if (!e.isValid || accountId == null || categoryId == null) return;
    await ref.read(transactionsProvider.notifier).save(Transaction(
          id: newId(),
          amount: e.amount!,
          type: e.type,
          categoryId: categoryId,
          accountId: accountId,
          date: e.date,
          note: e.note,
          mood: e.mood,
        ));
    if (!mounted) return;
    _clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('⚡ ${formatMoney(e.amount!)} kaydedildi.')));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final categories = ref.watch(categoriesProvider);
    final text = _controller.text.trim();
    final entry = text.isEmpty ? null : parseQuickEntry(text, categories: categories, now: DateTime.now());

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              focusNode: _focus,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() => _categoryOverride = null),
              onSubmitted: (_) {
                if (entry != null && entry.isValid) _save(entry);
              },
              decoration: InputDecoration(
                hintText: 'Hızlı ekle: "kahve 85 dün"',
                filled: false,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                suffixIcon: text.isEmpty
                    ? const Icon(Icons.bolt_rounded, color: AppColors.accent)
                    : IconButton(
                        tooltip: 'Temizle',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _clear,
                      ),
              ),
            ),
            if (entry != null) ...[
              const Divider(height: 8),
              _Preview(
                entry: entry,
                categoryId: _categoryOverride ?? entry.categoryId,
                accountId: _accountId ?? ref.watch(accountsProvider).firstOrNull?.id,
                onCategory: (id) => setState(() => _categoryOverride = id),
                onAccount: (id) => setState(() => _accountId = id),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: entry.isValid ? () => _save(entry) : null,
                icon: const Icon(Icons.check_rounded),
                label: Text(entry.amount == null ? 'Tutar yaz (ör. 85)' : 'Kaydet'),
              ),
              if (entry.categoryGuessed)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Kategoriyi tahmin edemedim; dokunarak değiştirebilirsin.',
                    style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Preview extends ConsumerWidget {
  const _Preview({
    required this.entry,
    required this.categoryId,
    required this.accountId,
    required this.onCategory,
    required this.onAccount,
  });

  final QuickEntry entry;
  final String? categoryId;
  final String? accountId;
  final ValueChanged<String> onCategory;
  final ValueChanged<String> onAccount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final category = ref.watch(categoriesByIdProvider)[categoryId];
    final account = ref.watch(accountsByIdProvider)[accountId];
    final isExpense = entry.type == TransactionType.expense;
    final today = DateTime.now();
    final d = entry.date;
    final isToday = d.year == today.year && d.month == today.month && d.day == today.day;

    Future<void> pickCategory() async {
      final options = ref.read(categoriesProvider).where((c) => c.type == entry.type).toList();
      final picked = await showModalBottomSheet<String>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final c in options)
                ListTile(
                  leading: Icon(AppIcons.of(c.iconKey), color: Color(c.colorValue)),
                  title: Text(c.name),
                  onTap: () => Navigator.pop(context, c.id),
                ),
            ],
          ),
        ),
      );
      if (picked != null) onCategory(picked);
    }

    Future<void> pickAccount() async {
      final picked = await showModalBottomSheet<String>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final a in ref.read(accountsProvider))
                ListTile(
                  leading: Icon(AppIcons.of(a.iconKey), color: Color(a.colorValue)),
                  title: Text(a.name),
                  onTap: () => Navigator.pop(context, a.id),
                ),
            ],
          ),
        ),
      );
      if (picked != null) onAccount(picked);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              entry.amount == null
                  ? '₺ ?'
                  : '${isExpense ? '-' : '+'}${formatMoney(entry.amount!)}',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: isExpense ? AppColors.expense : AppColors.income,
              ),
            ),
            const SizedBox(width: 8),
            Text(isExpense ? 'Gider' : 'Gelir', style: textTheme.bodySmall),
            const Spacer(),
            if (entry.note != null)
              Flexible(
                child: Text(entry.note!, overflow: TextOverflow.ellipsis, style: textTheme.bodyMedium),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ActionChip(
              avatar: Icon(AppIcons.of(category?.iconKey ?? ''), size: 18, color: Color(category?.colorValue ?? 0xFF64748B)),
              label: Text(category?.name ?? 'Kategori seç'),
              onPressed: pickCategory,
            ),
            ActionChip(
              avatar: const Icon(Icons.event_rounded, size: 18),
              label: Text(isToday ? 'Bugün' : formatDate(d)),
              onPressed: null,
            ),
            ActionChip(
              avatar: Icon(AppIcons.of(account?.iconKey ?? ''), size: 18),
              label: Text(account?.name ?? 'Hesap'),
              onPressed: pickAccount,
            ),
            if (entry.mood != null)
              Chip(label: Text('${entry.mood!.emoji} ${entry.mood!.label}')),
          ],
        ),
      ],
    );
  }
}

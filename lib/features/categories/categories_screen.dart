import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_icons.dart';
import '../../core/utils/id.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/pickers.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../data/providers.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    Widget section(String title, TransactionType type) {
      final items = categories.where((c) => c.type == type).toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(4),
              child: Text('Bu türde kategori yok.'),
            )
          else
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final c in items)
                    ListTile(
                      onTap: () => showCategoryForm(context, category: c),
                      leading: CircleAvatar(
                        backgroundColor: Color(c.colorValue).withValues(alpha: 0.15),
                        child: Icon(AppIcons.of(c.iconKey), color: Color(c.colorValue)),
                      ),
                      title: Text(c.name),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                ],
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kategoriler')),
      body: categories.isEmpty
          ? EmptyState(
              icon: Icons.category_rounded,
              title: 'Henüz kategori yok',
              message: 'Harcamalarını gruplamak için kategori ekle.',
              actionLabel: 'Kategori ekle',
              onAction: () => showCategoryForm(context),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: [
                section('Gider kategorileri', TransactionType.expense),
                section('Gelir kategorileri', TransactionType.income),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'categories_fab',
        tooltip: 'Kategori ekle',
        onPressed: () => showCategoryForm(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

Future<void> showCategoryForm(BuildContext context, {Category? category}) {
  return showModalBottomSheet(
    context: context,
    // Alt menünün üstünde açılsın.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CategoryForm(category: category),
  );
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({this.category});

  final Category? category;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  late final _nameController = TextEditingController(text: widget.category?.name);
  late TransactionType _type = widget.category?.type ?? TransactionType.expense;
  late String _iconKey = widget.category?.iconKey ?? 'cart';
  late int _color = widget.category?.colorValue ?? AppColors.palette[1];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen kategori adı girin.')),
      );
      return;
    }
    await ref.read(categoriesProvider.notifier).save(
          Category(
            id: widget.category?.id ?? newId(),
            name: name,
            type: _type,
            iconKey: _iconKey,
            colorValue: _color,
          ),
        );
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
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Color(_color).withValues(alpha: 0.15),
                  child: Icon(AppIcons.of(_iconKey), color: Color(_color)),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.category == null ? 'Yeni kategori' : 'Kategoriyi düzenle',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Kategori adı'),
            ),
            const SizedBox(height: 12),
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(value: TransactionType.expense, label: Text('Gider')),
                ButtonSegment(value: TransactionType.income, label: Text('Gelir')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 16),
            Text('İkon', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            IconPicker(
              selected: _iconKey,
              color: Color(_color),
              onChanged: (k) => setState(() => _iconKey = k),
            ),
            const SizedBox(height: 16),
            Text('Renk', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            ColorPicker(
              selected: _color,
              onChanged: (c) => setState(() => _color = c),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}

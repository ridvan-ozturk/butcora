import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_icons.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/pickers.dart';
import '../../data/models/account.dart';
import '../../data/models/enums.dart';
import '../../data/providers.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final balances = ref.watch(accountBalancesProvider);
    final total = ref.watch(totalBalanceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Hesaplar')),
      body: accounts.isEmpty
          ? EmptyState(
              icon: Icons.account_balance_wallet_rounded,
              title: 'Henüz hesap yok',
              message: 'Nakit, banka veya kredi kartı hesabı ekleyerek başla.',
              actionLabel: 'Hesap ekle',
              onAction: () => showAccountForm(context),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                Text(
                  'Toplam: ${formatMoney(total)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                for (final a in accounts) ...[
                  Card(
                    child: ListTile(
                      onTap: () => showAccountForm(context, account: a),
                      leading: CircleAvatar(
                        backgroundColor: Color(a.colorValue).withValues(alpha: 0.15),
                        child: Icon(AppIcons.of(a.iconKey), color: Color(a.colorValue)),
                      ),
                      title: Text(a.name),
                      subtitle: Text(a.type.label),
                      trailing: Text(
                        formatMoney(balances[a.id] ?? 0),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: (balances[a.id] ?? 0) < 0 ? AppColors.expense : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'accounts_fab',
        tooltip: 'Hesap ekle',
        onPressed: () => showAccountForm(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

Future<void> showAccountForm(BuildContext context, {Account? account}) {
  return showModalBottomSheet(
    context: context,
    // Alt menünün üstünde açılsın.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AccountForm(account: account),
  );
}

class _AccountForm extends ConsumerStatefulWidget {
  const _AccountForm({this.account});

  final Account? account;

  @override
  ConsumerState<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends ConsumerState<_AccountForm> {
  late final _nameController = TextEditingController(text: widget.account?.name);
  late final _balanceController = TextEditingController(
    text: widget.account == null ? '' : amountToInput(widget.account!.initialBalance),
  );
  late AccountType _type = widget.account?.type ?? AccountType.cash;
  late int _color = widget.account?.colorValue ?? AppColors.palette.first;

  static String _iconFor(AccountType type) => switch (type) {
        AccountType.cash => 'wallet',
        AccountType.bank => 'bank',
        AccountType.card => 'card',
      };

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen hesap adı girin.')),
      );
      return;
    }
    // Eksi işaretine izin ver (kredi kartı borcu gibi).
    final raw = _balanceController.text.trim();
    final negative = raw.startsWith('-');
    final balance = parseAmount(raw.replaceFirst('-', '')) ?? 0;

    await ref.read(accountsProvider.notifier).save(
          Account(
            id: widget.account?.id ?? newId(),
            name: name,
            type: _type,
            initialBalance: negative ? -balance : balance,
            iconKey: _iconFor(_type),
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
            Text(
              widget.account == null ? 'Yeni hesap' : 'Hesabı düzenle',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Hesap adı'),
            ),
            const SizedBox(height: 12),
            SegmentedButton<AccountType>(
              showSelectedIcon: false,
              segments: [
                for (final t in AccountType.values)
                  ButtonSegment(
                    value: t,
                    label: Text(t.label),
                    icon: Icon(AppIcons.of(_iconFor(t))),
                  ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _balanceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Başlangıç bakiyesi',
                prefixText: '${AppConstants.currencySymbol} ',
                helperText: 'Kredi kartı borcu için eksi değer girebilirsin.',
              ),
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_icons.dart';
import '../../core/logic/date_utils.dart';
import '../../core/logic/subscription_logic.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/pickers.dart';
import '../../data/models/enums.dart';
import '../../data/models/subscription.dart';
import '../../data/providers.dart';

/// "Yarın", "5 gün sonra" gibi metin.
String dueText(DateTime date, DateTime now) {
  final days = daysBetween(now, date);
  if (days < 0) return 'Gecikti';
  if (days == 0) return 'Bugün';
  if (days == 1) return 'Yarın';
  return '$days gün sonra';
}

class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subs = ref.watch(subscriptionsProvider).where((s) => s.isActive).toList();
    final now = DateTime.now();
    final unused = subs.where((s) => isPossiblyUnused(s, now)).toList();
    final unusedYearly = unused.fold(0.0, (sum, s) => sum + s.yearlyCost);

    return Scaffold(
      appBar: AppBar(title: const Text('Abonelik Radarı')),
      body: subs.isEmpty
          ? EmptyState(
              icon: Icons.radar_rounded,
              title: 'Takip ettiğin abonelik yok',
              message:
                  'Dizi, müzik, spor salonu... Aboneliklerini ekle; yenilenmeden '
                  'bir gün önce haber verelim, kullanmadıklarını yakalayalım.',
              actionLabel: 'Abonelik ekle',
              onAction: () => showSubscriptionForm(context),
            )
          : ListView(
              // Sistem gezinme çubuğunun altında kalmasın.
              padding: EdgeInsets.fromLTRB(16, 8, 16, 96 + MediaQuery.paddingOf(context).bottom),
              children: [
                _SummaryCard(
                  monthly: monthlySubscriptionTotal(subs),
                  yearly: yearlySubscriptionTotal(subs),
                  unusedCount: unused.length,
                  unusedYearly: unusedYearly,
                ),
                const SizedBox(height: 16),
                for (final s in subs) ...[
                  _SubscriptionCard(subscription: s, now: now),
                  const SizedBox(height: 8),
                ],
              ],
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'subscriptions_fab',
        tooltip: 'Abonelik ekle',
        onPressed: () => showSubscriptionForm(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.monthly,
    required this.yearly,
    required this.unusedCount,
    required this.unusedYearly,
  });

  final double monthly;
  final double yearly;
  final int unusedCount;
  final double unusedYearly;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Aylık toplam',
                style: textTheme.bodyMedium?.copyWith(color: Colors.white70)),
            Text(
              formatMoney(monthly),
              style: textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Yılda ${formatMoney(yearly)} ödüyorsun',
              style: textTheme.titleSmall?.copyWith(color: AppColors.accent),
            ),
            if (unusedCount > 0) ...[
              const SizedBox(height: 12),
              Text(
                '💤 $unusedCount abonelik kullanılmıyor olabilir · '
                'iptal edersen yılda ${formatMoney(unusedYearly)} tasarruf',
                style: textTheme.bodySmall?.copyWith(color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SubscriptionCard extends ConsumerWidget {
  const _SubscriptionCard({required this.subscription, required this.now});

  final Subscription subscription;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = subscription;
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final color = Color(s.colorValue);
    final unused = isPossiblyUnused(s, now);
    final account = ref.watch(accountsByIdProvider)[s.accountId];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showSubscriptionForm(context, subscription: s),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(AppIcons.of(s.iconKey), color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.name, style: textTheme.titleSmall),
                        Text(
                          '${s.billingCycle.label} · ${account?.name ?? ''}',
                          style: textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatMoney(s.amount),
                        style: textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        dueText(s.nextPaymentDate, now),
                        style: textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ),
              if (unused) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kullanılmıyor olabilir 💤',
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.lastUsedConfirmedAt == null
                            ? 'Hiç kullanım onayı vermedin.'
                            : '${daysBetween(s.lastUsedConfirmedAt!, now)} gündür kullandığını onaylamadın.',
                        style: textTheme.bodySmall,
                      ),
                      Text(
                        'İptal edersen yılda ${formatMoney(s.yearlyCost)} tasarruf',
                        style: textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          ref.read(subscriptionsProvider.notifier).save(
                                s.copyWith(lastUsedConfirmedAt: DateTime.now()),
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${s.name} kullanımda olarak işaretlendi.')),
                          );
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Hâlâ kullanıyorum'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------------- Form

Future<void> showSubscriptionForm(BuildContext context, {Subscription? subscription}) {
  return showModalBottomSheet(
    context: context,
    // Alt menünün üstünde açılsın.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SubscriptionForm(subscription: subscription),
  );
}

class _SubscriptionForm extends ConsumerStatefulWidget {
  const _SubscriptionForm({this.subscription});

  final Subscription? subscription;

  @override
  ConsumerState<_SubscriptionForm> createState() => _SubscriptionFormState();
}

class _SubscriptionFormState extends ConsumerState<_SubscriptionForm> {
  late final _nameController =
      TextEditingController(text: widget.subscription?.name);
  late final _amountController = TextEditingController(
    text: widget.subscription == null ? '' : amountToInput(widget.subscription!.amount),
  );
  late BillingCycle _cycle = widget.subscription?.billingCycle ?? BillingCycle.monthly;
  late DateTime _nextPayment = widget.subscription?.nextPaymentDate ??
      DateTime.now().add(const Duration(days: 30));
  late String _iconKey = widget.subscription?.iconKey ?? 'subscriptions';
  late int _color = widget.subscription?.colorValue ?? AppColors.palette[5];
  late String? _accountId =
      widget.subscription?.accountId ?? ref.read(accountsProvider).firstOrNull?.id;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  /// Abonelik giderleri için kategori: "Abonelikler" varsa o, yoksa ilk gider kategorisi.
  String? _defaultCategoryId() {
    final expense = ref
        .read(categoriesProvider)
        .where((c) => c.type == TransactionType.expense)
        .toList();
    final subs = expense.where((c) => c.iconKey == 'subscriptions');
    return (subs.isNotEmpty ? subs.first : expense.firstOrNull)?.id;
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final amount = parseAmount(_amountController.text);
    final categoryId = widget.subscription?.categoryId ?? _defaultCategoryId();
    if (name.isEmpty || amount == null || amount <= 0 || _accountId == null || categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ad, tutar ve hesap gerekli.')),
      );
      return;
    }
    final existing = widget.subscription;
    await ref.read(subscriptionsProvider.notifier).save(
          Subscription(
            id: existing?.id ?? newId(),
            name: name,
            amount: amount,
            billingCycle: _cycle,
            nextPaymentDate: _nextPayment,
            categoryId: categoryId,
            accountId: _accountId!,
            iconKey: _iconKey,
            colorValue: _color,
            // Yeni eklenen abonelik zaten kullanılıyor kabul edilir.
            lastUsedConfirmedAt: existing?.lastUsedConfirmedAt ?? DateTime.now(),
          ),
        );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    await ref.read(subscriptionsProvider.notifier).delete(widget.subscription!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.subscription == null ? 'Yeni abonelik' : 'Aboneliği düzenle',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Ad (örn. Müzik Uygulaması)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Tutar',
                prefixText: '${AppConstants.currencySymbol} ',
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<BillingCycle>(
              showSelectedIcon: false,
              segments: [
                for (final c in BillingCycle.values)
                  ButtonSegment(value: c, label: Text(c.label)),
              ],
              selected: {_cycle},
              onSelectionChanged: (s) => setState(() => _cycle = s.first),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event_repeat_rounded),
                title: const Text('Sonraki ödeme'),
                subtitle: Text(formatDate(_nextPayment)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _nextPayment,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now().add(const Duration(days: 800)),
                  );
                  if (picked != null) setState(() => _nextPayment = picked);
                },
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in accounts)
                  ChoiceChip(
                    label: Text(a.name),
                    selected: a.id == _accountId,
                    onSelected: (_) => setState(() => _accountId = a.id),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            IconPicker(
              selected: _iconKey,
              color: Color(_color),
              onChanged: (k) => setState(() => _iconKey = k),
            ),
            const SizedBox(height: 12),
            ColorPicker(selected: _color, onChanged: (c) => setState(() => _color = c)),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: const Text('Kaydet'),
            ),
            if (widget.subscription != null)
              TextButton(
                onPressed: _delete,
                style: TextButton.styleFrom(foregroundColor: AppColors.expense),
                child: const Text('Aboneliği sil'),
              ),
          ],
        ),
      ),
    );
  }
}

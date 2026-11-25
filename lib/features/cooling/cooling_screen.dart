import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_icons.dart';
import '../../core/logic/cooling_logic.dart';
import '../../core/logic/labor_time.dart';
import '../../core/logic/savings_logic.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../data/models/wish_item.dart';
import '../../data/providers.dart';

/// SOĞUMA ODASI: almadan önce bekle, süre dolunca karar ver.
class CoolingScreen extends ConsumerStatefulWidget {
  const CoolingScreen({super.key});

  @override
  ConsumerState<CoolingScreen> createState() => _CoolingScreenState();
}

class _CoolingScreenState extends ConsumerState<CoolingScreen> {
  late final Timer _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Geri sayım her saniye güncellensin.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wishes = ref.watch(wishesProvider);
    final active = activeWishes(wishes);
    final decided = wishes.where((w) => w.status != WishStatus.cooling).toList()
      ..sort((a, b) => (b.decidedAt ?? b.createdAt).compareTo(a.decidedAt ?? a.createdAt));
    final rescued = totalRescued(wishes);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('🧊 Soğuma Odası')),
      body: Stack(
        children: [
          // Buzlu camın arkasında görünen renkli "buz" lekeleri.
          Positioned.fill(child: _IceBackdrop(dark: dark)),
          ListView(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 96 + MediaQuery.paddingOf(context).bottom),
            children: [
              _Glass(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Soğuma Odası sayesinde', style: textTheme.bodyMedium),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: rescued),
                        duration: const Duration(milliseconds: 1200),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => Text(
                          '${formatMoney(v)} kurtardın',
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: dark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Bir şeyi hemen almak yerine buraya ekle; 24-72 saat sonra '
                        'hâlâ istiyorsan al. Çoğu dürtü o süre içinde geçer.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (active.isEmpty)
                _Glass(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text('❄️', style: TextStyle(fontSize: 40)),
                        const SizedBox(height: 8),
                        Text('Soğuyan istek yok', style: textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Canın bir şey çektiğinde + ile ekle.',
                          style: textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final w in active) ...[
                  _WishCard(wish: w, now: _now, onDecide: () => _decide(w)),
                  const SizedBox(height: 12),
                ],
              if (decided.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Geçmiş kararlar', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                _Glass(
                  child: Column(
                    children: [
                      for (final w in decided)
                        ListTile(
                          leading: Text(w.status == WishStatus.skipped ? '💚' : '🛍️',
                              style: const TextStyle(fontSize: 22)),
                          title: Text(w.name),
                          subtitle: Text(w.status == WishStatus.skipped ? 'Vazgeçtin' : 'Aldın'),
                          trailing: Text(
                            formatMoney(w.amount),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: w.status == WishStatus.skipped ? AppColors.income : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'cooling_fab',
        onPressed: () => showWishForm(context),
        icon: const Icon(Icons.ac_unit_rounded),
        label: const Text('İstek ekle'),
      ),
    );
  }

  Future<void> _decide(WishItem wish) async {
    final result = await showModalBottomSheet<_Decision>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _DecisionSheet(wish: wish),
    );
    if (result == null || !mounted) return;

    final now = DateTime.now();
    final wishesNotifier = ref.read(wishesProvider.notifier);
    if (result.bought) {
      await ref.read(transactionsProvider.notifier).save(
            purchaseTransaction(wish, id: newId(), accountId: result.accountId!, now: now),
          );
      await wishesNotifier.save(wish.copyWith(status: WishStatus.bought, decidedAt: now));
      _snack('${wish.name} gider olarak kaydedildi. Güle güle kullan!');
      return;
    }

    await wishesNotifier.save(wish.copyWith(
      status: WishStatus.skipped,
      decidedAt: now,
      rescuedToGoalId: result.goalId,
    ));
    final goal = ref.read(goalsProvider).where((g) => g.id == result.goalId).firstOrNull;
    if (goal != null) {
      final after = goal.savedAmount + wish.amount;
      await ref.read(goalsProvider.notifier).save(goal.copyWith(savedAmount: after));
      final done = reachesGoal(savedBefore: goal.savedAmount, savedAfter: after, target: goal.targetAmount);
      _snack(done
          ? '🎉 ${formatMoney(wish.amount)} ${goal.name} hedefine eklendi ve hedef tamamlandı!'
          : '💚 ${formatMoney(wish.amount)} ${goal.name} hedefine eklendi.');
    } else {
      _snack('💚 ${formatMoney(wish.amount)} kurtardın!');
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

// ----------------------------------------------------------------- Cam kart

class _Glass extends StatelessWidget {
  const _Glass({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppConstants.radius + 4),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radius + 4),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [Colors.white.withValues(alpha: 0.12), Colors.white.withValues(alpha: 0.04)]
                  : [Colors.white.withValues(alpha: 0.75), Colors.white.withValues(alpha: 0.45)],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: dark ? 0.18 : 0.8)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _IceBackdrop extends StatelessWidget {
  const _IceBackdrop({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    Widget blob(Alignment a, double size, Color c) => Align(
          alignment: a,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.withValues(alpha: dark ? 0.35 : 0.45),
            ),
          ),
        );
    return Stack(
      children: [
        blob(const Alignment(-1.2, -0.9), 260, const Color(0xFF38BDF8)),
        blob(const Alignment(1.3, -0.2), 220, const Color(0xFF2DD4BF)),
        blob(const Alignment(-0.9, 0.6), 200, const Color(0xFF818CF8)),
        blob(const Alignment(1.1, 1.1), 240, const Color(0xFF0EA5E9)),
      ],
    );
  }
}

class _WishCard extends ConsumerWidget {
  const _WishCard({required this.wish, required this.now, required this.onDecide});

  final WishItem wish;
  final DateTime now;
  final VoidCallback onDecide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final category = ref.watch(categoriesByIdProvider)[wish.categoryId];
    final wage = ref.watch(settingsProvider).hourlyWage;
    final labor = laborTimeFor(wish.amount, wage);
    final ready = isReadyToDecide(wish, now);
    final left = remainingCooling(wish, now);
    final progress = coolingProgress(wish, now);
    final ice = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF7DD3FC)
        : const Color(0xFF0284C7);

    String two(int n) => n.toString().padLeft(2, '0');
    final countdown = '${two(left.inHours)}:${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}';

    return _Glass(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppIcons.of(category?.iconKey ?? ''), color: Color(category?.colorValue ?? 0xFF64748B)),
                const SizedBox(width: 10),
                Expanded(child: Text(wish.name, style: textTheme.titleMedium)),
                Text(formatMoney(wish.amount), style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            if (labor != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('⏱ ${formatLaborTime(labor)} çalışma', style: textTheme.bodySmall),
              ),
            const SizedBox(height: 14),
            if (ready) ...[
              Text('Soğuma bitti. Hâlâ istiyor musun?',
                  style: textTheme.titleSmall?.copyWith(color: ice, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onDecide,
                  icon: const Icon(Icons.how_to_vote_rounded),
                  label: const Text('Karar ver'),
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Icon(Icons.ac_unit_rounded, color: ice, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    countdown,
                    style: textTheme.headlineSmall?.copyWith(
                      color: ice,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  Text('${wish.coolingHours} saatlik soğuma', style: textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  color: ice,
                  backgroundColor: ice.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: onDecide, child: const Text('Beklemeden karar ver')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- Karar

class _Decision {
  const _Decision.bought(this.accountId)
      : bought = true,
        goalId = null;
  const _Decision.skipped(this.goalId)
      : bought = false,
        accountId = null;

  final bool bought;
  final String? accountId;
  final String? goalId;
}

class _DecisionSheet extends ConsumerStatefulWidget {
  const _DecisionSheet({required this.wish});

  final WishItem wish;

  @override
  ConsumerState<_DecisionSheet> createState() => _DecisionSheetState();
}

class _DecisionSheetState extends ConsumerState<_DecisionSheet> {
  late String? _accountId = ref.read(accountsProvider).firstOrNull?.id;
  String? _goalId;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accounts = ref.watch(accountsProvider);
    final goals = ref.watch(goalsProvider).where((g) => !g.isCompleted).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${widget.wish.name} · ${formatMoney(widget.wish.amount)}', style: textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('Hâlâ istiyor musun?', style: textTheme.bodyLarge),
            const SizedBox(height: 20),
            Text('💚 Vazgeçtim: parayı kumbaraya aktar', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Hiçbirine'),
                  selected: _goalId == null,
                  onSelected: (_) => setState(() => _goalId = null),
                ),
                for (final g in goals)
                  ChoiceChip(
                    label: Text('${g.emoji ?? '🎯'} ${g.name}'),
                    selected: _goalId == g.id,
                    onSelected: (_) => setState(() => _goalId = g.id),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.income,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => Navigator.pop(context, _Decision.skipped(_goalId)),
              icon: const Icon(Icons.savings_rounded),
              label: Text('Vazgeçtim, ${formatMoney(widget.wish.amount)} kurtar'),
            ),
            const SizedBox(height: 24),
            Text('🛍️ Aldım: gider olarak kaydet', style: textTheme.titleSmall),
            const SizedBox(height: 8),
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
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: _accountId == null ? null : () => Navigator.pop(context, _Decision.bought(_accountId)),
              icon: const Icon(Icons.shopping_bag_rounded),
              label: const Text('Aldım'),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- Ekleme formu

Future<void> showWishForm(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _WishForm(),
  );
}

class _WishForm extends ConsumerStatefulWidget {
  const _WishForm();

  @override
  ConsumerState<_WishForm> createState() => _WishFormState();
}

class _WishFormState extends ConsumerState<_WishForm> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  String? _categoryId;
  int _hours = 48;

  /// Varsayılan: abonelik dışındaki ilk gider kategorisi (yoksa ilki).
  String? _defaultCategoryId(Iterable<Category> categories) =>
      categories.where((c) => c.iconKey != 'subscriptions').firstOrNull?.id ??
      categories.firstOrNull?.id;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final amount = parseAmount(_amount.text);
    final categories = ref.read(categoriesProvider).where((c) => c.type == TransactionType.expense);
    final categoryId = _categoryId ?? _defaultCategoryId(categories);
    if (name.isEmpty || amount == null || amount <= 0 || categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('İsim ve geçerli bir tutar girin.')),
      );
      return;
    }
    await ref.read(wishesProvider.notifier).save(WishItem(
          id: newId(),
          name: name,
          amount: amount,
          categoryId: categoryId,
          createdAt: DateTime.now(),
          coolingHours: _hours,
        ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final categories =
        ref.watch(categoriesProvider).where((c) => c.type == TransactionType.expense).toList();
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🧊 Soğumaya bırak', style: textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Ne almak istiyorsun?'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Tutar',
                prefixText: '${AppConstants.currencySymbol} ',
              ),
            ),
            const SizedBox(height: 16),
            Text('Kategori', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in categories)
                  ChoiceChip(
                    avatar: Icon(AppIcons.of(c.iconKey), size: 18, color: Color(c.colorValue)),
                    label: Text(c.name),
                    selected: (_categoryId ?? _defaultCategoryId(categories)) == c.id,
                    onSelected: (_) => setState(() => _categoryId = c.id),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Soğuma süresi', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final h in coolingOptions) ButtonSegment(value: h, label: Text('$h saat')),
              ],
              selected: {_hours},
              onSelectionChanged: (s) => setState(() => _hours = s.first),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              child: const Text('Soğumaya bırak'),
            ),
          ],
        ),
      ),
    );
  }
}

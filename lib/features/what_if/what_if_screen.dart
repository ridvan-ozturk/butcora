import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_icons.dart';
import '../../core/logic/labor_time.dart';
import '../../core/logic/what_if.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/providers.dart';
import '../home/widgets/health_score_card.dart' show scoreColor;

/// "YA OLSAYDI?" simülatörü. Yalnızca hesaplar, hiçbir veriyi değiştirmez.
class WhatIfScreen extends ConsumerStatefulWidget {
  const WhatIfScreen({super.key});

  @override
  ConsumerState<WhatIfScreen> createState() => _WhatIfScreenState();
}

class _WhatIfScreenState extends ConsumerState<WhatIfScreen> {
  final Set<String> _disabled = {};
  final Map<String, double> _cuts = {};

  void _reset() => setState(() {
        _disabled.clear();
        _cuts.clear();
      });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final transactions = ref.watch(transactionsProvider);
    final subscriptions = ref.watch(subscriptionsProvider).where((s) => s.isActive).toList();
    final categories = ref.watch(categoriesByIdProvider);
    final baselines = categoryBaselines(transactions, subscriptions, now).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final result = simulateWhatIf(
      transactions: transactions,
      budgets: ref.watch(budgetsProvider),
      subscriptions: ref.watch(subscriptionsProvider),
      goals: ref.watch(goalsProvider),
      categoryNames: {for (final c in categories.values) c.id: c.name},
      hourlyWage: ref.watch(settingsProvider).hourlyWage,
      disabledSubscriptionIds: _disabled,
      categoryCuts: _cuts,
      now: now,
    );

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ya Olsaydı?'),
        actions: [
          if (result.hasChange)
            TextButton(onPressed: _reset, child: const Text('Sıfırla')),
        ],
      ),
      body: subscriptions.isEmpty && baselines.isEmpty
          ? const EmptyState(
              icon: Icons.science_rounded,
              title: 'Simüle edilecek veri yok',
              message: 'Son 30 günde harcama veya aktif abonelik olunca burada senaryo kurabilirsin.',
            )
          : Column(
              children: [
                _ResultCard(result: result),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                        16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
                    children: [
                      Text(
                        'Değişiklikler yalnızca simülasyondur; verilerin değişmez.',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => context.push(
                          '/future',
                          extra: WhatIfScenario(
                            monthlySaving: result.monthlySaving,
                            cancelledSubscriptionIds: {..._disabled},
                          ),
                        ),
                        icon: const Text('🔭'),
                        label: Text(result.hasChange
                            ? 'Bu senaryoyla 10 yıl sonrasını gör'
                            : 'Gelecekteki Sen: 1, 5, 10 yıl'),
                      ),
                      if (subscriptions.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text('Abonelikler', style: textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (final s in subscriptions)
                                SwitchListTile(
                                  secondary: Icon(AppIcons.of(s.iconKey), color: Color(s.colorValue)),
                                  title: Text(s.name),
                                  subtitle: Text(
                                    _disabled.contains(s.id)
                                        ? 'İptal edildi · ayda ${formatMoney(s.monthlyCost)} tasarruf'
                                        : '${formatMoney(s.monthlyCost)} / ay',
                                  ),
                                  value: !_disabled.contains(s.id),
                                  onChanged: (keep) => setState(() {
                                    keep ? _disabled.remove(s.id) : _disabled.add(s.id);
                                  }),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (baselines.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text('Kategoriler (son 30 gün)', style: textTheme.titleMedium),
                        const SizedBox(height: 8),
                        for (final entry in baselines)
                          _CategorySlider(
                            name: categories[entry.key]?.name ?? 'Kategori',
                            iconKey: categories[entry.key]?.iconKey ?? '',
                            color: Color(categories[entry.key]?.colorValue ?? 0xFF64748B),
                            baseline: entry.value,
                            cut: _cuts[entry.key] ?? 0,
                            onChanged: (v) => setState(() {
                              v == 0 ? _cuts.remove(entry.key) : _cuts[entry.key] = v;
                            }),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final WhatIfResult result;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const white = Colors.white;
    final labor = result.yearlyLabor;
    final goals = result.goals.where((g) => g.daysAfter != null).toList();

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Aylık tasarruf', style: textTheme.bodySmall?.copyWith(color: Colors.white70)),
                      _AnimatedMoney(
                        value: result.monthlySaving,
                        style: textTheme.headlineSmall?.copyWith(color: white, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Yılda ${formatMoney(result.yearlySaving)}',
                        style: textTheme.titleSmall?.copyWith(color: AppColors.accent),
                      ),
                    ],
                  ),
                ),
                _ScoreChange(before: result.scoreBefore, after: result.scoreAfter),
              ],
            ),
            if (result.hasChange) ...[
              const SizedBox(height: 10),
              if (labor != null)
                Text(
                  '⏱ Yılda ${formatHours(labor)} saat daha az çalışman yeterli',
                  style: textTheme.bodyMedium?.copyWith(color: white),
                ),
              for (final g in goals.take(2))
                Text(
                  '${g.goal.emoji ?? '🎯'} ${g.goal.name}: ${_goalText(g)}',
                  style: textTheme.bodyMedium?.copyWith(color: white),
                ),
            ] else
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Bir aboneliği kapat veya bir kategoriyi azalt, etkisini anında gör.',
                  style: textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _goalText(GoalImpact g) {
    final earlier = g.daysEarlier;
    if (earlier != null) return earlier == 0 ? 'değişmez' : '$earlier gün erken';
    return '${g.daysAfter} günde ulaşırsın';
  }
}

class _ScoreChange extends StatelessWidget {
  const _ScoreChange({required this.before, required this.after});

  final int before;
  final int after;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final changed = after != before;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text('Sağlık skoru', style: textTheme.labelSmall?.copyWith(color: Colors.white70)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$before', style: textTheme.titleLarge?.copyWith(color: Colors.white)),
              if (changed) ...[
                const Icon(Icons.arrow_forward_rounded, color: Colors.white70, size: 18),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: before.toDouble(), end: after.toDouble()),
                  duration: const Duration(milliseconds: 500),
                  builder: (context, v, _) => Text(
                    '${v.round()}',
                    style: textTheme.titleLarge?.copyWith(
                      color: Color.lerp(Colors.white, scoreColor(after), 0.6),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedMoney extends StatelessWidget {
  const _AnimatedMoney({required this.value, this.style});

  final double value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: const Duration(milliseconds: 400),
      builder: (context, v, _) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(formatMoney(v), style: style),
      ),
    );
  }
}

class _CategorySlider extends StatelessWidget {
  const _CategorySlider({
    required this.name,
    required this.iconKey,
    required this.color,
    required this.baseline,
    required this.cut,
    required this.onChanged,
  });

  final String name;
  final String iconKey;
  final Color color;
  final double baseline;
  final double cut;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          children: [
            Row(
              children: [
                Icon(AppIcons.of(iconKey), color: color, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(name, style: textTheme.titleSmall)),
                Text(
                  cut == 0
                      ? formatMoney(baseline)
                      : '%${(cut * 100).round()} azalt · ${formatMoney(baseline * cut)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: cut == 0 ? null : AppColors.income,
                    fontWeight: cut == 0 ? null : FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            Slider(
              value: cut,
              divisions: 20,
              label: '%${(cut * 100).round()}',
              activeColor: color,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

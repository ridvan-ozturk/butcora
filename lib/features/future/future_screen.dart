import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/logic/future_projection.dart';
import '../../core/logic/labor_time.dart';
import '../../core/utils/formatters.dart';
import '../../data/providers.dart';

/// GELECEKTEKİ SEN: bugünkü alışkanlıklarla 1, 5 ve 10 yıl sonra.
class FutureScreen extends ConsumerStatefulWidget {
  const FutureScreen({
    super.key,
    this.extraMonthlySaving = 0,
    this.cancelledSubscriptionIds = const {},
  });

  /// "Ya Olsaydı?" simülatöründen gelen aylık ek tasarruf.
  final double extraMonthlySaving;

  /// "Ya Olsaydı?" senaryosunda kapatılan abonelikler.
  final Set<String> cancelledSubscriptionIds;

  @override
  ConsumerState<FutureScreen> createState() => _FutureScreenState();
}

class _FutureScreenState extends ConsumerState<FutureScreen> {
  late bool _withScenario = widget.extraMonthlySaving > 0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final wage = ref.watch(settingsProvider).hourlyWage;

    FutureProjection project(double extra, Set<String> cancelled) => projectFuture(
          transactions: ref.watch(transactionsProvider),
          subscriptions: ref.watch(subscriptionsProvider),
          goals: ref.watch(goalsProvider),
          startBalance: ref.watch(totalBalanceProvider),
          now: now,
          extraMonthlySaving: extra,
          cancelledSubscriptionIds: cancelled,
        );
    final base = project(0, const {});
    final p = _withScenario
        ? project(widget.extraMonthlySaving, widget.cancelledSubscriptionIds)
        : base;

    return Scaffold(
      appBar: AppBar(title: const Text('🔭 Gelecekteki Sen')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          Text(
            'Son 90 günün ortalamasıyla aylık ${formatMoney(p.averages.income)} gelir, '
            '${formatMoney(p.averages.expense)} gider. Bu gidişle her ay '
            '${p.isSaving ? '${formatMoney(p.monthlySaving)} biriktiriyorsun' : p.monthlySaving == 0 ? 'birikimin değişmiyor' : '${formatMoney(-p.monthlySaving)} eksiye düşüyorsun'}.',
            style: textTheme.bodyMedium,
          ),
          if (widget.extraMonthlySaving > 0) ...[
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                secondary: const Text('🧪', style: TextStyle(fontSize: 22)),
                title: const Text('"Ya Olsaydı?" senaryosuyla'),
                subtitle: Text('Ayda +${formatMoney(widget.extraMonthlySaving)} tasarruf'),
                value: _withScenario,
                onChanged: (v) => setState(() => _withScenario = v),
              ),
            ),
          ],
          const SizedBox(height: 12),
          for (var i = 0; i < p.years.length; i++) ...[
            _YearCard(
              projection: p.years[i],
              baseline: base.years[i],
              showDiff: _withScenario,
              wage: wage,
              gradient: const [
                [Color(0xFF0F766E), Color(0xFF0EA5E9)],
                [Color(0xFF6366F1), Color(0xFF0F766E)],
                [Color(0xFFF59E0B), Color(0xFFEC4899)],
              ][i],
            ),
            const SizedBox(height: 12),
          ],
          if (p.goals.isNotEmpty) ...[
            Text('Kumbara hedeflerin', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Biriken para hedeflere sırayla gider (tarihi yakın olan önce).',
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (final g in p.goals)
                    ListTile(
                      leading: Text(g.goal.emoji ?? '🎯', style: const TextStyle(fontSize: 24)),
                      title: Text(g.goal.name),
                      subtitle: Text(g.reachedAt == null
                          ? 'Bu gidişle ulaşılamıyor'
                          : '${formatMonth(g.reachedAt!)} civarında'),
                      trailing: g.reachedAt == null
                          ? const Icon(Icons.hourglass_disabled_rounded, color: AppColors.expense)
                          : const Icon(Icons.flag_rounded, color: AppColors.income),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Tahmindir: bugünün fiyatlarıyla hesaplanır; enflasyon ve faiz dahil değildir.',
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _YearCard extends StatelessWidget {
  const _YearCard({
    required this.projection,
    required this.baseline,
    required this.showDiff,
    required this.wage,
    required this.gradient,
  });

  final YearProjection projection;
  final YearProjection baseline;
  final bool showDiff;
  final double? wage;
  final List<Color> gradient;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final y = projection;
    final diff = y.savings - baseline.savings;
    final subsLabor = laborTimeFor(y.subscriptionCost, wage);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.radius + 4),
        gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${y.years} yıl sonra', style: textTheme.titleMedium?.copyWith(color: Colors.white70)),
            const SizedBox(height: 4),
            TweenAnimationBuilder<double>(
              tween: Tween(end: y.savings),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatMoney(v),
                  style: textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            Text('toplam birikim', style: textTheme.bodySmall?.copyWith(color: Colors.white70)),
            if (showDiff && diff > 0)
              Text(
                'Senaryo sayesinde +${formatMoney(diff)}',
                style: textTheme.titleSmall?.copyWith(color: const Color(0xFFFDE68A), fontWeight: FontWeight.w600),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _Fact('🎯 Tamamlanan hedef', '${y.goalsReached}'),
                _Fact('📡 Aboneliklere', formatMoney(y.subscriptionCost)),
                if (subsLabor != null) _Fact('⏱ Abonelik emeği', '${formatHours(subsLabor)} saat'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.bodySmall?.copyWith(color: Colors.white70)),
        Text(value, style: textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

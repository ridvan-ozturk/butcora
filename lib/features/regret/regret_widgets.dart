import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_icons.dart';
import '../../core/logic/fixed_costs.dart';
import '../../core/logic/regret_logic.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';

// ---------------------------------------------------------------- Provider'lar

final fixedCategoryIdsProvider = Provider<Set<String>>((ref) {
  return fixedCategoryIds(ref.watch(categoriesProvider), ref.watch(subscriptionsProvider));
});

/// Cevap bekleyen pişmanlık soruları.
final pendingRegretsProvider = Provider<List<Transaction>>((ref) {
  return pendingRegretChecks(
    ref.watch(transactionsProvider),
    threshold: ref.watch(settingsProvider).effectiveRegretThreshold,
    fixedIds: ref.watch(fixedCategoryIdsProvider),
    now: DateTime.now(),
  );
});

/// Bildirimi kurulacak (henüz 3 günü dolmamış) sorular.
final upcomingRegretsProvider = Provider<List<Transaction>>((ref) {
  return upcomingRegretChecks(
    ref.watch(transactionsProvider),
    threshold: ref.watch(settingsProvider).effectiveRegretThreshold,
    fixedIds: ref.watch(fixedCategoryIdsProvider),
    now: DateTime.now(),
  );
});

final regretAnalysisProvider = Provider<RegretAnalysis>((ref) {
  return analyzeRegrets(
    ref.watch(transactionsProvider),
    categoryNames: {for (final c in ref.watch(categoriesProvider)) c.id: c.name},
  );
});

Future<void> answerRegret(WidgetRef ref, Transaction t, RegretAnswer answer) {
  return ref.read(transactionsProvider.notifier).save(t.copyWith(regret: answer));
}

// -------------------------------------------------------------- Soru kartı

/// "Giyim harcamandan (₺850,00) memnun musun?" + 👍 😐 👎
/// (Tutara "-lik" eki getirilmez: ek sayının okunuşuna göre değişir.)
class RegretQuestion extends ConsumerWidget {
  const RegretQuestion({super.key, required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final category = ref.watch(categoriesByIdProvider)[transaction.categoryId];
    final t = transaction;
    final days = DateTime.now().difference(t.date).inDays;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.of(category?.iconKey ?? ''), size: 20, color: Color(category?.colorValue ?? 0xFF64748B)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "${category?.name ?? 'Bu'} harcamandan (${formatMoney(t.amount)}) memnun musun?",
                  style: textTheme.titleSmall,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 28, top: 2),
            child: Text(
              [
                '$days gün önce',
                if (t.note != null && t.note!.isNotEmpty) t.note!,
                if (t.mood != null) '${t.mood!.emoji} ${t.mood!.label}',
              ].join(' · '),
              style: textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final a in RegretAnswer.values) ...[
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                      foregroundColor: switch (a) {
                        RegretAnswer.worth => AppColors.income,
                        RegretAnswer.unsure => null,
                        RegretAnswer.regret => AppColors.expense,
                      },
                    ),
                    onPressed: () async {
                      await answerRegret(ref, t, a);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(
                          content: Text('${a.emoji} ${a.label} olarak kaydedildi.'),
                          duration: const Duration(seconds: 2),
                        ));
                    },
                    child: FittedBox(child: Text('${a.emoji} ${a.label}')),
                  ),
                ),
                if (a != RegretAnswer.values.last) const SizedBox(width: 6),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Ana Sayfa: "Bekleyen değerlendirmeler" (en fazla 2 soru).
class PendingRegretsCard extends ConsumerWidget {
  const PendingRegretsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingRegretsProvider);
    if (pending.isEmpty) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('😬', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Bekleyen değerlendirmeler', style: textTheme.titleMedium)),
                  if (pending.length > 2)
                    TextButton(
                      onPressed: () => context.push('/regret'),
                      child: Text('Tümü (${pending.length})'),
                    ),
                ],
              ),
              for (final t in pending.take(2)) RegretQuestion(key: ValueKey(t.id), transaction: t),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bildirimden açılan sayfa: tüm bekleyen sorular.
class RegretScreen extends ConsumerWidget {
  const RegretScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingRegretsProvider);
    final threshold = ref.watch(settingsProvider).effectiveRegretThreshold;
    return Scaffold(
      appBar: AppBar(title: const Text('😬 Pişmanlık testi')),
      body: pending.isEmpty
          ? EmptyState(
              icon: Icons.verified_rounded,
              title: 'Bekleyen değerlendirme yok',
              message: '${formatMoney(threshold)} üstündeki harcamalarını 3 gün sonra '
                  'soracağız; sonuçları İstatistik\'te görürsün.',
            )
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
              children: [
                Text(
                  'Büyük harcamalarından memnun musun? Cevapların, hangi kategoride ve '
                  'hangi ruh halinde pişman olduğunu gösterecek.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                for (final t in pending)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: RegretQuestion(key: ValueKey(t.id), transaction: t),
                    ),
                  ),
              ],
            ),
    );
  }
}

// --------------------------------------------------------- İstatistik kartı

class RegretStatsCard extends ConsumerWidget {
  const RegretStatsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = ref.watch(regretAnalysisProvider);
    final categories = ref.watch(categoriesByIdProvider);
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final rows = analysis.byCategory.where((s) => s.answered >= minAnswersForInsight).take(5).toList();
    final insights = [?analysis.categoryInsight, ?analysis.moodInsight];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pişmanlık analizi', style: textTheme.titleMedium),
            Text(
              analysis.answeredCount == 0
                  ? 'Henüz değerlendirme yok'
                  : '${analysis.answeredCount} değerlendirme · genel pişmanlık %${(analysis.overallRatio * 100).round()}',
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (insights.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.expense.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final i in insights)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text('👎 $i', style: textTheme.bodyMedium),
                      ),
                  ],
                ),
              ),
            ],
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Büyük harcamalarından 3 gün sonra "memnun musun?" diye soracağız. '
                  'Cevapladıkça burada kategori bazında pişmanlık oranın görünecek.',
                  style: textTheme.bodySmall,
                ),
              )
            else ...[
              const SizedBox(height: 12),
              for (final s in rows) ...[
                Row(
                  children: [
                    Expanded(child: Text(categories[s.key]?.name ?? 'Kategori')),
                    Text(
                      '%${(s.ratio * 100).round()} pişman · ${s.answered} cevap',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: s.ratio,
                    minHeight: 8,
                    color: Color.lerp(AppColors.accent, AppColors.expense, s.ratio),
                    backgroundColor: scheme.outlineVariant.withValues(alpha: 0.35),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

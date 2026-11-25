import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/privacy.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/providers.dart';
import '../transactions/widgets/transaction_tile.dart';
import '../regret/regret_widgets.dart';
import 'home_providers.dart';
import 'widgets/cooling_summary_card.dart';
import 'widgets/forecast_card.dart';
import 'widgets/quick_entry_bar.dart';
import 'widgets/health_score_card.dart';
import 'widgets/subscription_radar_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final total = ref.watch(totalBalanceProvider);
    final summary = ref.watch(currentMonthSummaryProvider);
    final recent = ref.watch(transactionsProvider).take(5).toList();
    final streak = ref.watch(recordStreakProvider);
    final wrap = ref.watch(monthlyWrapProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: const [PrivacyToggleButton(), SizedBox(width: 4)],
      ),
      body: ListView(
        // Alttaki boşluk "İşlem ekle" düğmesi son kartı örtmesin diye.
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          _StreakBadge(streak: streak),
          const SizedBox(height: 12),
          const QuickEntryBar(),
          const SizedBox(height: 12),
          const HealthScoreCard(),
          const SizedBox(height: 12),
          if (wrap.hasEnoughData) ...[
            _WrappedCard(monthLabel: wrap.monthLabel),
            const SizedBox(height: 12),
          ],
          Card(
            color: AppColors.primary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Toplam bakiye',
                    style: textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatMoney(total),
                    style: textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    formatMonth(DateTime.now()),
                    style: textTheme.bodySmall?.copyWith(color: AppColors.accent),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryItem(
                          label: 'Gelir',
                          amount: summary.income,
                          icon: Icons.south_west_rounded,
                        ),
                      ),
                      Expanded(
                        child: _SummaryItem(
                          label: 'Gider',
                          amount: summary.expense,
                          icon: Icons.north_east_rounded,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const PendingRegretsCard(),
          const CoolingSummaryCard(),
          const ForecastCard(),
          const SizedBox(height: 12),
          const SubscriptionRadarCard(),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text('Son işlemler', style: textTheme.titleMedium),
              ),
              TextButton(
                onPressed: () => context.go('/transactions'),
                child: const Text('Tümü'),
              ),
            ],
          ),
          if (recent.isEmpty)
            const Card(
              child: EmptyState(
                icon: Icons.receipt_long_rounded,
                title: 'Henüz işlem yok',
                message: 'Sağ alttaki + ile ilk işlemini ekle.',
              ),
            )
          else
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final t in recent)
                    TransactionTile(
                      transaction: t,
                      onTap: () => context.push('/transaction/${t.id}'),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 80),
        ],
      ),
      // Klavye açıkken (hızlı giriş) Kaydet düğmesinin üstüne binmesin.
      floatingActionButton: MediaQuery.viewInsetsOf(context).bottom > 0
          ? null
          : FloatingActionButton.extended(
              heroTag: 'home_fab',
              onPressed: () => context.push('/transaction/new'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('İşlem ekle'),
            ),
    );
  }
}

/// "🎁 Kasım Özetin hazır" kartı.
class _WrappedCard extends StatelessWidget {
  const _WrappedCard({required this.monthLabel});

  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      borderRadius: BorderRadius.circular(AppConstants.radius),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6366F1), Color(0xFFEC4899), AppColors.accent],
          ),
        ),
        child: InkWell(
          onTap: () => context.push('/wrapped'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text('🎁', style: TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$monthLabel Özetin hazır',
                        style: textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Ayın hikâyesini izle ve paylaş',
                        style: textTheme.bodySmall?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "🔥 3 gün üst üste kayıt" rozeti.
class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final active = streak > 0;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: active ? 0.18 : 0.08),
          borderRadius: BorderRadius.circular(AppConstants.radius),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.5)),
        ),
        child: Text(
          active
              ? '🔥 $streak gün üst üste kayıt'
              : '🔥 Bugün bir kayıt gir, seriyi başlat',
          style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.amount,
    required this.icon,
  });

  final String label;
  final double amount;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.white70),
        const SizedBox(width: 6),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.bodySmall?.copyWith(color: Colors.white70),
              ),
              FittedBox(
                child: Text(
                  formatMoney(amount),
                  style: textTheme.titleSmall?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

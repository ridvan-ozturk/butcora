import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/logic/subscription_logic.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/providers.dart';
import '../../subscriptions/subscriptions_screen.dart';

/// Ana Sayfa'daki ABONELİK RADARI özeti.
class SubscriptionRadarCard extends ConsumerWidget {
  const SubscriptionRadarCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subs = ref.watch(subscriptionsProvider).where((s) => s.isActive).toList();
    final now = DateTime.now();
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final unused = subs.where((s) => isPossiblyUnused(s, now)).length;
    final next = subs.isEmpty ? null : subs.first; // ödeme tarihine göre sıralı

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/subscriptions'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.radar_rounded, color: scheme.primary),
                  const SizedBox(width: 8),
                  Text('Abonelik Radarı', style: textTheme.titleMedium),
                  const Spacer(),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 8),
              if (subs.isEmpty)
                Text('Henüz abonelik eklemedin.', style: textTheme.bodyMedium)
              else ...[
                Text(
                  '${formatMoney(monthlySubscriptionTotal(subs))} / ay',
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  'Yılda ${formatMoney(yearlySubscriptionTotal(subs))} ödüyorsun',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (next != null)
                      Chip(
                        avatar: const Icon(Icons.event_rounded, size: 18),
                        label: Text('${next.name}: ${dueText(next.nextPaymentDate, now)}'),
                      ),
                    if (unused > 0)
                      Chip(
                        backgroundColor: AppColors.warning.withValues(alpha: 0.15),
                        label: Text('💤 $unused kullanılmıyor olabilir'),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/logic/cooling_logic.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/providers.dart';

/// Ana Sayfa'daki Soğuma Odası özeti.
class CoolingSummaryCard extends ConsumerWidget {
  const CoolingSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishes = ref.watch(wishesProvider);
    if (wishes.isEmpty) return const SizedBox.shrink();
    final now = DateTime.now();
    final active = activeWishes(wishes);
    final ready = active.where((w) => isReadyToDecide(w, now)).length;
    final cooling = active.length - ready;
    final rescued = totalRescued(wishes);
    final textTheme = Theme.of(context).textTheme;
    final ice = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF7DD3FC)
        : const Color(0xFF0284C7);

    final parts = [
      if (ready > 0) '$ready karar bekliyor',
      if (cooling > 0) '$cooling istek soğuyor',
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/cooling'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text('🧊', style: TextStyle(fontSize: 30)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Soğuma Odası', style: textTheme.titleMedium),
                      Text(
                        '${formatMoney(rescued)} kurtardın',
                        style: textTheme.titleSmall?.copyWith(color: ice, fontWeight: FontWeight.w700),
                      ),
                      if (parts.isNotEmpty) Text(parts.join(' · '), style: textTheme.bodySmall),
                    ],
                  ),
                ),
                if (ready > 0)
                  Badge(
                    label: Text('$ready'),
                    child: const Icon(Icons.how_to_vote_rounded),
                  )
                else
                  const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

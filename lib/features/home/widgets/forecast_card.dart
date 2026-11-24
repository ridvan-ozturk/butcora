import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/logic/month_end_forecast.dart';
import '../../../core/utils/formatters.dart';
import '../home_providers.dart';

/// AY SONU TAHMİNİ kartı.
class ForecastCard extends ConsumerWidget {
  const ForecastCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(monthEndForecastProvider);
    final textTheme = Theme.of(context).textTheme;

    final (color, icon, headline) = switch (f.status) {
      ForecastStatus.comfortable => (
          AppColors.income,
          Icons.sentiment_satisfied_alt_rounded,
          'Rahatsın',
        ),
      ForecastStatus.warning => (
          AppColors.warning,
          Icons.warning_amber_rounded,
          'Dikkat',
        ),
      ForecastStatus.negative => (
          AppColors.expense,
          Icons.trending_down_rounded,
          'Ay sonunda ${formatMoney(-f.projectedNet)} eksidesin',
        ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Ay sonu tahmini', style: textTheme.titleMedium),
                const Spacer(),
                Icon(icon, color: color),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              headline,
              style: textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (f.status != ForecastStatus.negative)
              Text(
                'Bu gidişle ayı ${formatMoney(f.projectedNet)} artıda kapatırsın.',
                style: textTheme.bodyMedium,
              ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: f.income <= 0
                    ? 1
                    : (f.projectedExpense / f.income).clamp(0, 1),
                minHeight: 8,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _Fact('Günlük ortalama', formatMoney(f.dailyAverage)),
                _Fact('Kalan gün', '${f.remainingDays}'),
                _Fact('Tahmini gider', formatMoney(f.projectedExpense)),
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
        Text(label, style: textTheme.bodySmall),
        Text(value, style: textTheme.titleSmall),
      ],
    );
  }
}

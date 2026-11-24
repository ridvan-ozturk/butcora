import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/logic/labor_time.dart';
import '../../core/logic/mood_insight.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/month_selector.dart';
import '../../data/calculations.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../regret/regret_widgets.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  DateTime _month = monthStart(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider);
    final categories = ref.watch(categoriesByIdProvider);
    final totals = monthTotals(transactions, _month);
    final byCategory = expensesByCategory(transactions, _month).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: const Text('İstatistik')),
      body: transactions.isEmpty
          ? const EmptyState(
              icon: Icons.insights_rounded,
              title: 'Grafikler için veri yok',
              message: 'İşlem ekledikçe harcama dağılımın ve aylık trendin burada görünecek.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              children: [
                MonthSelector(
                  month: _month,
                  onChanged: (m) => setState(() => _month = m),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _TotalTile(
                        label: 'Gelir',
                        amount: totals.income,
                        color: AppColors.income,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TotalTile(
                        label: 'Gider',
                        amount: totals.expense,
                        color: AppColors.expense,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TotalTile(
                        label: 'Net',
                        amount: totals.income - totals.expense,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _LaborCard(month: _month, expense: totals.expense),
                const SizedBox(height: 16),
                _CategoryPieCard(entries: byCategory, categories: categories),
                const SizedBox(height: 16),
                _SixMonthBarCard(transactions: transactions, endMonth: _month),
                const SizedBox(height: 16),
                // Duygu analizi seçili aydan bağımsız: son 90 gün.
                _MoodCard(
                  analysis: analyzeMoods(
                    transactions,
                    from: DateTime.now().subtract(const Duration(days: 90)),
                  ),
                ),
                const SizedBox(height: 16),
                const RegretStatsCard(),
              ],
            ),
    );
  }
}

class _TotalTile extends StatelessWidget {
  const _TotalTile({required this.label, required this.amount, required this.color});

  final String label;
  final double amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(
                formatMoney(amount),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- Emek saati

class _LaborCard extends ConsumerWidget {
  const _LaborCard({required this.month, required this.expense});

  final DateTime month;
  final double expense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final wage = ref.watch(settingsProvider).hourlyWage;
    final isThisMonth = isSameMonth(month, DateTime.now());
    final period = isThisMonth ? 'Bu ay' : '${formatMonth(month)} ayında';
    final duration = laborTimeFor(expense, wage);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const CircleAvatar(
          backgroundColor: Color(0x22F59E0B),
          child: Text('⏱', style: TextStyle(fontSize: 20)),
        ),
        title: Text(
          wage == null
              ? 'Emek saatini görmek için saatlik ücretini gir'
              : duration == null
                  ? '$period henüz harcama yok'
                  : '$period harcamaların için ${formatHours(duration)} saat çalıştın',
          style: textTheme.titleSmall,
        ),
        subtitle: wage == null
            ? null
            : Text(
                'Saatlik ücret: ${formatMoney(wage)} · '
                'yaklaşık ${(duration?.inMinutes ?? 0) ~/ 60 ~/ 9} iş günü',
              ),
        trailing: wage == null ? const Icon(Icons.chevron_right_rounded) : null,
        onTap: wage == null ? () => context.push('/settings') : null,
      ),
    );
  }
}

// ------------------------------------------------------------ Pasta grafik

class _CategoryPieCard extends StatefulWidget {
  const _CategoryPieCard({required this.entries, required this.categories});

  final List<MapEntry<String, double>> entries;
  final Map<String, Category> categories;

  @override
  State<_CategoryPieCard> createState() => _CategoryPieCardState();
}

class _CategoryPieCardState extends State<_CategoryPieCard> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = widget.entries.fold(0.0, (s, e) => s + e.value);

    Color colorOf(String id) =>
        Color(widget.categories[id]?.colorValue ?? 0xFF64748B);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Harcama dağılımı', style: textTheme.titleMedium),
            if (widget.entries.isEmpty)
              const SizedBox(
                height: 200,
                child: EmptyState(
                  icon: Icons.pie_chart_outline_rounded,
                  title: 'Bu ay gider yok',
                ),
              )
            else ...[
              SizedBox(
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 60,
                        pieTouchData: PieTouchData(
                          touchCallback: (event, response) {
                            setState(() {
                              _touched = event.isInterestedForInteractions
                                  ? response?.touchedSection?.touchedSectionIndex ?? -1
                                  : -1;
                            });
                          },
                        ),
                        sections: [
                          for (var i = 0; i < widget.entries.length; i++)
                            PieChartSectionData(
                              value: widget.entries[i].value,
                              color: colorOf(widget.entries[i].key),
                              radius: i == _touched ? 46 : 38,
                              showTitle: false,
                            ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _touched >= 0 && _touched < widget.entries.length
                              ? widget.categories[widget.entries[_touched].key]?.name ?? ''
                              : 'Toplam',
                          style: textTheme.bodySmall,
                        ),
                        Text(
                          formatMoney(
                            _touched >= 0 && _touched < widget.entries.length
                                ? widget.entries[_touched].value
                                : total,
                          ),
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              for (final e in widget.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      CircleAvatar(radius: 6, backgroundColor: colorOf(e.key)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(widget.categories[e.key]?.name ?? 'Kategorisiz'),
                      ),
                      Text(
                        '%${(e.value / total * 100).toStringAsFixed(0)}',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 110,
                        child: Text(
                          formatMoney(e.value),
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------- 6 aylık sütun grafik

class _SixMonthBarCard extends StatelessWidget {
  const _SixMonthBarCard({required this.transactions, required this.endMonth});

  final List<Transaction> transactions;
  final DateTime endMonth;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final months = [
      for (var i = 5; i >= 0; i--) DateTime(endMonth.year, endMonth.month - i),
    ];
    final totals = [for (final m in months) monthTotals(transactions, m)];
    final maxValue = totals.fold(
      0.0,
      (m, t) => max(m, max(t.income, t.expense)),
    );
    // Eksen için yuvarlak aralık (1-2-5 x 10^n) ve ona göre üst sınır.
    final interval = _niceInterval(maxValue <= 0 ? 1000 : maxValue / 4);
    final maxY = (maxValue / interval).ceil().clamp(1, 100) * interval;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Son 6 ay', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Row(
              children: const [
                _Legend(color: AppColors.income, label: 'Gelir'),
                SizedBox(width: 16),
                _Legend(color: AppColors.expense, label: 'Gider'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  alignment: BarChartAlignment.spaceAround,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    horizontalInterval: interval,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: scheme.outlineVariant.withValues(alpha: 0.4),
                      strokeWidth: 1,
                    ),
                  ),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => scheme.inverseSurface,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                          BarTooltipItem(
                        formatMoney(rod.toY),
                        TextStyle(color: scheme.onInverseSurface, fontSize: 12),
                      ),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 44,
                        interval: interval,
                        getTitlesWidget: (value, meta) => SideTitleWidget(
                          meta: meta,
                          child: FittedBox(
                            child: Text(
                              _axisLabel(value),
                              style: textTheme.labelSmall,
                            ),
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        // Varsayılan yükseklik "ğ", "y" gibi harflerin altını kesiyor.
                        reservedSize: 36,
                        getTitlesWidget: (value, meta) => SideTitleWidget(
                          meta: meta,
                          child: Text(
                            formatMonthShort(months[value.toInt()]),
                            style: textTheme.labelSmall,
                          ),
                        ),
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < months.length; i++)
                      BarChartGroupData(
                        x: i,
                        barsSpace: 4,
                        barRods: [
                          BarChartRodData(
                            toY: totals[i].income,
                            color: AppColors.income,
                            width: 10,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          BarChartRodData(
                            toY: totals[i].expense,
                            color: AppColors.expense,
                            width: 10,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------- Duygu analizi

class _MoodCard extends StatelessWidget {
  const _MoodCard({required this.analysis});

  final MoodAnalysis analysis;

  static const _colors = {
    Mood.happy: Color(0xFF22C55E),
    Mood.neutral: Color(0xFF94A3B8),
    Mood.sad: Color(0xFF3B82F6),
    Mood.stressed: Color(0xFFEF4444),
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final stats = analysis.stats;
    final maxAvg = stats.fold(0.0, (m, s) => max(m, s.average));
    final interval = _niceInterval(maxAvg <= 0 ? 100 : maxAvg / 3);
    final maxY = (maxAvg / interval).ceil().clamp(1, 100) * interval;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Duygu analizi', style: textTheme.titleMedium),
            Text(
              'Son 90 gün · ${analysis.taggedCount} etiketli harcama',
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('💡 ${analysis.insight}', style: textTheme.bodyMedium),
            ),
            if (analysis.taggedCount > 0) ...[
              const SizedBox(height: 16),
              Text('Ortalama harcama', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    maxY: maxY,
                    alignment: BarChartAlignment.spaceAround,
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: interval,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: scheme.outlineVariant.withValues(alpha: 0.4),
                        strokeWidth: 1,
                      ),
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => scheme.inverseSurface,
                        getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                          formatMoney(rod.toY),
                          TextStyle(color: scheme.onInverseSurface, fontSize: 12),
                        ),
                      ),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 44,
                          interval: interval,
                          getTitlesWidget: (value, meta) => SideTitleWidget(
                            meta: meta,
                            child: FittedBox(
                              child: Text(_axisLabel(value), style: textTheme.labelSmall),
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 36,
                          getTitlesWidget: (value, meta) => SideTitleWidget(
                            meta: meta,
                            child: Text(
                              stats[value.toInt()].mood.emoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < stats.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: stats[i].average,
                              color: _colors[stats[i].mood],
                              width: 22,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              for (final s in stats)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Text(s.mood.emoji, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${s.mood.label} · ${s.count} işlem'),
                            Text(
                              'Ortalama ${formatMoney(s.average)}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatMoney(s.total),
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 1, 2, 5, 10, 20, 50... dizisinden [raw]'a eşit veya büyük ilk değer.
double _niceInterval(double raw) {
  final magnitude = pow(10, (log(raw) / ln10).floor()).toDouble();
  for (final step in [1, 2, 5, 10]) {
    if (step * magnitude >= raw) return step * magnitude;
  }
  return 10 * magnitude;
}

/// Eksen etiketi: 40000 -> "40B", 1500000 -> "1,5M", 500 -> "500"
String _axisLabel(double value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1).replaceAll('.0', '').replaceAll('.', ',')}M';
  }
  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(1).replaceAll('.0', '').replaceAll('.', ',')}B';
  }
  return value.toStringAsFixed(0);
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(radius: 5, backgroundColor: color),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

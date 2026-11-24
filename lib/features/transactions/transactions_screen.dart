import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../data/providers.dart';
import '../shell/placeholder_view.dart';
import 'widgets/transaction_tile.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider);

    // Liste tarihe göre sıralı geldiği için gün değişince başlık ekliyoruz.
    final children = <Widget>[];
    DateTime? currentDay;
    for (final t in transactions) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      if (day != currentDay) {
        currentDay = day;
        children.add(_DayHeader(day: day));
      }
      children.add(TransactionTile(transaction: t));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('İşlemler')),
      body: transactions.isEmpty
          ? const PlaceholderView(
              icon: Icons.receipt_long_rounded,
              text: 'Henüz işlem yok.',
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: children,
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: 'İşlem ekle',
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        formatDate(day),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}

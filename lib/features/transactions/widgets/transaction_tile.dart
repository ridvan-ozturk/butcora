import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/transaction.dart';
import '../../../data/providers.dart';

class TransactionTile extends ConsumerWidget {
  const TransactionTile({super.key, required this.transaction, this.onTap});

  final Transaction transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(categoriesByIdProvider)[transaction.categoryId];
    final account = ref.watch(accountsByIdProvider)[transaction.accountId];
    final color = Color(category?.colorValue ?? 0xFF64748B);
    final mood = transaction.mood;

    final subtitle = [
      ?account?.name,
      if (transaction.note case final note? when note.isNotEmpty) note,
    ].join(' · ');

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        foregroundColor: color,
        child: Icon(AppIcons.of(category?.iconKey ?? '')),
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              category?.name ?? 'Kategorisiz',
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (mood != null) ...[
            const SizedBox(width: 6),
            Tooltip(message: mood.label, child: Text(mood.emoji)),
          ],
        ],
      ),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        '${transaction.isExpense ? '-' : '+'}${formatMoney(transaction.amount)}',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: transaction.isExpense ? AppColors.expense : AppColors.income,
        ),
      ),
    );
  }
}

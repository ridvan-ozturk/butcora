import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/logic/date_utils.dart';
import '../../core/logic/savings_logic.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/pickers.dart';
import '../../data/models/savings_goal.dart';
import '../../data/providers.dart';

const defaultGoalEmoji = '🎯';
const goalEmojis = ['🎯', '🏖️', '🛟', '🚗', '🏠', '💻', '📱', '🎓', '💍', '✈️', '🎁', '🐶'];

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  final _confetti = ConfettiController(duration: const Duration(seconds: 3));

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _addMoney(SavingsGoal goal) async {
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => _AddMoneyDialog(goal: goal),
    );
    if (amount == null || amount <= 0) return;

    final after = goal.savedAmount + amount;
    await ref.read(goalsProvider.notifier).save(goal.copyWith(savedAmount: after));
    if (!mounted) return;

    if (reachesGoal(savedBefore: goal.savedAmount, savedAfter: after, target: goal.targetAmount)) {
      _confetti.play();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('🎉 Tebrikler! "${goal.name}" hedefine ulaştın!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${formatMoney(amount)} kumbaraya eklendi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(goalsProvider);
    final totalSaved = goals.fold(0.0, (s, g) => s + g.savedAmount);
    final now = DateTime.now();

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(title: const Text('Kumbara')),
          body: goals.isEmpty
              ? EmptyState(
                  icon: Icons.savings_rounded,
                  title: 'Henüz birikim hedefin yok',
                  message: 'Tatil, telefon, acil durum fonu... Bir hedef koy, '
                      'günde ne kadar ayırman gerektiğini hesaplayalım.',
                  actionLabel: 'Hedef oluştur',
                  onAction: () => showGoalForm(context),
                )
              : ListView(
                  // Sistem gezinme çubuğunun altında kalmasın.
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 96 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    Text(
                      'Toplam birikim: ${formatMoney(totalSaved)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    for (final g in goals) ...[
                      _GoalCard(goal: g, now: now, onAddMoney: () => _addMoney(g)),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
          floatingActionButton: FloatingActionButton(
            heroTag: 'goals_fab',
            tooltip: 'Hedef ekle',
            onPressed: () => showGoalForm(context),
            child: const Icon(Icons.add_rounded),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confetti,
            blastDirection: pi / 2, // aşağı doğru
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 30,
            gravity: 0.25,
            colors: const [
              AppColors.primary,
              AppColors.accent,
              Color(0xFFEC4899),
              Color(0xFF3B82F6),
              Color(0xFF22C55E),
            ],
          ),
        ),
      ],
    );
  }
}

/// Controller diyalogun kendi state'inde: diyalog kapanış animasyonu
/// bitmeden dispose edilirse uygulama çöküyordu.
class _AddMoneyDialog extends StatefulWidget {
  const _AddMoneyDialog({required this.goal});

  final SavingsGoal goal;

  @override
  State<_AddMoneyDialog> createState() => _AddMoneyDialogState();
}

class _AddMoneyDialogState extends State<_AddMoneyDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.goal.emoji ?? defaultGoalEmoji} ${widget.goal.name}'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'Kumbaraya eklenecek tutar',
          prefixText: '${AppConstants.currencySymbol} ',
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
        FilledButton(
          onPressed: () => Navigator.pop(context, parseAmount(_controller.text)),
          child: const Text('Ekle'),
        ),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.now, required this.onAddMoney});

  final SavingsGoal goal;
  final DateTime now;
  final VoidCallback onAddMoney;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final color = Color(goal.colorValue);
    final daily = dailySavingNeeded(goal, now);
    final deadline = goal.deadline;

    final String status;
    if (goal.isCompleted) {
      status = '🎉 Hedefe ulaştın!';
    } else if (isOverdue(goal, now)) {
      status = 'Süre doldu · ${formatMoney(goal.targetAmount - goal.savedAmount)} eksik';
    } else if (daily != null) {
      status = 'Günde ${formatMoney(daily)} ayırmalısın';
    } else {
      status = 'Hedef tarih eklersen günlük tutarı hesaplarız';
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showGoalForm(context, goal: goal),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Text(goal.emoji ?? defaultGoalEmoji, style: const TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(goal.name, style: textTheme.titleMedium),
                        Text(
                          deadline == null
                              ? 'Tarih yok'
                              : '${formatDate(deadline)} · ${max(0, daysBetween(now, deadline))} gün',
                          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '%${(goal.progress * 100).floor()}',
                    style: textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: goal.progress,
                  minHeight: 12,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${formatMoney(goal.savedAmount)} / ${formatMoney(goal.targetAmount)}',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(status, style: textTheme.titleSmall?.copyWith(color: goal.isCompleted ? AppColors.income : null)),
              if (!goal.isCompleted) ...[
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: onAddMoney,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Para ekle'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------------- Form

Future<void> showGoalForm(BuildContext context, {SavingsGoal? goal}) {
  return showModalBottomSheet(
    context: context,
    // Alt menünün üstünde açılsın.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _GoalForm(goal: goal),
  );
}

class _GoalForm extends ConsumerStatefulWidget {
  const _GoalForm({this.goal});

  final SavingsGoal? goal;

  @override
  ConsumerState<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<_GoalForm> {
  late final _nameController = TextEditingController(text: widget.goal?.name);
  late final _targetController = TextEditingController(
    text: widget.goal == null ? '' : amountToInput(widget.goal!.targetAmount),
  );
  late String _emoji = widget.goal?.emoji ?? defaultGoalEmoji;
  late DateTime? _deadline = widget.goal?.deadline;
  late int _color = widget.goal?.colorValue ?? AppColors.palette[3];

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final target = parseAmount(_targetController.text);
    if (name.isEmpty || target == null || target <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hedef adı ve tutarı gerekli.')),
      );
      return;
    }
    final g = widget.goal;
    await ref.read(goalsProvider.notifier).save(
          SavingsGoal(
            id: g?.id ?? newId(),
            name: name,
            targetAmount: target,
            savedAmount: g?.savedAmount ?? 0,
            iconKey: g?.iconKey ?? 'goal',
            colorValue: _color,
            createdAt: g?.createdAt ?? DateTime.now(),
            deadline: _deadline,
            emoji: _emoji,
          ),
        );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    await ref.read(goalsProvider.notifier).delete(widget.goal!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.goal == null ? 'Yeni hedef' : 'Hedefi düzenle', style: textTheme.titleLarge),
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final e in goalEmojis)
                  ChoiceChip(
                    label: Text(e, style: const TextStyle(fontSize: 20)),
                    selected: _emoji == e,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _emoji = e),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Hedef adı (örn. Yeni telefon)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _targetController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Hedef tutar',
                prefixText: '${AppConstants.currencySymbol} ',
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event_rounded),
                title: const Text('Hedef tarih'),
                subtitle: Text(_deadline == null ? 'Seçilmedi' : formatDate(_deadline!)),
                trailing: _deadline == null
                    ? null
                    : IconButton(
                        tooltip: 'Tarihi kaldır',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() => _deadline = null),
                      ),
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _deadline ?? now.add(const Duration(days: 90)),
                    firstDate: now,
                    lastDate: DateTime(now.year + 20),
                  );
                  if (picked != null) setState(() => _deadline = picked);
                },
              ),
            ),
            const SizedBox(height: 12),
            ColorPicker(selected: _color, onChanged: (c) => setState(() => _color = c)),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: const Text('Kaydet'),
            ),
            if (widget.goal != null)
              TextButton(
                onPressed: _delete,
                style: TextButton.styleFrom(foregroundColor: AppColors.expense),
                child: const Text('Hedefi sil'),
              ),
          ],
        ),
      ),
    );
  }
}

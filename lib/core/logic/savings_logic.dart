/// BİRİKİM HEDEFLERİ (Kumbara) hesapları (saf Dart).
library;

import '../../data/models/savings_goal.dart';
import 'date_utils.dart';

/// "Günde ₺X ayırmalısın". Tarih yoksa, hedef tamamlandıysa veya süre
/// dolduysa null döner.
double? dailySavingNeeded(SavingsGoal goal, DateTime now) {
  final deadline = goal.deadline;
  if (deadline == null || goal.isCompleted) return null;
  final days = daysBetween(now, deadline);
  if (days <= 0) return null;
  return (goal.targetAmount - goal.savedAmount) / days;
}

/// Hedefin süresi geçti ama tamamlanmadı mı?
bool isOverdue(SavingsGoal goal, DateTime now) {
  final deadline = goal.deadline;
  return deadline != null && !goal.isCompleted && daysBetween(now, deadline) < 0;
}

/// Para eklemek hedefi bu işlemde tamamladıysa true (konfeti için).
bool reachesGoal({
  required double savedBefore,
  required double savedAfter,
  required double target,
}) =>
    savedBefore < target && savedAfter >= target;

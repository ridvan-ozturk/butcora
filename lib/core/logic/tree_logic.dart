/// BUTCORA AĞACI (saf Dart): sağlık skoru ve kumbara hedeflerinden ağacın
/// görünüşünü ve "Ağacın neden böyle?" açıklamasını üretir. Çizim
/// `features/home/widgets/butcora_tree.dart` içindedir.
library;

import '../../data/models/savings_goal.dart';

enum TreeStage {
  /// 0-39: çıplak, solgun dallar, yapraklar dökülür.
  bare,

  /// 40-69: yeşil yapraklar.
  leafy,

  /// 70-100: gür yapraklar ve altın çiçekler.
  blooming,
}

TreeStage treeStageFor(int score) {
  if (score >= 70) return TreeStage.blooming;
  if (score >= 40) return TreeStage.leafy;
  return TreeStage.bare;
}

class TreeFruit {
  const TreeFruit({
    required this.goalId,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.progress,
  });

  final String goalId;
  final String name;
  final String? emoji;
  final int colorValue;

  /// 0-1, meyvenin büyüklüğünü belirler.
  final double progress;

  bool get isRipe => progress >= 1;
}

class TreeState {
  const TreeState({
    required this.score,
    required this.stage,
    required this.leafDensity,
    required this.flowerCount,
    required this.fruits,
  });

  final int score;
  final TreeStage stage;

  /// Dal uçlarındaki yaprak yoğunluğu (0-1).
  final double leafDensity;

  /// Altın çiçek sayısı (yalnızca blooming).
  final int flowerCount;

  /// En fazla [maxFruits] meyve.
  final List<TreeFruit> fruits;
}

const maxFruits = 5;

TreeState computeTreeState({required int score, required Iterable<SavingsGoal> goals}) {
  final s = score.clamp(0, 100);
  final stage = treeStageFor(s);

  // Yaprak: 0-39 arası 0 → 0,25 (birkaç kuru yaprak), 40-69 0,5 → 0,8, 70+ 0,85 → 1.
  final double density = switch (stage) {
    TreeStage.bare => 0.25 * s / 40,
    TreeStage.leafy => 0.5 + 0.3 * (s - 40) / 30,
    TreeStage.blooming => 0.85 + 0.15 * (s - 70) / 30,
  };

  // Çiçek: 70'te 3, 100'de 12.
  final flowers = stage == TreeStage.blooming ? 3 + ((s - 70) * 9 / 30).round() : 0;

  final fruits = [
    for (final g in goals.take(maxFruits))
      TreeFruit(
        goalId: g.id,
        name: g.name,
        emoji: g.emoji,
        colorValue: g.colorValue,
        progress: g.progress,
      ),
  ];

  return TreeState(
    score: s,
    stage: stage,
    leafDensity: density.clamp(0.0, 1.0),
    flowerCount: flowers,
    fruits: fruits,
  );
}

/// "Ağacın neden böyle?" açıklaması: 2-4 kısa paragraf.
List<String> explainTree(TreeState tree, {String? weakestTip}) {
  final lines = <String>[];
  switch (tree.stage) {
    case TreeStage.bare:
      lines.add(
        'Skorun ${tree.score}: ağacın yapraklarını döküyor. Skorun 40\'ı geçince '
        'yeniden yeşerecek.',
      );
    case TreeStage.leafy:
      lines.add(
        'Skorun ${tree.score}: ağacın yeşil yapraklı ve sağlıklı. '
        '${70 - tree.score} puan daha toplarsan altın çiçekler açacak.',
      );
    case TreeStage.blooming:
      lines.add(
        'Skorun ${tree.score}: ağacın çiçek açtı! Altın çiçekler, bütçene uyduğunu '
        've birikim yaptığını gösteriyor.',
      );
  }

  if (tree.fruits.isEmpty) {
    lines.add('Kumbara\'ya bir hedef eklersen dallarında meyve olarak büyür.');
  } else {
    final parts = tree.fruits
        .map((f) => '${f.emoji ?? '🎯'} ${f.name} %${(f.progress * 100).floor()}')
        .join(', ');
    lines.add('Her meyve bir kumbara hedefi; doldukça büyür: $parts.');
    if (tree.fruits.any((f) => f.isRipe)) {
      lines.add('Olgunlaşan meyveler, tamamladığın hedefler. Tebrikler! 🎉');
    }
  }

  if (weakestTip != null && tree.stage != TreeStage.blooming) {
    lines.add('Ağacını büyütmek için: $weakestTip');
  }
  return lines;
}

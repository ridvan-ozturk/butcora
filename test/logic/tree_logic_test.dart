import 'package:butcora/core/logic/tree_logic.dart';
import 'package:butcora/data/models/savings_goal.dart';
import 'package:flutter_test/flutter_test.dart';

SavingsGoal goal(String id, double saved, {double target = 1000}) => SavingsGoal(
      id: id,
      name: 'Hedef $id',
      targetAmount: target,
      savedAmount: saved,
      iconKey: 'x',
      colorValue: 0xFF0EA5E9,
      createdAt: DateTime(2026),
      emoji: '🏖️',
    );

void main() {
  test('evre sınırları 40 ve 70', () {
    expect(treeStageFor(0), TreeStage.bare);
    expect(treeStageFor(39), TreeStage.bare);
    expect(treeStageFor(40), TreeStage.leafy);
    expect(treeStageFor(69), TreeStage.leafy);
    expect(treeStageFor(70), TreeStage.blooming);
    expect(treeStageFor(100), TreeStage.blooming);
  });

  test('yaprak yoğunluğu skorla artar, 0-1 arasında kalır', () {
    double d(int s) => computeTreeState(score: s, goals: const []).leafDensity;
    expect(d(0), 0);
    expect(d(40), closeTo(0.5, 1e-9));
    expect(d(70), closeTo(0.85, 1e-9));
    expect(d(100), 1);
    expect(d(55), greaterThan(d(45)));
    expect(d(150), 1); // aralık dışı skor sınırlanır
    expect(d(-10), 0);
  });

  test('çiçek yalnızca 70 ve üstünde: 70 → 3, 100 → 12', () {
    expect(computeTreeState(score: 69, goals: const []).flowerCount, 0);
    expect(computeTreeState(score: 70, goals: const []).flowerCount, 3);
    expect(computeTreeState(score: 100, goals: const []).flowerCount, 12);
  });

  test('her hedef bir meyve, en fazla 5, büyüklük = ilerleme', () {
    final tree = computeTreeState(
      score: 50,
      goals: [for (var i = 0; i < 7; i++) goal('$i', i * 250.0)],
    );
    expect(tree.fruits, hasLength(maxFruits));
    expect(tree.fruits.first.progress, 0);
    expect(tree.fruits[2].progress, 0.5);
    expect(tree.fruits[4].progress, 1); // 1000/1000
    expect(tree.fruits[4].isRipe, isTrue);
  });

  test('açıklama: evreye göre cümle, meyveler ve öneri', () {
    final bare = explainTree(
      computeTreeState(score: 30, goals: const []),
      weakestTip: 'Bütçeni aşma.',
    );
    expect(bare.first, contains('yapraklarını döküyor'));
    expect(bare, contains("Kumbara'ya bir hedef eklersen dallarında meyve olarak büyür."));
    expect(bare.last, 'Ağacını büyütmek için: Bütçeni aşma.');

    final leafy = explainTree(computeTreeState(score: 69, goals: [goal('a', 600)]));
    expect(leafy.first, contains('1 puan daha'));
    expect(leafy[1], contains('🏖️ Hedef a %60'));

    final blooming = explainTree(
      computeTreeState(score: 85, goals: [goal('a', 1000)]),
      weakestTip: 'gösterilmez',
    );
    expect(blooming.first, contains('çiçek açtı'));
    expect(blooming.any((l) => l.contains('Tebrikler')), isTrue);
    expect(blooming.any((l) => l.contains('gösterilmez')), isFalse);
  });
}

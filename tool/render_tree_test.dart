// Ağacın üç evresini açık/koyu temada PNG'ye çizer (görsel kontrol için).
// flutter test tool/render_tree_test.dart --dart-define=OUT=<klasör>
import 'dart:io';
import 'dart:ui' as ui;

import 'package:butcora/core/logic/tree_logic.dart';
import 'package:butcora/data/models/savings_goal.dart';
import 'package:butcora/features/home/widgets/butcora_tree.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ağaç evreleri', (tester) async {
    const out = String.fromEnvironment('OUT');
    final goals = [
      SavingsGoal(id: 'a', name: 'A', targetAmount: 100, savedAmount: 25, iconKey: 'x', colorValue: 0xFF0F766E, createdAt: DateTime(2026)),
      SavingsGoal(id: 'b', name: 'B', targetAmount: 100, savedAmount: 60, iconKey: 'x', colorValue: 0xFF0EA5E9, createdAt: DateTime(2026)),
      SavingsGoal(id: 'c', name: 'C', targetAmount: 100, savedAmount: 100, iconKey: 'x', colorValue: 0xFFEC4899, createdAt: DateTime(2026)),
    ];
    tester.view.physicalSize = const Size(780, 460);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    Widget row(Brightness b) => Container(
          color: b == Brightness.dark ? const Color(0xFF0E1614) : const Color(0xFFF6F8F7),
          child: Row(children: [
            for (final s in [25, 55, 88])
              ButcoraTree(tree: computeTreeState(score: s, goals: goals), size: const Size(260, 230)),
          ]),
        );
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(brightness: Brightness.light),
      home: RepaintBoundary(
        key: key,
        child: Column(children: [
          Theme(data: ThemeData(brightness: Brightness.light), child: Builder(builder: (_) => row(Brightness.light))),
          Theme(data: ThemeData(brightness: Brightness.dark), child: Builder(builder: (_) => row(Brightness.dark))),
        ]),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.runAsync(() async {
      final img = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$out/trees.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}

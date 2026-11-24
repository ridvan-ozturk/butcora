import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/logic/tree_logic.dart';

/// Kodla çizilen, rüzgârda salınan BUTCORA ağacı.
class ButcoraTree extends StatefulWidget {
  const ButcoraTree({super.key, required this.tree, this.size = const Size(130, 140)});

  final TreeState tree;
  final Size size;

  @override
  State<ButcoraTree> createState() => _ButcoraTreeState();
}

class _ButcoraTreeState extends State<ButcoraTree> with SingleTickerProviderStateMixin {
  late final AnimationController _wind =
      AnimationController(vsync: this, duration: const Duration(seconds: 5));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // "Animasyonları azalt" açıksa ağaç sabit dursun.
    if (MediaQuery.disableAnimationsOf(context)) {
      _wind.stop();
    } else if (!_wind.isAnimating) {
      _wind.repeat();
    }
  }

  @override
  void dispose() {
    _wind.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          size: widget.size,
          painter: _TreePainter(tree: widget.tree, wind: _wind, dark: dark),
        ),
      ),
    );
  }
}

class _TreePainter extends CustomPainter {
  _TreePainter({required this.tree, required this.wind, required this.dark})
      : super(repaint: wind);

  final TreeState tree;
  final Animation<double> wind;
  final bool dark;

  static const _maxDepth = 5;

  Color get _barkColor => switch (tree.stage) {
        TreeStage.bare => dark ? const Color(0xFF8D8172) : const Color(0xFFA0907E),
        _ => dark ? const Color(0xFFB08968) : const Color(0xFF6B4F3A),
      };

  List<Color> get _leafColors => switch (tree.stage) {
        TreeStage.bare => const [Color(0xFFB45309), Color(0xFFD97706), Color(0xFFA16207)],
        TreeStage.leafy => dark
            ? const [Color(0xFF22C55E), Color(0xFF16A34A), Color(0xFF4ADE80)]
            : const [Color(0xFF16A34A), Color(0xFF15803D), Color(0xFF22C55E)],
        TreeStage.blooming => dark
            ? const [Color(0xFF34D399), Color(0xFF10B981), Color(0xFF6EE7B7)]
            : const [Color(0xFF059669), Color(0xFF0F766E), Color(0xFF10B981)],
      };

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = wind.value * 2 * pi;
    final rnd = Random(7); // sabit tohum: her karede aynı ağaç
    final tips = <Offset>[];

    // Zemin
    final ground = Paint()
      ..color = (tree.stage == TreeStage.bare ? const Color(0xFF8D8172) : AppColors.primary)
          .withValues(alpha: dark ? 0.35 : 0.22);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.95), width: w * 0.8, height: h * 0.08),
      ground,
    );

    // Gövde ve dallar
    final bark = Paint()
      ..color = _barkColor
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    void branch(Offset start, double angle, double length, int depth) {
      // Rüzgâr: uçlara doğru artan salınım
      final sway = sin(t + depth * 0.7) * 0.035 * depth;
      // Dallar yukarı yönelsin (taç yuvarlak olsun, şemsiye gibi yayılmasın).
      final a = angle * 0.82 + (-pi / 2) * 0.18 + sway;
      final end = start + Offset(cos(a) * length, sin(a) * length);
      bark.strokeWidth = max(1.2, w * 0.075 * pow(0.62, depth));
      canvas.drawLine(start, end, bark);

      if (depth >= _maxDepth) {
        tips.add(end);
        return;
      }
      final children = depth < 2 ? 2 : 2 + rnd.nextInt(2);
      for (var i = 0; i < children; i++) {
        final spread = 0.32 + rnd.nextDouble() * 0.16;
        final offset = children == 2
            ? (i == 0 ? -spread : spread)
            : (i - 1) * spread;
        branch(end, a + offset, length * (0.68 + rnd.nextDouble() * 0.1), depth + 1);
      }
    }

    // Taç kutudan taşmasın diye uzunluk genişliğe göre de sınırlanır.
    branch(Offset(w / 2, h * 0.94), -pi / 2, min(h * 0.25, w * 0.27), 0);

    // Yapraklar
    final leafPaint = Paint();
    final colors = _leafColors;
    final leafRadius = w * (tree.stage == TreeStage.bare ? 0.022 : 0.048);
    for (final tip in tips) {
      final count = tree.stage == TreeStage.bare
          ? (rnd.nextDouble() < tree.leafDensity * 2 ? 1 : 0)
          : (tree.leafDensity * 4).round();
      for (var i = 0; i < count; i++) {
        final jitter = Offset((rnd.nextDouble() - 0.5) * w * 0.08, (rnd.nextDouble() - 0.5) * w * 0.08);
        leafPaint.color = colors[rnd.nextInt(colors.length)].withValues(alpha: 0.85);
        canvas.drawCircle(tip + jitter, leafRadius * (0.7 + rnd.nextDouble() * 0.5), leafPaint);
      }
    }

    // Uç sırası: çiçek ve meyveleri farklı dallara dağıtmak için karışık ama sabit.
    final order = List.generate(tips.length, (i) => i)..shuffle(Random(3));

    // Altın çiçekler
    final petal = Paint()..color = AppColors.accent;
    final center = Paint()..color = const Color(0xFFFDE68A);
    final flowerR = w * 0.022;
    for (var i = 0; i < min(tree.flowerCount, order.length); i++) {
      final p = tips[order[i]] + Offset(0, -flowerR);
      for (var k = 0; k < 5; k++) {
        final ang = k * 2 * pi / 5 + t * 0.1;
        canvas.drawCircle(p + Offset(cos(ang), sin(ang)) * flowerR, flowerR * 0.7, petal);
      }
      canvas.drawCircle(p, flowerR * 0.6, center);
    }

    // Meyveler (kumbara hedefleri): çiçeklerden sonraki uçlarda asılı.
    final stem = Paint()
      ..color = _barkColor
      ..strokeWidth = 1.2;
    for (var i = 0; i < tree.fruits.length && i < order.length; i++) {
      final fruit = tree.fruits[i];
      final tip = tips[order[order.length - 1 - i]];
      final r = w * (0.03 + 0.04 * fruit.progress);
      final c = tip + Offset(0, r + 3);
      canvas.drawLine(tip, c - Offset(0, r), stem);
      // Açık kenar: yeşil tonlu meyveler yapraklarda kaybolmasın.
      canvas.drawCircle(c, r + 1.8, Paint()..color = const Color(0xFFFFF7E6));
      canvas.drawCircle(c, r, Paint()..color = Color(fruit.colorValue));
      if (fruit.isRipe) {
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..color = AppColors.accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
      canvas.drawCircle(c + Offset(-r * 0.35, -r * 0.35), r * 0.28,
          Paint()..color = Colors.white.withValues(alpha: 0.45));
    }

    // Düşen yapraklar (yalnızca çıplak ağaç)
    if (tree.stage == TreeStage.bare && tips.isNotEmpty) {
      final fall = Paint();
      for (var i = 0; i < 4; i++) {
        final phase = (wind.value + i / 4) % 1;
        final from = tips[order[i % tips.length]];
        final y = from.dy + phase * (h * 0.93 - from.dy);
        final x = from.dx + sin(phase * 2 * pi * 1.5 + i) * w * 0.06;
        fall.color = colors[i % colors.length].withValues(alpha: (1 - phase) * 0.9);
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(phase * pi * 2);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: w * 0.05, height: w * 0.028), fall);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_TreePainter old) =>
      old.tree.score != tree.score ||
      old.tree.fruits.length != tree.fruits.length ||
      old.dark != dark;
}

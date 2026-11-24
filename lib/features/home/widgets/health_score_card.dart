import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/logic/health_score.dart';
import '../home_providers.dart';

Color scoreColor(num score) {
  if (score >= 80) return AppColors.income;
  if (score >= 60) return const Color(0xFF14B8A6);
  if (score >= 40) return AppColors.warning;
  return AppColors.expense;
}

/// FİNANSAL SAĞLIK SKORU: animasyonlu dairesel gösterge.
class HealthScoreCard extends ConsumerWidget {
  const HealthScoreCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(healthScoreProvider);
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showBreakdown(context, health),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // 0'dan skora doğru dolan gösterge.
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: health.score.toDouble()),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => SizedBox(
                  width: 96,
                  height: 96,
                  child: CustomPaint(
                    painter: _GaugePainter(
                      progress: value / 100,
                      color: scoreColor(value),
                      trackColor: scheme.outlineVariant.withValues(alpha: 0.35),
                    ),
                    child: Center(
                      child: Text(
                        '${value.round()}',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scoreColor(value),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Finansal Sağlık', style: textTheme.titleMedium),
                    Text(
                      health.label,
                      style: textTheme.titleLarge?.copyWith(
                        color: scoreColor(health.score),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ayrıntılar ve öneriler için dokun',
                      style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }

  void _showBreakdown(BuildContext context, HealthScore health) {
    showModalBottomSheet(
      context: context,
      // Alt menünün üstünde açılsın.
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        builder: (context, controller) => _Breakdown(health: health, controller: controller),
      ),
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.health, required this.controller});

  final HealthScore health;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text(
          'Skorun: ${health.score} / 100 · ${health.label}',
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        for (final c in health.components) ...[
          Row(
            children: [
              Expanded(child: Text(c.title, style: textTheme.titleSmall)),
              Text(
                '${c.points.round()} / ${(c.weight * 100).round()} puan',
                style: textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: c.value,
              minHeight: 8,
              color: scoreColor(c.value * 100),
              backgroundColor: scheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          const SizedBox(height: 4),
          Text(c.detail, style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 14),
        ],
        const Divider(),
        const SizedBox(height: 8),
        Text('Sana özel öneriler', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final tip in health.tips)
          Card(
            color: AppColors.accent.withValues(alpha: 0.12),
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Text('💡', style: TextStyle(fontSize: 22)),
              title: Text(tip, style: textTheme.bodyMedium),
            ),
          ),
      ],
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({required this.progress, required this.color, required this.trackColor});

  final double progress;
  final Color color;
  final Color trackColor;

  // Alt kısmı açık 270°'lik yay.
  static const _start = 135 * pi / 180;
  static const _sweep = 270 * pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, _start, _sweep, false, track);
    if (progress > 0) {
      canvas.drawArc(rect, _start, _sweep * progress.clamp(0, 1), false, arc);
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.progress != progress || old.color != color || old.trackColor != trackColor;
}

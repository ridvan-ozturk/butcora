import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/logic/health_score.dart';
import '../../core/logic/monthly_wrap.dart';
import '../../core/logic/tr_suffix.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/butcora_logo.dart';
import '../../data/models/enums.dart';
import '../../data/providers.dart';
import '../home/home_providers.dart';

/// AYLIK ÖZET: Instagram hikâyesi gibi otomatik ilerleyen tam ekran kartlar.
/// Sağa dokun: ileri, sola dokun: geri, basılı tut: duraklat.
class WrappedScreen extends ConsumerStatefulWidget {
  const WrappedScreen({super.key});

  @override
  ConsumerState<WrappedScreen> createState() => _WrappedScreenState();
}

class _WrappedScreenState extends ConsumerState<WrappedScreen>
    with SingleTickerProviderStateMixin {
  static const _storyDuration = Duration(seconds: 5);

  late final AnimationController _progress =
      AnimationController(vsync: this, duration: _storyDuration)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) _next();
        })
        ..forward();

  final _shareKey = GlobalKey();
  int _index = 0;
  bool _sharing = false;

  int get _count => _gradients.length;

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (index < 0) index = 0;
    if (index >= _count) {
      // Son kartta durur (paylaş butonu için).
      _progress.stop();
      return;
    }
    setState(() => _index = index);
    _progress
      ..reset()
      ..forward();
  }

  void _next() => _go(_index + 1);
  void _previous() => _go(_index - 1);

  Future<void> _share(MonthlyWrap wrap) async {
    setState(() => _sharing = true);
    try {
      final boundary =
          _shareKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final name = 'butcora_${wrap.monthLabel.toLowerCase()}_ozeti.png';
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes!.buffer.asUint8List(),
              mimeType: 'image/png',
              name: name,
            ),
          ],
          fileNameOverrides: [name],
          text: 'BUTCORA ${wrap.monthLabel} özetim 🎁',
        ),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wrap = ref.watch(monthlyWrapProvider);
    final health = ref.watch(healthScoreProvider);
    final categories = ref.watch(categoriesByIdProvider);
    final colors = _gradients[_index];

    final stories = <Widget>[
      _TotalStory(wrap: wrap),
      _CategoryStory(
        wrap: wrap,
        name: categories[wrap.topCategoryId]?.name ?? '-',
      ),
      _LaborStory(wrap: wrap),
      _MoodStory(wrap: wrap),
      _DayStory(wrap: wrap),
      _SubscriptionStory(wrap: wrap),
      _ScoreStory(health: health),
      _AdviceStory(wrap: wrap),
    ];
    assert(stories.length == _count);
    final isLast = _index == _count - 1;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) {
          final width = MediaQuery.sizeOf(context).width;
          if (details.globalPosition.dx < width / 3) {
            _previous();
          } else {
            _next();
          }
        },
        onLongPressStart: (_) => _progress.stop(),
        onLongPressEnd: (_) {
          if (!isLast || _progress.value < 1) _progress.forward();
        },
        child: Stack(
          children: [
            // Paylaşılan görüntü: arka plan + içerik (üst çubuklar ve butonlar hariç).
            // Positioned.fill: arka plan içerik kadar değil, tüm ekran kadar olsun.
            Positioned.fill(
              child: RepaintBoundary(
                key: _shareKey,
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (context, child) {
                    // Renk geçişi sayfa değişince yumuşakça, açı ise sürekli kayar.
                    final t = _progress.value;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(-1 + t, -1),
                          end: Alignment(1 - t, 1),
                          colors: colors,
                        ),
                      ),
                      child: child,
                    );
                  },
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 72, 28, 120),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(0, 0.04),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: KeyedSubtree(
                          key: ValueKey(_index),
                          child: stories[_index],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < _count; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: AnimatedBuilder(
                                animation: _progress,
                                builder: (context, _) => ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: LinearProgressIndicator(
                                    minHeight: 3,
                                    value: i < _index
                                        ? 1
                                        : i == _index
                                        ? _progress.value
                                        : 0,
                                    color: Colors.white,
                                    backgroundColor: Colors.white.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Row(
                      children: [
                        const SizedBox(width: 4),
                        const ButcoraLogo(size: 28),
                        const SizedBox(width: 8),
                        Text(
                          '${wrap.monthLabel} Özetin',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Kapat',
                          color: Colors.white,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (isLast)
              Positioned(
                left: 28,
                right: 28,
                bottom: 40 + MediaQuery.paddingOf(context).bottom,
                child: FilledButton.icon(
                  onPressed: _sharing ? null : () => _share(wrap),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(54),
                  ),
                  icon: const Icon(Icons.ios_share_rounded),
                  label: Text(_sharing ? 'Hazırlanıyor…' : 'Paylaş'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Her kart için canlı renk geçişi.
const _gradients = <List<Color>>[
  [Color(0xFF0F766E), Color(0xFF064E3B)], // toplam
  [Color(0xFFF59E0B), Color(0xFFEA580C)], // kategori
  [Color(0xFF6366F1), Color(0xFF7C3AED)], // emek
  [Color(0xFFEC4899), Color(0xFFBE185D)], // duygu
  [Color(0xFF0EA5E9), Color(0xFF1D4ED8)], // gün
  [Color(0xFF14B8A6), Color(0xFF0E7490)], // abonelik
  [Color(0xFF22C55E), Color(0xFF0F766E)], // skor
  [Color(0xFF0F766E), Color(0xFFF59E0B)], // tavsiye
];

// ------------------------------------------------------------- Kart parçaları

const _white = Colors.white;
const _soft = Color(0xD9FFFFFF);

/// 0'dan hedefe sayarak artan rakam.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
  });

  final double value;
  final String Function(double) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(format(v), style: style),
      ),
    );
  }
}

class _Story extends StatelessWidget {
  const _Story({
    required this.emoji,
    required this.kicker,
    required this.main,
    this.footer,
  });

  final String emoji;
  final String kicker;
  final Widget main;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // Tam genişlik: AnimatedSwitcher dar içerikleri ortaya kaydırmasın.
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 24),
          Text(kicker, style: textTheme.titleLarge?.copyWith(color: _soft)),
          const SizedBox(height: 12),
          DefaultTextStyle.merge(
            style: textTheme.displaySmall?.copyWith(
              color: _white,
              fontWeight: FontWeight.w700,
            ),
            child: main,
          ),
          if (footer != null) ...[
            const SizedBox(height: 16),
            Text(
              footer!,
              style: textTheme.titleMedium?.copyWith(color: _soft, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}

TextStyle? _big(BuildContext context) =>
    Theme.of(context).textTheme.displayMedium
        ?.copyWith(color: _white, fontWeight: FontWeight.w700);

class _TotalStory extends StatelessWidget {
  const _TotalStory({required this.wrap});

  final MonthlyWrap wrap;

  @override
  Widget build(BuildContext context) {
    return _Story(
      emoji: '💸',
      kicker: "${wrap.monthLabel}'da toplam",
      main: CountUp(
        value: wrap.totalExpense,
        format: formatMoney,
        style: _big(context),
      ),
      footer: '${wrap.expenseCount} harcama yaptın.',
    );
  }
}

class _CategoryStory extends StatelessWidget {
  const _CategoryStory({required this.wrap, required this.name});

  final MonthlyWrap wrap;
  final String name;

  @override
  Widget build(BuildContext context) {
    return _Story(
      emoji: '🏆',
      kicker: 'Paranın en çok gittiği yer',
      main: Text(name),
      footer:
          '${formatMoney(wrap.topCategoryAmount)} · harcamaların içindeki payı '
          '%${(wrap.topCategoryShare * 100).round()}\n(sabit giderler hariç)',
    );
  }
}

class _LaborStory extends StatelessWidget {
  const _LaborStory({required this.wrap});

  final MonthlyWrap wrap;

  @override
  Widget build(BuildContext context) {
    final labor = wrap.laborTime;
    if (labor == null) {
      return const _Story(
        emoji: '⏱',
        kicker: 'Emek Saati',
        main: Text('Saatlik ücretini gir'),
        footer: 'Ayarlar\'dan saatlik ücretini girersen harcamalarını saate çeviririz.',
      );
    }
    final hours = labor.inMinutes / 60;
    return _Story(
      emoji: '⏱',
      kicker: 'Bu harcamalar için',
      main: CountUp(
        value: hours,
        format: (v) => '${v.round()} saat',
        style: _big(context),
      ),
      footer: 'çalıştın. Bu yaklaşık ${(hours / 9).round()} tam iş günü demek.',
    );
  }
}

class _MoodStory extends StatelessWidget {
  const _MoodStory({required this.wrap});

  final MonthlyWrap wrap;

  @override
  Widget build(BuildContext context) {
    final mood = wrap.costliestMood;
    if (mood == null) {
      return const _Story(
        emoji: '🫥',
        kicker: 'En pahalı duygun',
        main: Text('Henüz belli değil'),
        footer: 'Harcamalarına duygu etiketi ekledikçe burası dolacak.',
      );
    }
    return _Story(
      emoji: mood.emoji,
      kicker: 'En pahalı duygun',
      main: Text(mood.label),
      footer:
          '${mood.whileLabel} harcama başına ortalama '
          '${formatMoney(wrap.costliestMoodAverage)} harcadın.',
    );
  }
}

class _DayStory extends StatelessWidget {
  const _DayStory({required this.wrap});

  final MonthlyWrap wrap;

  @override
  Widget build(BuildContext context) {
    final day = wrap.busiestDay;
    if (day == null) {
      return const _Story(
        emoji: '💳',
        kicker: 'En çok harcadığın gün',
        main: Text('-'),
      );
    }
    return _Story(
      emoji: '💳',
      kicker: 'En çok harcadığın gün',
      main: Text(
        '${day.day} ${wrap.monthLabel}\n${turkishWeekdays[day.weekday - 1]}',
      ),
      footer: 'O gün ${formatMoney(wrap.busiestDayAmount)} harcadın.\n(sabit giderler hariç)',
    );
  }
}

class _SubscriptionStory extends StatelessWidget {
  const _SubscriptionStory({required this.wrap});

  final MonthlyWrap wrap;

  @override
  Widget build(BuildContext context) {
    return _Story(
      emoji: '📡',
      kicker: 'Abonelik yükün',
      main: CountUp(
        value: wrap.subscriptionMonthly,
        format: (v) => '${formatMoney(v)}/ay',
        style: _big(context),
      ),
      footer:
          'Bu ayki harcamalarının ${percentPossessive((wrap.subscriptionShare * 100).round())} '
          'aboneliklere gidiyor. Yılda ${formatMoney(wrap.subscriptionMonthly * 12)}.',
    );
  }
}

class _ScoreStory extends StatelessWidget {
  const _ScoreStory({required this.health});

  final HealthScore health;

  @override
  Widget build(BuildContext context) {
    return _Story(
      emoji: '🩺',
      kicker: 'Finansal Sağlık Skorun',
      main: CountUp(
        value: health.score.toDouble(),
        format: (v) => '${v.round()} / 100',
        style: _big(context),
      ),
      footer: health.label,
    );
  }
}

class _AdviceStory extends StatelessWidget {
  const _AdviceStory({required this.wrap});

  final MonthlyWrap wrap;

  @override
  Widget build(BuildContext context) {
    return _Story(
      emoji: '💡',
      kicker: '${wrap.nextMonthLabel} için tavsiye',
      main: Text(
        maskAmounts(wrap.advice),
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: _white,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
      ),
      footer: 'BUTCORA · ${wrap.monthLabel} ${wrap.month.year}',
    );
  }
}

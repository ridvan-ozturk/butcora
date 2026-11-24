import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../logic/shake_detector.dart';
import '../utils/formatters.dart';

/// SALLA-GİZLE: tutarları gizle/göster.
class PrivacyController extends ValueNotifier<bool> {
  PrivacyController._() : super(false);

  static final instance = PrivacyController._();

  void toggle() => set(!value);

  void set(bool hidden) {
    if (hidden == value) return;
    moneyHidden = hidden;
    HapticFeedback.mediumImpact();
    value = hidden;
  }
}

/// Uygulamanın en üstünde: sallamayı dinler, gizlilik değişince tüm
/// ekranları yeniden çizer ve kısa bir bulanıklaşma animasyonu oynatır.
class PrivacyShell extends StatefulWidget {
  const PrivacyShell({super.key, required this.shakeEnabled, required this.child});

  final bool shakeEnabled;
  final Widget child;

  @override
  State<PrivacyShell> createState() => _PrivacyShellState();
}

class _PrivacyShellState extends State<PrivacyShell> with SingleTickerProviderStateMixin {
  final _privacy = PrivacyController.instance;
  final _detector = ShakeDetector();
  StreamSubscription<UserAccelerometerEvent>? _sensor;

  late final AnimationController _blur =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 450));

  @override
  void initState() {
    super.initState();
    _privacy.addListener(_onChanged);
    _updateSensor();
  }

  @override
  void didUpdateWidget(PrivacyShell old) {
    super.didUpdateWidget(old);
    if (old.shakeEnabled != widget.shakeEnabled) _updateSensor();
  }

  void _updateSensor() {
    _sensor?.cancel();
    _sensor = null;
    _detector.reset();
    if (!widget.shakeEnabled) return;
    try {
      _sensor = userAccelerometerEventStream(samplingPeriod: SensorInterval.gameInterval).listen(
        (e) {
          if (_detector.add(e.x, e.y, e.z, DateTime.now())) _privacy.toggle();
        },
        onError: (Object _) {}, // sensör yoksa (emülatör, test) sessiz geç
        cancelOnError: true,
      );
    } catch (_) {
      // Eklenti yoksa (widget testi) yoksay.
    }
  }

  void _onChanged() {
    // formatMoney global bayrağa bakıyor; tüm ağacı yeniden çizdir.
    void rebuild(Element e) {
      e.markNeedsBuild();
      e.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
    _blur.forward(from: 0);
  }

  @override
  void dispose() {
    _privacy.removeListener(_onChanged);
    _sensor?.cancel();
    _blur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _blur,
      child: widget.child,
      builder: (context, child) {
        // 0 → 1 → 0 arasında kısa bir bulanıklaşma.
        final t = _blur.isAnimating ? (1 - (2 * _blur.value - 1).abs()) : 0.0;
        if (t == 0) return child!;
        return ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 8 * t, sigmaY: 8 * t),
          child: child,
        );
      },
    );
  }
}

/// Ana Sayfa'daki göz düğmesi.
class PrivacyToggleButton extends StatelessWidget {
  const PrivacyToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyController.instance,
      builder: (context, hidden, _) => IconButton(
        tooltip: hidden ? 'Tutarları göster' : 'Tutarları gizle',
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            hidden ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            key: ValueKey(hidden),
          ),
        ),
        onPressed: PrivacyController.instance.toggle,
      ),
    );
  }
}

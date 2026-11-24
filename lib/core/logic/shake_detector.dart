/// SALLA-GİZLE: ivmeölçer örneklerinden "sallama" algılar (saf Dart).
///
/// Yanlışlıkla tetiklenmesin diye: yerçekimi çıkarılmış ivme büyüklüğü
/// [threshold]'u (≈1,4 g) geçen en az [requiredPeaks] tepe, [window] içinde
/// olmalı; iki tepe arasında en az [minPeakGap] olmalı (tek bir sarsıntı
/// birden çok örnek üretmesin) ve bir sallamadan sonra [cooldown] boyunca
/// yeni sallama sayılmaz. Cebe koyma, yürüme, masaya bırakma bu eşiğe
/// genelde ulaşmaz veya tek tepe üretir.
library;

import 'dart:math';

class ShakeDetector {
  ShakeDetector({
    this.threshold = 14,
    this.requiredPeaks = 3,
    this.window = const Duration(milliseconds: 900),
    this.minPeakGap = const Duration(milliseconds: 80),
    this.cooldown = const Duration(milliseconds: 1500),
  });

  /// m/s² (yerçekimi hariç).
  final double threshold;
  final int requiredPeaks;
  final Duration window;
  final Duration minPeakGap;
  final Duration cooldown;

  final List<DateTime> _peaks = [];
  DateTime? _lastShake;

  /// Bir örnek ver; sallama algılanırsa true döner.
  bool add(double x, double y, double z, DateTime at) {
    final magnitude = sqrt(x * x + y * y + z * z);
    if (magnitude < threshold) return false;

    final last = _lastShake;
    if (last != null && at.difference(last) < cooldown) return false;

    if (_peaks.isNotEmpty && at.difference(_peaks.last) < minPeakGap) return false;
    _peaks
      ..add(at)
      ..removeWhere((p) => at.difference(p) > window);

    if (_peaks.length >= requiredPeaks) {
      _peaks.clear();
      _lastShake = at;
      return true;
    }
    return false;
  }

  void reset() {
    _peaks.clear();
    _lastShake = null;
  }
}

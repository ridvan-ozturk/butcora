import 'package:butcora/core/logic/shake_detector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 11, 24, 12);
  DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

  test('eşik altındaki hareketler (yürüme, cebe koyma) sallama değil', () {
    final d = ShakeDetector();
    for (var i = 0; i < 100; i++) {
      expect(d.add(6, 5, 4, at(i * 20)), isFalse); // ~8,8 m/s²
    }
  });

  test('tek sert darbe (masaya bırakma) sallama değil', () {
    final d = ShakeDetector();
    expect(d.add(30, 0, 0, at(0)), isFalse);
    // aynı darbenin peş peşe örnekleri tek tepe sayılır
    expect(d.add(28, 0, 0, at(20)), isFalse);
    expect(d.add(25, 0, 0, at(40)), isFalse);
  });

  test('0,9 sn içinde 3 güçlü tepe = sallama', () {
    final d = ShakeDetector();
    expect(d.add(16, 0, 0, at(0)), isFalse);
    expect(d.add(-16, 0, 0, at(200)), isFalse);
    expect(d.add(16, 2, 0, at(400)), isTrue);
  });

  test('tepeler pencereden uzunsa sayılmaz', () {
    final d = ShakeDetector();
    d.add(16, 0, 0, at(0));
    d.add(16, 0, 0, at(600));
    expect(d.add(16, 0, 0, at(1600)), isFalse); // ilk tepe pencereden düştü
  });

  test('bekleme süresi: hemen ardından ikinci sallama sayılmaz, sonra sayılır', () {
    final d = ShakeDetector();
    d.add(16, 0, 0, at(0));
    d.add(16, 0, 0, at(150));
    expect(d.add(16, 0, 0, at(300)), isTrue);
    // 1,5 sn içinde
    d.add(16, 0, 0, at(500));
    d.add(16, 0, 0, at(650));
    expect(d.add(16, 0, 0, at(800)), isFalse);
    // bekleme bitti
    d.add(16, 0, 0, at(2000));
    d.add(16, 0, 0, at(2150));
    expect(d.add(16, 0, 0, at(2300)), isTrue);
  });

  test('reset', () {
    final d = ShakeDetector();
    d.add(16, 0, 0, at(0));
    d.add(16, 0, 0, at(150));
    d.reset();
    expect(d.add(16, 0, 0, at(300)), isFalse);
  });
}

// Uygulama ikonu ve splash görsellerini ButcoraLogo widget'ından üretir.
// Dışarıdan görsel kullanılmaz; Poppins Bold "B" + zümrüt zemin.
//
// Çalıştırma (proje kökünde):
//   flutter test tool/generate_logo_test.dart
//   dart run flutter_launcher_icons
//   dart run flutter_native_splash:create
//
// Normal `flutter test` bu dosyayı çalıştırmaz (test/ dışında).

import 'dart:io';
import 'dart:ui' as ui;

import 'package:butcora/core/widgets/butcora_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadPoppins() async {
  final loader = FontLoader('Poppins');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Poppins-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

Future<void> _render(WidgetTester tester, String path, double size, Widget child) async {
  final key = GlobalKey();
  tester.view.physicalSize = Size(size, size);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox.square(dimension: size, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
  });
  // ignore: avoid_print
  print('yazıldı: $path');
}

void main() {
  testWidgets('BUTCORA logo görselleri', (tester) async {
    await tester.runAsync(_loadPoppins);
    addTearDown(tester.view.reset);

    // Klasik ikon (iOS + eski Android): tam kare zümrüt zemin.
    await _render(tester, 'assets/icon/icon.png', 1024,
        const ButcoraLogo(size: 1024, cornerRadiusRatio: 0));

    // Android adaptive ikon ön planı: şeffaf zemin. flutter_launcher_icons
    // %16 iç boşluk ekliyor, harf görünür alanın ~%60'ı olur.
    await _render(tester, 'assets/icon/icon_foreground.png', 1024,
        const ButcoraLogo(size: 1024, background: false, letterScale: 0.60));

    // Android 12+ splash: daire maskesi içinde kalacak şekilde küçük harf.
    await _render(tester, 'assets/icon/splash_android12.png', 1152,
        const ButcoraLogo(size: 1152, background: false, letterScale: 0.40));

    // Eski Android splash: zümrüt zemin üstünde yuvarlak köşeli logo.
    await _render(tester, 'assets/icon/splash.png', 768,
        const ButcoraLogo(size: 768));
  });
}

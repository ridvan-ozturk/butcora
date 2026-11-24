import 'dart:io';

import 'package:butcora/app.dart';
import 'package:butcora/data/local_database.dart';
import 'package:butcora/data/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  late LocalDatabase db;

  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
    final dir = await Directory.systemTemp.createTemp('butcora_test');
    db = await LocalDatabase.open(path: dir.path);
  });

  testWidgets('İlk açılışta onboarding, sonra demo verisiyle Ana Sayfa', (tester) async {
    // Telefon boyutu (varsayılan 800x600 test ekranı yerine).
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    expect(db.settings.get().onboardingDone, isFalse);
    expect(db.transactions.getAll(), isEmpty, reason: 'seed onboarding sonrası yüklenmeli');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const ButcoraApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("BUTCORA'ya hoş geldin"), findsOneWidget);

    // "Atla" -> ayarlar kaydedilir, demo verisi yüklenir (gerçek IO).
    await tester.runAsync(() async {
      await tester.tap(find.text('Atla'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();

    expect(db.settings.get().onboardingDone, isTrue);
    expect(db.accounts.getAll(), hasLength(3));
    expect(db.transactions.getAll().length, greaterThanOrEqualTo(30));
    expect(find.text('Finansal Sağlık'), findsOneWidget);
    expect(find.textContaining('gün üst üste kayıt'), findsOneWidget);

    await tester.tap(find.text('Daha Fazla'));
    await tester.pumpAndSettle();
    expect(find.text('Abonelik Radarı'), findsOneWidget);
  });
}

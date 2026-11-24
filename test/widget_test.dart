import 'dart:io';

import 'package:butcora/app.dart';
import 'package:butcora/data/local_database.dart';
import 'package:butcora/data/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  testWidgets('Seed veri yüklenir ve sekmeler çalışır', (tester) async {
    final db = await tester.runAsync(() async {
      await initializeDateFormatting('tr_TR');
      final dir = await Directory.systemTemp.createTemp('butcora_test');
      return LocalDatabase.open(path: dir.path);
    });

    expect(db!.accounts.getAll(), hasLength(3));
    expect(db.transactions.getAll().length, greaterThanOrEqualTo(40));
    expect(db.subscriptions.getAll(), hasLength(4));
    expect(db.goals.getAll(), hasLength(2));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const ButcoraApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Son işlemler'), findsOneWidget);

    await tester.tap(find.text('Daha Fazla'));
    await tester.pumpAndSettle();
    expect(find.text('Tema'), findsOneWidget);
  });
}

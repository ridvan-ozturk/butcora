import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'data/local_database.dart';
import 'data/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Intl.defaultLocale = AppConstants.locale;
  await initializeDateFormatting(AppConstants.locale);

  // Hive kutularını açar; ilk açılışta örnek veriyi yükler.
  final db = await LocalDatabase.open();

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const ButcoraApp(),
    ),
  );
}

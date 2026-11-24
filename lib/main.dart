import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'core/services/notification_service.dart';
import 'data/local_database.dart';
import 'data/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Intl.defaultLocale = AppConstants.locale;
  await initializeDateFormatting(AppConstants.locale);

  // Hive kutularını açar ve ödeme günü geçmiş abonelikler için gider
  // işlemlerini oluşturur. Demo verisi onboarding bitince yüklenir.
  final db = await LocalDatabase.open();

  final notifications = NotificationService.instance;
  await notifications.init();

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const ButcoraApp(),
    ),
  );

  // İlk açılışta izin onboarding'in 3. sayfasında açıklanarak istenir.
  if (!db.settings.get().onboardingDone) return;

  // İzin penceresi için ekranın açılmış olması gerekiyor.
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await notifications.requestPermission();
    await notifications.scheduleSubscriptionReminders(
      db.subscriptions.getAll(),
      DateTime.now(),
    );
  });
}

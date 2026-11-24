import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/logic/widget_data.dart';
import 'core/router/app_router.dart';
import 'core/services/home_widget_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'data/providers.dart';
import 'features/home/home_providers.dart';

/// Ana ekran widget'ında gösterilecek değerler.
final homeWidgetDataProvider = Provider<Map<String, String>>((ref) {
  final health = ref.watch(healthScoreProvider);
  return buildWidgetData(
    score: health.score,
    scoreLabel: health.label,
    transactions: ref.watch(transactionsProvider),
    now: DateTime.now(),
  );
});

class ButcoraApp extends ConsumerStatefulWidget {
  const ButcoraApp({super.key});

  @override
  ConsumerState<ButcoraApp> createState() => _ButcoraAppState();
}

class _ButcoraAppState extends ConsumerState<ButcoraApp> with WidgetsBindingObserver {
  StreamSubscription<Uri?>? _widgetClicks;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Skor veya işlemler değişince ana ekran widget'ını güncelle (açılışta da).
    ref.listenManual(
      homeWidgetDataProvider,
      (_, next) => HomeWidgetService.update(next),
      fireImmediately: true,
    );
    // Widget'taki "+ Ekle": uygulamayı işlem ekleme ekranında aç.
    HomeWidgetService.initialLink().then(_handleWidgetLink);
    _widgetClicks = HomeWidgetService.clicks.listen(
      _handleWidgetLink,
      onError: (Object _) {}, // eklenti yoksa (test) sessiz geç
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _widgetClicks?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Gün değişmiş olabilir: "bugünkü harcama" sıfırlansın.
    if (state == AppLifecycleState.resumed) ref.invalidate(homeWidgetDataProvider);
  }

  void _handleWidgetLink(Uri? uri) {
    if (!HomeWidgetService.isAddLink(uri) || !mounted) return;
    final router = ref.read(routerProvider);
    if (router.state.matchedLocation == '/transaction/new') return;
    router.push('/transaction/new');
  }

  @override
  Widget build(BuildContext context) {
    // Abonelikler değişince yenileme hatırlatmalarını yeniden kur.
    ref.listen(subscriptionsProvider, (_, next) {
      NotificationService.instance.scheduleSubscriptionReminders(next, DateTime.now());
    });
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}

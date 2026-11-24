import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../data/models/subscription.dart';
import '../logic/subscription_logic.dart';
import '../utils/formatters.dart';

/// Yerel bildirimler: abonelik yenilemesinden 1 gün önce hatırlatma.
class NotificationService {
  NotificationService._();

  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'subscription_renewals',
      'Abonelik yenilemeleri',
      channelDescription: 'Aboneliğin yenilenmesinden bir gün önce hatırlatır.',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _ready = true;
    } catch (e) {
      // Bildirimler çalışmasa da uygulama açılmalı.
      debugPrint('Bildirim servisi başlatılamadı: $e');
    }
  }

  /// Android 13+ için bildirim izni ister. Diğer sürümlerde true döner.
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? false;
  }

  /// Tüm hatırlatmaları silip aktif abonelikler için yeniden kurar.
  Future<void> scheduleSubscriptionReminders(
    Iterable<Subscription> subscriptions,
    DateTime now,
  ) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    for (final s in subscriptions.where((s) => s.isActive)) {
      final when = reminderTimeFor(s);
      if (!when.isAfter(now)) continue;
      await _plugin.zonedSchedule(
        id: s.id.hashCode & 0x7fffffff,
        scheduledDate: tz.TZDateTime.from(when, tz.local),
        notificationDetails: _details,
        // Kesin alarm izni gerektirmeyen mod; birkaç dakika sapabilir.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: 'Yarın yenileniyor: ${s.name}',
        body: '${formatMoney(s.amount)} hesabından çekilecek. '
            'Hâlâ kullanıyor musun?',
      );
    }
  }

  /// Ayarlar ekranındaki "Test bildirimi" için.
  Future<void> showTest() async {
    if (!_ready) return;
    await _plugin.show(
      id: 1,
      title: 'BUTCORA bildirimleri açık',
      body: 'Abonelik yenilemelerinden 1 gün önce seni uyaracağız.',
      notificationDetails: _details,
    );
  }
}

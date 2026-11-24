import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../logic/reminders.dart';

/// Yerel bildirimler: abonelik yenilemesi, Soğuma Odası ve pişmanlık testi.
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
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null) _taps.add(payload);
        },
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

  static const _channels = {
    ReminderChannel.subscriptions: _details,
    ReminderChannel.cooling: NotificationDetails(
      android: AndroidNotificationDetails(
        'cooling_room',
        'Soğuma Odası',
        channelDescription: 'Bir isteğin soğuma süresi dolunca sorar.',
        importance: Importance.high,
        priority: Priority.high,
      ),
    ),
    ReminderChannel.regret: NotificationDetails(
      android: AndroidNotificationDetails(
        'regret_test',
        'Pişmanlık testi',
        channelDescription: 'Büyük harcamalardan 3 gün sonra memnun olup olmadığını sorar.',
      ),
    ),
  };

  /// Bildirime dokunulunca açılacak sayfalar (uygulama açıkken).
  final _taps = StreamController<String>.broadcast();
  Stream<String> get taps => _taps.stream;

  /// Uygulama bir bildirime dokunularak açıldıysa o sayfa.
  Future<String?> launchPayload() async {
    if (!_ready) return null;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    return details?.notificationResponse?.payload;
  }

  /// Tüm hatırlatmaları silip verilen listeyi yeniden kurar.
  Future<void> scheduleAll(List<Reminder> reminders) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    for (final r in reminders) {
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: tz.TZDateTime.from(r.when, tz.local),
        notificationDetails: _channels[r.channel]!,
        // Kesin alarm izni gerektirmeyen mod; birkaç dakika sapabilir.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: r.title,
        body: r.body,
        payload: r.payload,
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

/// Tüm zamanlanmış bildirimler tek yerden hesaplanır (saf Dart). Servis
/// hepsini iptal edip bu listeyi yeniden kurar; böylece bir özelliğin
/// hatırlatmaları diğerininkini silmez.
library;

import 'package:intl/intl.dart';

import '../../data/models/subscription.dart';
import '../../data/models/transaction.dart';
import '../../data/models/wish_item.dart';
import 'subscription_logic.dart';

enum ReminderChannel { subscriptions, cooling, regret }

class Reminder {
  const Reminder({
    required this.id,
    required this.when,
    required this.title,
    required this.body,
    required this.channel,
    required this.payload,
  });

  final int id;
  final DateTime when;
  final String title;
  final String body;
  final ReminderChannel channel;

  /// Bildirime dokununca açılacak sayfa (ör. "/cooling").
  final String payload;
}

final _money = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);

int _id(String prefix, String key) => '$prefix:$key'.hashCode & 0x7fffffff;

List<Reminder> buildReminders({
  required Iterable<Subscription> subscriptions,
  required Iterable<WishItem> wishes,
  Iterable<Transaction> regretPending = const [],
  Map<String, String> categoryNames = const {},
  DateTime Function(Transaction t)? regretTimeOf,
  required DateTime now,
}) {
  final list = <Reminder>[];

  for (final s in subscriptions.where((s) => s.isActive)) {
    list.add(Reminder(
      id: _id('sub', s.id),
      when: reminderTimeFor(s),
      title: 'Yarın yenileniyor: ${s.name}',
      body: '${_money.format(s.amount)} hesabından çekilecek. Hâlâ kullanıyor musun?',
      channel: ReminderChannel.subscriptions,
      payload: '/subscriptions',
    ));
  }

  for (final w in wishes.where((w) => w.status == WishStatus.cooling)) {
    list.add(Reminder(
      id: _id('wish', w.id),
      when: w.readyAt,
      title: '🧊 Soğuma bitti: ${w.name}',
      body: '${_money.format(w.amount)}. Hâlâ istiyor musun?',
      channel: ReminderChannel.cooling,
      payload: '/cooling',
    ));
  }

  if (regretTimeOf != null) {
    for (final t in regretPending) {
      final category = categoryNames[t.categoryId] ?? 'Bu';
      list.add(Reminder(
        id: _id('regret', t.id),
        when: regretTimeOf(t),
        title: '😬 Pişmanlık testi',
        // Tutara "-lik" eki getirilmez: ek sayının okunuşuna göre değişir.
        body: '$category harcamandan (${_money.format(t.amount)}) memnun musun?',
        channel: ReminderChannel.regret,
        payload: '/regret',
      ));
    }
  }

  // Geçmişte kalanlar kurulmaz (süresi dolmuş istekler uygulamada zaten görünür).
  return list.where((r) => r.when.isAfter(now)).toList()
    ..sort((a, b) => a.when.compareTo(b.when));
}

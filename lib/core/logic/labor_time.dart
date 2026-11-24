/// EMEK SAATİ: bir tutarın kaç saatlik çalışmaya denk geldiği.
library;

/// [amount] ₺ için kaç dakika çalışmak gerektiği. Ücret yoksa veya
/// geçersizse null döner.
Duration? laborTimeFor(double amount, double? hourlyWage) {
  if (hourlyWage == null || hourlyWage <= 0 || amount <= 0) return null;
  final minutes = (amount / hourlyWage * 60).round();
  return Duration(minutes: minutes);
}

/// 200 dk -> "3 sa 20 dk", 45 dk -> "45 dk", 120 dk -> "2 sa",
/// 0 dk -> "1 dk'dan az". 24 saati geçerse gün de eklenir (8 saatlik iş günü
/// değil, takvim saati olarak gösterilir).
String formatLaborTime(Duration duration) {
  final totalMinutes = duration.inMinutes;
  if (totalMinutes < 1) return "1 dk'dan az";
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) return '$minutes dk';
  if (minutes == 0) return '$hours sa';
  return '$hours sa $minutes dk';
}

/// Toplam saat, tek ondalıkla: 12.25 -> "12,3"
String formatHours(Duration duration) {
  final hours = duration.inMinutes / 60;
  final text = hours.toStringAsFixed(hours >= 100 ? 0 : 1);
  return text.replaceAll('.', ',').replaceAll(RegExp(r',0$'), '');
}

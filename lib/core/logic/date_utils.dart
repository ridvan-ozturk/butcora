/// Tarih yardımcıları (saf Dart).
library;

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// [date]'e [months] ay ekler; gün o ayda yoksa ayın son gününe çeker
/// (31 Ocak + 1 ay = 28/29 Şubat). Saat korunur.
DateTime addMonths(DateTime date, int months) {
  final target = DateTime(date.year, date.month + months);
  final day = date.day.clamp(1, daysInMonth(target.year, target.month));
  return DateTime(
    target.year,
    target.month,
    day,
    date.hour,
    date.minute,
  );
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// [from]'dan [to]'ya kaç takvim günü var (saatler yok sayılır).
/// UTC üzerinden hesaplanır ki yaz saati geçişleri sonucu bozmasın.
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

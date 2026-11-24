/// AKILLI HIZLI GİRİŞ (saf Dart, tamamen çevrimdışı).
///
/// "kahve 85 dün", "market 450 stresli", "maaş 35000 gelir",
/// "taksi 120,50 pazartesi", "konser 1.800 3 gün önce mutlu" gibi
/// yazımları tutar, tür, kategori, tarih, duygu ve nota ayırır.
library;

import '../../data/models/category.dart';
import '../../data/models/enums.dart';

class QuickEntry {
  const QuickEntry({
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
    required this.mood,
    required this.note,
    required this.categoryGuessed,
  });

  final double? amount;
  final TransactionType type;
  final String? categoryId;
  final DateTime date;
  final Mood? mood;
  final String? note;

  /// Kategori metinden bulunamadı, varsayılan seçildi.
  final bool categoryGuessed;

  bool get isValid => amount != null && amount! > 0 && categoryId != null;
}

/// Türkçe küçük harf: İ→i, I→ı (Dart'ın toLowerCase'i I→i yapar).
String trLower(String s) => s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

/// Karşılaştırma için: Türkçe küçük harf + şapkasız.
String _norm(String s) => trLower(s)
    .replaceAll('â', 'a')
    .replaceAll('î', 'i')
    .replaceAll('û', 'u')
    .replaceAll(RegExp(r"['’]"), '');

/// Kategori ikonuna göre eş anlamlılar; kullanıcı kendi kategorisine aynı
/// ikonu verirse eşleşme onun için de çalışır.
const categorySynonyms = <String, List<String>>{
  'cart': ['market', 'bakkal', 'manav', 'süpermarket', 'migros', 'a101', 'bim', 'şok', 'carrefour', 'kasap', 'fırın', 'ekmek'],
  'restaurant': ['kahve', 'yemek', 'kafe', 'cafe', 'restoran', 'lokanta', 'pizza', 'döner', 'burger', 'starbucks', 'çay', 'sipariş', 'yemeksepeti', 'getir', 'kahvaltı', 'öğle', 'akşam', 'tatlı'],
  'bus': ['ulaşım', 'otobüs', 'metro', 'metrobüs', 'taksi', 'benzin', 'akaryakıt', 'mazot', 'uber', 'marmaray', 'dolmuş', 'otopark', 'köprü', 'bilet', 'istanbulkart'],
  'receipt': ['fatura', 'elektrik', 'su', 'doğalgaz', 'internet', 'telefon', 'gsm'],
  'home': ['kira', 'aidat'],
  'movie': ['eğlence', 'sinema', 'film', 'konser', 'tiyatro', 'oyun', 'bowling', 'maç', 'festival'],
  'health': ['sağlık', 'eczane', 'ilaç', 'doktor', 'hastane', 'diş', 'muayene', 'vitamin'],
  'clothes': ['giyim', 'kıyafet', 'ayakkabı', 'mont', 'ceket', 'tişört', 'pantolon', 'elbise', 'kazak', 'gömlek', 'çanta'],
  'subscriptions': ['abonelik', 'spotify', 'netflix', 'youtube', 'disney', 'exxen', 'icloud'],
  'work': ['maaş', 'maas', 'ücret', 'prim', 'ikramiye'],
  'laptop': ['freelance', 'serbest', 'proje', 'ekgelir', 'satış'],
};

const _incomeWords = {'gelir', 'kazandım', 'kazanç', 'geldi', 'yattı'};
const _expenseWords = {'gider', 'harcadım', 'harcama', 'ödedim', 'verdim'};

const _moodWords = <String, Mood>{
  'mutlu': Mood.happy, 'mutluydum': Mood.happy, 'keyifli': Mood.happy, 'neşeli': Mood.happy, 'sevinçli': Mood.happy,
  'nötr': Mood.neutral, 'normal': Mood.neutral, 'sakin': Mood.neutral,
  'üzgün': Mood.sad, 'üzgündüm': Mood.sad, 'mutsuz': Mood.sad, 'kederli': Mood.sad, 'moralsiz': Mood.sad,
  'stresli': Mood.stressed, 'stresliydim': Mood.stressed, 'gergin': Mood.stressed, 'sinirli': Mood.stressed,
  'kızgın': Mood.stressed, 'öfkeli': Mood.stressed,
};

const _weekdays = <String, int>{
  'pazartesi': DateTime.monday, 'salı': DateTime.tuesday, 'çarşamba': DateTime.wednesday,
  'perşembe': DateTime.thursday, 'cuma': DateTime.friday, 'cumartesi': DateTime.saturday, 'pazar': DateTime.sunday,
};

const _currencyWords = {'tl', 'lira', '₺', 'try'};

/// Sayıyı çözer: "450", "1.250", "1.250,50", "120,5", "85.5", "2k", "₺85", "85tl", "35bin".
double? parseAmountToken(String raw) {
  var s = _norm(raw).replaceAll('₺', '');
  for (final suffix in ['tl', 'lira']) {
    if (s.endsWith(suffix) && s.length > suffix.length) s = s.substring(0, s.length - suffix.length);
  }
  var multiplier = 1.0;
  if (s.endsWith('bin') && s.length > 3) {
    multiplier = 1000;
    s = s.substring(0, s.length - 3);
  } else if (s.endsWith('k') && s.length > 1) {
    multiplier = 1000;
    s = s.substring(0, s.length - 1);
  }
  if (!RegExp(r'^\d[\d.,]*$').hasMatch(s)) return null;

  if (s.contains(',')) {
    // Türkçe: nokta binlik, virgül ondalık.
    s = s.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(s)) {
    // "1.250" veya "35.000": binlik ayırıcı.
    s = s.replaceAll('.', '');
  }
  final v = double.tryParse(s);
  return v == null ? null : v * multiplier;
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Kayıt saati: bugün ise şu an, geçmiş bir gün ise öğle (12:00).
DateTime _at(DateTime day, DateTime now) =>
    _dateOnly(day) == _dateOnly(now) ? now : DateTime(day.year, day.month, day.day, 12);

QuickEntry parseQuickEntry(
  String input, {
  required List<Category> categories,
  required DateTime now,
}) {
  final tokens = input.trim().split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
  final used = List<bool>.filled(tokens.length, false);
  final norm = tokens.map(_norm).toList();

  // 1) Tarih
  DateTime day = now;
  for (var i = 0; i < tokens.length; i++) {
    final w = norm[i];
    if (w == 'bugün' || w == 'bugun') {
      used[i] = true;
    } else if (w == 'dün' || w == 'dun') {
      day = now.subtract(const Duration(days: 1));
      used[i] = true;
    } else if (w == 'evvelsi' || w == 'önceki') {
      // "evvelsi gün" / "önceki gün"
      if (i + 1 < tokens.length && norm[i + 1] == 'gün') {
        day = now.subtract(const Duration(days: 2));
        used[i] = used[i + 1] = true;
      }
    } else if (RegExp(r'^\d+$').hasMatch(w) &&
        i + 2 < tokens.length &&
        norm[i + 1] == 'gün' &&
        norm[i + 2] == 'önce') {
      // "3 gün önce"
      day = now.subtract(Duration(days: int.parse(w)));
      used[i] = used[i + 1] = used[i + 2] = true;
    } else if (_weekdays.containsKey(w)) {
      final target = _weekdays[w]!;
      final past = i > 0 && norm[i - 1] == 'geçen';
      var diff = (now.weekday - target) % 7;
      if (past && diff == 0) diff = 7;
      day = now.subtract(Duration(days: diff));
      used[i] = true;
      if (past) used[i - 1] = true;
    }
  }

  // 2) Tutar: ilk sayı
  double? amount;
  for (var i = 0; i < tokens.length && amount == null; i++) {
    if (used[i]) continue;
    final v = parseAmountToken(tokens[i]);
    if (v != null) {
      amount = v;
      used[i] = true;
      // "85 tl", "35 bin"
      if (i + 1 < tokens.length && !used[i + 1]) {
        if (_currencyWords.contains(norm[i + 1])) used[i + 1] = true;
        if (norm[i + 1] == 'bin') {
          amount = amount * 1000;
          used[i + 1] = true;
        }
      }
    }
  }
  for (var i = 0; i < tokens.length; i++) {
    if (_currencyWords.contains(norm[i])) used[i] = true;
  }

  // 3) Duygu ve tür kelimeleri
  Mood? mood;
  TransactionType? explicitType;
  for (var i = 0; i < tokens.length; i++) {
    if (used[i]) continue;
    final m = _moodWords[norm[i]];
    if (m != null) {
      mood = m;
      used[i] = true;
    } else if (_incomeWords.contains(norm[i])) {
      explicitType = TransactionType.income;
      used[i] = true;
    } else if (_expenseWords.contains(norm[i])) {
      explicitType = TransactionType.expense;
      used[i] = true;
    }
  }

  // 4) Kategori: önce kategori adı, sonra eş anlamlılar (ön ek: "markete" → market).
  bool matches(String word, String key) => word == key || (key.length >= 4 && word.startsWith(key));

  Category? category;
  var categoryTokenIndex = -1;
  for (var i = 0; i < tokens.length && category == null; i++) {
    if (used[i]) continue;
    for (final c in categories) {
      final name = _norm(c.name);
      // "Yeme & İçme": adın her kelimesi (4+ harf) de eşleşir.
      final words = name.split(RegExp(r'[\s&]+')).where((w) => w.length >= 4);
      if (matches(norm[i], name) || words.any((w) => matches(norm[i], w))) {
        category = c;
        categoryTokenIndex = i;
        break;
      }
    }
  }
  for (var i = 0; i < tokens.length && category == null; i++) {
    if (used[i]) continue;
    for (final entry in categorySynonyms.entries) {
      if (entry.value.any((syn) => matches(norm[i], _norm(syn)))) {
        final candidates = categories.where((c) => c.iconKey == entry.key);
        if (candidates.isNotEmpty) {
          category = candidates.first;
          categoryTokenIndex = i;
          break;
        }
      }
    }
  }

  // 5) Tür: açıkça yazıldıysa o; yoksa kategoriden; yoksa gider.
  final type = explicitType ?? category?.type ?? TransactionType.expense;
  var guessed = false;
  if (category == null || category.type != type) {
    category = categories.where((c) => c.type == type).firstOrNull;
    guessed = true;
  }

  // 6) Not: kullanılmayan kelimeler (kategori kelimesi de nota girer: "kahve").
  final noteWords = [
    for (var i = 0; i < tokens.length; i++)
      if (!used[i] || i == categoryTokenIndex) tokens[i],
  ];
  String? note;
  if (noteWords.isNotEmpty) {
    final joined = noteWords.join(' ');
    note = joined[0] == 'i'
        ? 'İ${joined.substring(1)}'
        : joined[0] == 'ı'
            ? 'I${joined.substring(1)}'
            : joined[0].toUpperCase() + joined.substring(1);
  }

  return QuickEntry(
    amount: amount,
    type: type,
    categoryId: category?.id,
    date: _at(day, now),
    mood: type == TransactionType.expense ? mood : null,
    note: note,
    categoryGuessed: guessed,
  );
}

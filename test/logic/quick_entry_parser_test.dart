import 'package:butcora/core/logic/quick_entry_parser.dart';
import 'package:butcora/data/models/category.dart';
import 'package:butcora/data/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

const categories = [
  Category(id: 'market', name: 'Market', type: TransactionType.expense, iconKey: 'cart', colorValue: 0),
  Category(id: 'food', name: 'Yeme & İçme', type: TransactionType.expense, iconKey: 'restaurant', colorValue: 0),
  Category(id: 'transport', name: 'Ulaşım', type: TransactionType.expense, iconKey: 'bus', colorValue: 0),
  Category(id: 'bills', name: 'Faturalar', type: TransactionType.expense, iconKey: 'receipt', colorValue: 0),
  Category(id: 'fun', name: 'Eğlence', type: TransactionType.expense, iconKey: 'movie', colorValue: 0),
  Category(id: 'clothes', name: 'Giyim', type: TransactionType.expense, iconKey: 'clothes', colorValue: 0),
  Category(id: 'salary', name: 'Maaş', type: TransactionType.income, iconKey: 'work', colorValue: 0),
  Category(id: 'extra', name: 'Ek Gelir', type: TransactionType.income, iconKey: 'laptop', colorValue: 0),
];

// 24 Kasım 2026 Salı, 15:00
final now = DateTime(2026, 11, 24, 15);

QuickEntry p(String s) => parseQuickEntry(s, categories: categories, now: now);

void main() {
  group('örnek yazımlar', () {
    test('kahve 85 dün', () {
      final e = p('kahve 85 dün');
      expect(e.amount, 85);
      expect(e.type, TransactionType.expense);
      expect(e.categoryId, 'food');
      expect(e.date, DateTime(2026, 11, 23, 12));
      expect(e.mood, isNull);
      expect(e.note, 'Kahve');
      expect(e.categoryGuessed, isFalse);
      expect(e.isValid, isTrue);
    });

    test('market 450 stresli', () {
      final e = p('market 450 stresli');
      expect(e.amount, 450);
      expect(e.categoryId, 'market');
      expect(e.mood, Mood.stressed);
      expect(e.date, now);
      expect(e.note, 'Market');
    });

    test('maaş 35000 gelir', () {
      final e = p('maaş 35000 gelir');
      expect(e.amount, 35000);
      expect(e.type, TransactionType.income);
      expect(e.categoryId, 'salary');
    });
  });

  group('tutar biçimleri', () {
    test('Türkçe ondalık ve binlik', () {
      expect(p('taksi 120,50').amount, 120.5);
      expect(p('market 1.250').amount, 1250);
      expect(p('market 1.250,75').amount, 1250.75);
      expect(p('kahve 85.5').amount, 85.5);
    });

    test('₺, tl, lira, k, bin', () {
      expect(p('kahve ₺85').amount, 85);
      expect(p('kahve 85tl').amount, 85);
      expect(p('kahve 85 TL').amount, 85);
      expect(p('kira 15 bin').amount, 15000);
      expect(p('maaş 35bin').amount, 35000);
      expect(p('freelance 2k').amount, 2000);
    });

    test('tutar yoksa geçersiz', () {
      final e = p('kahve dün');
      expect(e.amount, isNull);
      expect(e.isValid, isFalse);
    });

    test('parseAmountToken kenar durumları', () {
      expect(parseAmountToken('abc'), isNull);
      expect(parseAmountToken('12a'), isNull);
      expect(parseAmountToken('0'), 0);
      expect(parseAmountToken('35.000'), 35000);
    });
  });

  group('tarih', () {
    test('bugün / dün / önceki gün / N gün önce', () {
      expect(p('kahve 50 bugün').date, now);
      expect(p('kahve 50 evvelsi gün').date, DateTime(2026, 11, 22, 12));
      expect(p('kahve 50 önceki gün').date, DateTime(2026, 11, 22, 12));
      final e = p('konser 1.800 3 gün önce');
      expect(e.date, DateTime(2026, 11, 21, 12));
      expect(e.amount, 1800, reason: '"3" tarih, tutar değil');
    });

    test('hafta günleri en son geçen o gün', () {
      expect(p('taksi 120 pazartesi').date, DateTime(2026, 11, 23, 12));
      expect(p('taksi 120 cuma').date, DateTime(2026, 11, 20, 12));
      expect(p('taksi 120 salı').date, now, reason: 'bugün salı');
      expect(p('taksi 120 geçen salı').date, DateTime(2026, 11, 17, 12));
    });
  });

  group('kategori eşleştirme', () {
    test('ad, ad ön eki ve büyük harf (Türkçe İ/I)', () {
      expect(p('MARKET 100').categoryId, 'market');
      expect(p('markete 100').categoryId, 'market');
      expect(p('İçme 40').categoryId, 'food', reason: '"Yeme & İçme" adının ikinci kelimesi');
      expect(p('ULAŞIM 40').categoryId, 'transport');
    });

    test('eş anlamlılar', () {
      expect(p('benzin 1200').categoryId, 'transport');
      expect(p('elektrik 860').categoryId, 'bills');
      expect(p('ayakkabı 2400').categoryId, 'clothes');
      expect(p('sinema 450').categoryId, 'fun');
      expect(p('migros 300').categoryId, 'market');
      expect(p('freelance 6500').categoryId, 'extra');
      expect(p('freelance 6500').type, TransactionType.income);
    });

    test('bulunamazsa türün ilk kategorisi, tahmin olarak işaretli', () {
      final e = p('xyz 99');
      expect(e.categoryId, 'market');
      expect(e.categoryGuessed, isTrue);
      expect(e.note, 'Xyz');
    });

    test('"gelir" yazılıp gider kategorisi bulunursa gelir kategorisine düşer', () {
      final e = p('market 500 gelir');
      expect(e.type, TransactionType.income);
      expect(e.categoryId, 'salary');
      expect(e.categoryGuessed, isTrue);
    });
  });

  group('duygu ve not', () {
    test('duygular ve eş anlamlıları', () {
      expect(p('yemek 300 mutlu').mood, Mood.happy);
      expect(p('yemek 300 keyifli').mood, Mood.happy);
      expect(p('yemek 300 üzgün').mood, Mood.sad);
      expect(p('yemek 300 gergin').mood, Mood.stressed);
      expect(p('yemek 300 Sinirli').mood, Mood.stressed);
    });

    test('gelirde duygu tutulmaz', () {
      expect(p('maaş 35000 mutlu').mood, isNull);
    });

    test('not: tarih, tutar, duygu ve tür kelimeleri hariç', () {
      expect(p('akşam yemeği arkadaşlarla 640 dün mutlu').note, 'Akşam yemeği arkadaşlarla');
      expect(p('ılık süt 30').note, 'Ilık süt');
      expect(p('ikinci el kitap 120').note, 'İkinci el kitap');
    });

    test('boş girdi', () {
      final e = p('   ');
      expect(e.amount, isNull);
      expect(e.note, isNull);
      expect(e.isValid, isFalse);
    });
  });

  test('Türkçe küçük harf', () {
    expect(trLower('İSTANBUL'), 'istanbul');
    expect(trLower('ILIK'), 'ılık');
  });
}

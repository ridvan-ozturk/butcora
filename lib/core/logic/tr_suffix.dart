/// Yüzdelere Türkçe ek getirme (saf Dart). Ek, sayının okunuşunun son
/// kelimesine göre değişir: %60'ı (altmış), %7'si (yedi), %20'si (yirmi),
/// %100'ü (yüz), %9'u (dokuz).
library;

/// Son kelimenin 3. tekil iyelik eki: "ı", "si", "ü", "u"...
String _possessive(int p) {
  final n = p.abs();
  if (n == 0) return 'ı'; // sıfır
  if (n % 1000000 == 0) return 'u'; // milyon
  if (n % 1000 == 0) return 'i'; // bin
  if (n % 100 == 0) return 'ü'; // yüz
  if (n % 10 == 0) {
    return const {
      1: 'u', // on
      2: 'si', // yirmi
      3: 'u', // otuz
      4: 'ı', // kırk
      5: 'si', // elli
      6: 'ı', // altmış
      7: 'i', // yetmiş
      8: 'i', // seksen
      9: 'ı', // doksan
    }[(n ~/ 10) % 10]!;
  }
  return const {
    1: 'i', // bir
    2: 'si', // iki
    3: 'ü', // üç
    4: 'ü', // dört
    5: 'i', // beş
    6: 'sı', // altı
    7: 'si', // yedi
    8: 'i', // sekiz
    9: 'u', // dokuz
  }[n % 10]!;
}

String _lastVowel(String suffix) => suffix[suffix.length - 1];

String _harmonyA(String vowel) => (vowel == 'i' || vowel == 'ü') ? 'e' : 'a';

/// "%60'ı", "%7'si", "%100'ü"
String percentPossessive(int p) => "%$p'${_possessive(p)}";

/// Belirtme hali: "%60'ını", "%7'sini", "%100'ünü"
String percentAccusative(int p) {
  final s = _possessive(p);
  final v = _lastVowel(s);
  return "%$p'${s}n$v";
}

/// Ayrılma hali: "%60'ından", "%67'sinden", "%100'ünden"
String percentAblative(int p) {
  final s = _possessive(p);
  return "%$p'${s}nd${_harmonyA(_lastVowel(s))}n";
}

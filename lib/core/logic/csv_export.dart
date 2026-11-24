/// İşlemleri CSV'ye çevirme (saf Dart).
///
/// Türkçe Excel'in doğru açması için: ayırıcı ";", ondalık ",", başta UTF-8
/// BOM. Tarih yıl-ay-gün biçiminde, böylece sıralanabilir.
library;

import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';

const csvBom = '﻿';
const _separator = ';';

String _cell(String value) {
  // Ayırıcı, tırnak veya satır sonu içeren hücreler tırnağa alınır.
  if (value.contains(_separator) || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

String _two(int n) => n.toString().padLeft(2, '0');

String transactionsToCsv(
  Iterable<Transaction> transactions, {
  required Map<String, String> categoryNames,
  required Map<String, String> accountNames,
}) {
  final buffer = StringBuffer(csvBom)
    ..writeln(['Tarih', 'Tür', 'Kategori', 'Hesap', 'Tutar', 'Not', 'Duygu'].join(_separator));

  final sorted = transactions.toList()..sort((a, b) => a.date.compareTo(b.date));
  for (final t in sorted) {
    final d = t.date;
    buffer.writeln([
      '${d.year}-${_two(d.month)}-${_two(d.day)} ${_two(d.hour)}:${_two(d.minute)}',
      t.isExpense ? 'Gider' : 'Gelir',
      categoryNames[t.categoryId] ?? '',
      accountNames[t.accountId] ?? '',
      // Giderler eksi işaretli; Excel'de toplanınca net çıkar.
      t.signedAmount.toStringAsFixed(2).replaceAll('.', ','),
      t.note ?? '',
      t.mood?.label ?? '',
    ].map(_cell).join(_separator));
  }
  return buffer.toString();
}

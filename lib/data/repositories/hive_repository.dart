import 'package:hive_ce/hive_ce.dart';

/// Kayıtları id anahtarıyla bir Hive kutusunda tutan basit CRUD sınıfı.
/// Tüm listeler (hesaplar, kategoriler, işlemler...) bunu kullanır.
class HiveRepository<T> {
  HiveRepository(this.box, this.idOf);

  final Box<T> box;
  final String Function(T item) idOf;

  List<T> getAll() => box.values.toList();

  T? getById(String id) => box.get(id);

  Future<void> save(T item) => box.put(idOf(item), item);

  Future<void> saveAll(Iterable<T> items) =>
      box.putAll({for (final item in items) idOf(item): item});

  Future<void> delete(String id) => box.delete(id);
}

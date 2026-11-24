/// Bir kategori için belirli bir aya ait harcama limiti.
class Budget {
  const Budget({
    required this.id,
    required this.categoryId,
    required this.limit,
    required this.year,
    required this.month,
  });

  final String id;
  final String categoryId;
  final double limit;
  final int year;
  final int month;

  bool isFor(DateTime date) => date.year == year && date.month == month;
}

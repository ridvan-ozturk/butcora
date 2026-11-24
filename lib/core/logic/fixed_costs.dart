/// Sabit giderler (saf Dart): Kira, Faturalar ve abonelik kategorileri.
/// Pişmanlık testi bunları sormaz; Aylık Özet "en çok harcanan" kartlarında
/// bunları hariç tutar.
library;

import '../../data/models/category.dart';
import '../../data/models/subscription.dart';
import '../../data/models/transaction.dart';

/// Sabit gider sayılan kategori ikonları (kira, fatura, abonelik).
const fixedCategoryIcons = {'home', 'receipt', 'subscriptions'};

Set<String> fixedCategoryIds(Iterable<Category> categories, Iterable<Subscription> subscriptions) => {
      for (final c in categories)
        if (fixedCategoryIcons.contains(c.iconKey)) c.id,
      for (final s in subscriptions) s.categoryId,
    };

bool isFixedCost(Transaction t, Set<String> fixedIds) => fixedIds.contains(t.categoryId);

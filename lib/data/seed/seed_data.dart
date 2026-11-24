import '../../core/logic/date_utils.dart';
import '../models/account.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/enums.dart';
import '../models/savings_goal.dart';
import '../models/subscription.dart';
import '../models/transaction.dart';
import '../models/wish_item.dart';

/// İlk açılışta (onboarding sonrası) yüklenen demo verisi.
///
/// Sunum için ayarlandı (ayın 24-28'i arasında kurulduğunda):
///  - Sağlık skoru ~70: Giyim bütçesi %30 aşılıyor, Spor Salonu 50+ gündür
///    kullanılmıyor, birikim oranı ~%7-10, son 14 günün 7'sinde kayıt.
///  - Ay sonu tahmini turuncu "Dikkat" (tahmini birikim gelirin %20'sinden az).
///  - Hedefler %60 ve %25 dolu, kayıt serisi 3 gün.
///
/// Bu ayın işlemleri ayın günlerine sabitlenir (bugünden sonraki günler
/// atlanır); son 3 günün işlemleri ise her zaman bugüne göre eklenir.
/// Geçen ayın son günlerindeki işlemler "son 30 gün" hesabını ayarlar.
class SeedData {
  SeedData(this.now);

  final DateTime now;

  final double hourlyWage = 250;

  /// Bu ay, [day]. gün.
  DateTime _thisMonth(int day, [int hour = 12]) =>
      DateTime(now.year, now.month, day, hour, 30);

  /// Geçen ay, [day]. gün.
  DateTime _lastMonth(int day, [int hour = 12]) =>
      DateTime(now.year, now.month - 1, day, hour, 30);

  /// Geçen ayın sondan [daysBeforeEnd]. günü (0 = son gün).
  DateTime _lastMonthEnd(int daysBeforeEnd, [int hour = 12]) =>
      DateTime(now.year, now.month, -daysBeforeEnd, hour, 30);

  /// [days] gün önce; bugünse şu andan yarım saat önce (gelecekte kalmasın).
  DateTime _daysAgo(int days, [int hour = 12]) {
    if (days == 0) return now.subtract(const Duration(minutes: 30));
    final d = now.subtract(Duration(days: days));
    return DateTime(d.year, d.month, d.day, hour, 30);
  }

  DateTime _nextMonth(int day) => DateTime(now.year, now.month + 1, day, 9);

  // ---------------------------------------------------------------- Hesaplar

  List<Account> get accounts => const [
        Account(
          id: 'acc_cash',
          name: 'Cüzdan',
          type: AccountType.cash,
          initialBalance: 3500,
          iconKey: 'wallet',
          colorValue: 0xFFF59E0B,
        ),
        Account(
          id: 'acc_bank',
          name: 'Vadesiz Hesap',
          type: AccountType.bank,
          initialBalance: 18500,
          iconKey: 'bank',
          colorValue: 0xFF0F766E,
        ),
        Account(
          id: 'acc_card',
          name: 'Kredi Kartı',
          type: AccountType.card,
          initialBalance: 0,
          iconKey: 'card',
          colorValue: 0xFF6366F1,
        ),
      ];

  // ------------------------------------------------------------ Kategoriler

  List<Category> get categories => const [
        Category(id: 'cat_market', name: 'Market', type: TransactionType.expense, iconKey: 'cart', colorValue: 0xFF22C55E),
        Category(id: 'cat_food', name: 'Yeme & İçme', type: TransactionType.expense, iconKey: 'restaurant', colorValue: 0xFFF97316),
        Category(id: 'cat_transport', name: 'Ulaşım', type: TransactionType.expense, iconKey: 'bus', colorValue: 0xFF3B82F6),
        Category(id: 'cat_bills', name: 'Faturalar', type: TransactionType.expense, iconKey: 'receipt', colorValue: 0xFFEAB308),
        Category(id: 'cat_rent', name: 'Kira', type: TransactionType.expense, iconKey: 'home', colorValue: 0xFF8B5CF6),
        Category(id: 'cat_fun', name: 'Eğlence', type: TransactionType.expense, iconKey: 'movie', colorValue: 0xFFEC4899),
        Category(id: 'cat_health', name: 'Sağlık', type: TransactionType.expense, iconKey: 'health', colorValue: 0xFFEF4444),
        Category(id: 'cat_clothes', name: 'Giyim', type: TransactionType.expense, iconKey: 'clothes', colorValue: 0xFF14B8A6),
        Category(id: 'cat_subs', name: 'Abonelikler', type: TransactionType.expense, iconKey: 'subscriptions', colorValue: 0xFF64748B),
        Category(id: 'cat_salary', name: 'Maaş', type: TransactionType.income, iconKey: 'work', colorValue: 0xFF16A34A),
        Category(id: 'cat_freelance', name: 'Ek Gelir', type: TransactionType.income, iconKey: 'laptop', colorValue: 0xFF0EA5E9),
      ];

  // --------------------------------------------------------------- İşlemler

  List<Transaction> get transactions {
    var counter = 0;
    final result = <Transaction>[];

    void add(
      DateTime date,
      String categoryId,
      String accountId,
      double amount, {
      String? note,
      Mood? mood,
      RegretAnswer? regret,
      bool income = false,
    }) {
      // Bu ayın henüz gelmemiş günlerini ekleme.
      if (date.isAfter(now)) return;
      counter++;
      result.add(Transaction(
        id: 'seed_tx_$counter',
        amount: amount,
        type: income ? TransactionType.income : TransactionType.expense,
        categoryId: categoryId,
        accountId: accountId,
        date: date,
        note: note,
        mood: mood,
        regret: regret,
      ));
    }

    // ---- Geçen ay
    add(_lastMonth(1, 9), 'cat_salary', 'acc_bank', 42000, note: 'Maaş', income: true);
    add(_lastMonth(2, 10), 'cat_rent', 'acc_bank', 15000, note: 'Kira');
    add(_lastMonth(6, 18), 'cat_market', 'acc_card', 1240.50, note: 'Haftalık market', regret: RegretAnswer.worth);
    add(_lastMonth(8), 'cat_subs', 'acc_card', 229.99, note: 'Dizi Platformu');
    add(_lastMonth(9), 'cat_bills', 'acc_bank', 860, note: 'Elektrik faturası', mood: Mood.stressed);
    add(_lastMonth(10), 'cat_subs', 'acc_card', 1200, note: 'Spor Salonu');
    add(_lastMonth(12), 'cat_freelance', 'acc_bank', 6500, note: 'Logo tasarımı', income: true, mood: Mood.happy);
    add(_lastMonth(13, 20), 'cat_food', 'acc_card', 640, note: 'Akşam yemeği', mood: Mood.happy, regret: RegretAnswer.worth);
    add(_lastMonth(14, 20), 'cat_clothes', 'acc_card', 750, note: 'Kazak', mood: Mood.neutral, regret: RegretAnswer.worth);
    add(_lastMonth(15, 18), 'cat_market', 'acc_card', 1530.20, note: 'Haftalık market', mood: Mood.neutral, regret: RegretAnswer.worth);
    add(_lastMonth(17, 23), 'cat_food', 'acc_card', 1150, note: 'Gece siparişi', mood: Mood.stressed, regret: RegretAnswer.regret);
    add(_lastMonth(19, 17), 'cat_transport', 'acc_card', 1200, note: 'Benzin', mood: Mood.stressed, regret: RegretAnswer.worth);
    add(_lastMonth(21, 16), 'cat_health', 'acc_cash', 450, note: 'Eczane');
    // Geçen ayın son günleri: "son 30 gün" birikim oranını orta düzeye çeker.
    add(_lastMonthEnd(4, 19), 'cat_market', 'acc_card', 1380.60, note: 'Aylık büyük alışveriş', regret: RegretAnswer.unsure);
    add(_lastMonthEnd(3, 21), 'cat_food', 'acc_card', 890, note: 'Arkadaşlarla yemek', mood: Mood.happy, regret: RegretAnswer.worth);
    add(_lastMonthEnd(2), 'cat_subs', 'acc_card', 99.99, note: 'Müzik Uygulaması');
    add(_lastMonthEnd(1, 15), 'cat_fun', 'acc_card', 2900, note: 'Hafta sonu kaçamağı', mood: Mood.stressed, regret: RegretAnswer.unsure);
    add(_lastMonthEnd(0, 22), 'cat_clothes', 'acc_card', 1100, note: 'Ceket', mood: Mood.sad, regret: RegretAnswer.regret);

    // Pişmanlık testi: 3 günü dolmuş büyük harcamalar cevaplanmış; 20'sindeki
    // Konser bileti ve Gece siparişi 'Bekleyen değerlendirmeler'de kalır.
    // ---- Bu ay (gün sabit)
    add(_thisMonth(1, 9), 'cat_salary', 'acc_bank', 42000, note: 'Maaş', income: true);
    add(_thisMonth(2, 10), 'cat_rent', 'acc_bank', 15000, note: 'Kira');
    add(_thisMonth(3, 18), 'cat_market', 'acc_card', 1250.40, note: 'Haftalık market', regret: RegretAnswer.worth);
    add(_thisMonth(4, 8), 'cat_transport', 'acc_card', 500, note: 'Toplu taşıma kartı');
    add(_thisMonth(5, 13), 'cat_food', 'acc_cash', 320, note: 'Öğle yemeği', mood: Mood.neutral);
    add(_thisMonth(6, 20), 'cat_fun', 'acc_card', 450, note: 'Sinema', mood: Mood.happy);
    add(_thisMonth(7, 16), 'cat_health', 'acc_cash', 680, note: 'Eczane', regret: RegretAnswer.worth);
    add(_thisMonth(8), 'cat_bills', 'acc_bank', 1100, note: 'Elektrik faturası', mood: Mood.stressed);
    add(_thisMonth(8, 14), 'cat_subs', 'acc_card', 229.99, note: 'Dizi Platformu');
    add(_thisMonth(8, 17), 'cat_transport', 'acc_card', 600, note: 'Benzin', regret: RegretAnswer.worth);
    add(_thisMonth(9), 'cat_bills', 'acc_bank', 449.90, note: 'İnternet');
    add(_thisMonth(9, 21), 'cat_food', 'acc_card', 640, note: 'Akşam yemeği', mood: Mood.happy, regret: RegretAnswer.worth);
    add(_thisMonth(10), 'cat_subs', 'acc_card', 1200, note: 'Spor Salonu');
    add(_thisMonth(10, 19), 'cat_market', 'acc_card', 980.75, note: 'Market', mood: Mood.neutral, regret: RegretAnswer.worth);
    add(_thisMonth(12, 22), 'cat_clothes', 'acc_card', 1300, note: 'Mont', mood: Mood.stressed, regret: RegretAnswer.regret);
    add(_thisMonth(17, 18), 'cat_market', 'acc_card', 1420.20, note: 'Haftalık market', mood: Mood.stressed, regret: RegretAnswer.regret);
    add(_thisMonth(18), 'cat_bills', 'acc_bank', 1850, note: 'Doğalgaz faturası', mood: Mood.stressed);
    add(_thisMonth(20, 15), 'cat_fun', 'acc_card', 1800, note: 'Konser bileti', mood: Mood.happy);
    add(_thisMonth(20, 23), 'cat_food', 'acc_card', 1150, note: 'Gece siparişi', mood: Mood.stressed);

    // ---- Son 3 gün (her zaman bugüne göre; kayıt serisi 🔥 3)
    add(_daysAgo(2, 22), 'cat_transport', 'acc_cash', 350, note: 'Taksi', mood: Mood.stressed);
    add(_daysAgo(2, 21), 'cat_fun', 'acc_card', 300, note: 'Bowling', mood: Mood.happy);
    add(_daysAgo(1, 19), 'cat_market', 'acc_card', 845.30, note: 'Market');
    add(_daysAgo(0), 'cat_food', 'acc_cash', 275, note: 'Öğle yemeği');

    return result;
  }

  // ------------------------------------------------------------- Bütçeler

  List<Budget> get budgets {
    Budget budget(String categoryId, double limit) => Budget(
          id: 'seed_budget_${categoryId}_${now.year}_${now.month}',
          categoryId: categoryId,
          limit: limit,
          year: now.year,
          month: now.month,
        );

    return [
      budget('cat_market', 5000), // ~%90 turuncu
      budget('cat_food', 3000), // ~%80
      budget('cat_transport', 1500), // ~%97 turuncu
      budget('cat_clothes', 1000), // %130 kırmızı (aşıldı)
    ];
  }

  // ------------------------------------------------------------ Abonelikler

  List<Subscription> get subscriptions => [
        Subscription(
          id: 'sub_series',
          name: 'Dizi Platformu',
          amount: 229.99,
          billingCycle: BillingCycle.monthly,
          nextPaymentDate: _nextMonth(8),
          categoryId: 'cat_subs',
          accountId: 'acc_card',
          iconKey: 'tv',
          colorValue: 0xFFDC2626,
          lastUsedConfirmedAt: _daysAgo(3),
        ),
        Subscription(
          id: 'sub_music',
          name: 'Müzik Uygulaması',
          amount: 99.99,
          billingCycle: BillingCycle.monthly,
          // Geçen ayın sondan 2. günü ödendi -> bu ayın aynı günü.
          nextPaymentDate: addMonths(_lastMonthEnd(2, 9), 1),
          categoryId: 'cat_subs',
          accountId: 'acc_card',
          iconKey: 'music',
          colorValue: 0xFF22C55E,
          lastUsedConfirmedAt: _daysAgo(10),
        ),
        // Abonelik Radarı demosu: 50+ gündür kullanılmamış.
        Subscription(
          id: 'sub_gym',
          name: 'Spor Salonu',
          amount: 1200,
          billingCycle: BillingCycle.monthly,
          nextPaymentDate: _nextMonth(10),
          categoryId: 'cat_subs',
          accountId: 'acc_card',
          iconKey: 'gym',
          colorValue: 0xFFF97316,
          lastUsedConfirmedAt: _daysAgo(52),
        ),
        Subscription(
          id: 'sub_cloud',
          name: 'Bulut Depolama',
          amount: 499.99,
          billingCycle: BillingCycle.yearly,
          nextPaymentDate: _daysAgo(-120),
          categoryId: 'cat_subs',
          accountId: 'acc_card',
          iconKey: 'cloud',
          colorValue: 0xFF3B82F6,
          lastUsedConfirmedAt: _daysAgo(20),
        ),
      ];

  // ------------------------------------------------------- Birikim hedefleri

  List<SavingsGoal> get goals => [
        SavingsGoal(
          id: 'goal_holiday',
          name: 'Yaz Tatili',
          targetAmount: 30000,
          savedAmount: 18000, // %60
          iconKey: 'beach',
          colorValue: 0xFF0EA5E9,
          createdAt: _daysAgo(60),
          deadline: DateTime(now.year + 1, 7, 1),
          emoji: '🏖️',
        ),
        SavingsGoal(
          id: 'goal_emergency',
          name: 'Acil Durum Fonu',
          targetAmount: 50000,
          savedAmount: 12500, // %25
          iconKey: 'shield',
          colorValue: 0xFF0F766E,
          createdAt: _daysAgo(90),
          deadline: DateTime(now.year + 1, now.month, 1),
          emoji: '🛟',
        ),
      ];

  // ------------------------------------------------------------ Soğuma Odası

  List<WishItem> get wishes => [
        // Süresi dolmuş: demoda "Aldım / Vazgeçtim" kararı gösterilir.
        WishItem(
          id: 'wish_headphones',
          name: 'Kablosuz kulaklık',
          amount: 2899,
          categoryId: 'cat_fun',
          createdAt: now.subtract(const Duration(hours: 26)),
          coolingHours: 24,
        ),
        // Hâlâ soğuyor: geri sayım.
        WishItem(
          id: 'wish_sneakers',
          name: 'Yeni spor ayakkabı',
          amount: 3450,
          categoryId: 'cat_clothes',
          createdAt: now.subtract(const Duration(hours: 17)),
          coolingHours: 72,
        ),
        // Daha önce vazgeçilenler: "₺X kurtardın" sayacı.
        WishItem(
          id: 'wish_watch',
          name: 'Akıllı saat',
          amount: 4200,
          categoryId: 'cat_fun',
          createdAt: now.subtract(const Duration(days: 20)),
          coolingHours: 48,
          status: WishStatus.skipped,
          decidedAt: now.subtract(const Duration(days: 18)),
          rescuedToGoalId: 'goal_holiday',
        ),
        WishItem(
          id: 'wish_jacket',
          name: 'İndirimli mont',
          amount: 1650,
          categoryId: 'cat_clothes',
          createdAt: now.subtract(const Duration(days: 9)),
          coolingHours: 24,
          status: WishStatus.skipped,
          decidedAt: now.subtract(const Duration(days: 8)),
        ),
      ];
}

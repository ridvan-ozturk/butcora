import '../models/account.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/enums.dart';
import '../models/savings_goal.dart';
import '../models/subscription.dart';
import '../models/transaction.dart';

/// İlk açılışta yüklenen örnek veri. Tarihler [now]'a göre hesaplanır,
/// böylece demo her zaman "son 2 ay" gibi görünür.
class SeedData {
  SeedData(this.now);

  final DateTime now;

  final double hourlyWage = 250;

  DateTime _daysAgo(int days, [int hour = 12, int minute = 30]) {
    final d = now.subtract(Duration(days: days));
    return DateTime(d.year, d.month, d.day, hour, minute);
  }

  DateTime _daysLater(int days) => _daysAgo(-days, 9, 0);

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
    Transaction tx(
      int daysAgo,
      String categoryId,
      String accountId,
      double amount, {
      String? note,
      Mood? mood,
      int hour = 12,
      bool income = false,
    }) {
      counter++;
      return Transaction(
        id: 'seed_tx_$counter',
        amount: amount,
        type: income ? TransactionType.income : TransactionType.expense,
        categoryId: categoryId,
        accountId: accountId,
        date: _daysAgo(daysAgo, hour),
        note: note,
        mood: mood,
      );
    }

    return [
      // Gelirler
      tx(53, 'cat_salary', 'acc_bank', 42000, note: 'Maaş', income: true, hour: 9),
      tx(40, 'cat_freelance', 'acc_bank', 6500, note: 'Logo tasarımı', income: true, mood: Mood.happy),
      tx(23, 'cat_salary', 'acc_bank', 42000, note: 'Maaş', income: true, hour: 9),
      tx(9, 'cat_freelance', 'acc_bank', 3200, note: 'Web sitesi düzeltmeleri', income: true),

      // Sabit giderler
      tx(52, 'cat_rent', 'acc_bank', 15000, note: 'Kira', hour: 10),
      tx(22, 'cat_rent', 'acc_bank', 15000, note: 'Kira', hour: 10),
      tx(48, 'cat_bills', 'acc_bank', 860, note: 'Elektrik faturası', mood: Mood.stressed),
      tx(45, 'cat_bills', 'acc_bank', 449.90, note: 'İnternet'),
      tx(18, 'cat_bills', 'acc_bank', 910, note: 'Elektrik faturası', mood: Mood.stressed),
      tx(15, 'cat_bills', 'acc_bank', 449.90, note: 'İnternet'),
      tx(46, 'cat_subs', 'acc_card', 229.99, note: 'Dizi platformu'),
      tx(44, 'cat_subs', 'acc_card', 1200, note: 'Spor salonu'),
      tx(16, 'cat_subs', 'acc_card', 229.99, note: 'Dizi platformu'),
      tx(14, 'cat_subs', 'acc_card', 1200, note: 'Spor salonu'),

      // Market
      tx(50, 'cat_market', 'acc_card', 1240.50, note: 'Haftalık market', hour: 18),
      tx(43, 'cat_market', 'acc_card', 860.75, hour: 19),
      tx(36, 'cat_market', 'acc_card', 1530.20, mood: Mood.neutral, hour: 18),
      tx(29, 'cat_market', 'acc_cash', 412, note: 'Manav', hour: 11),
      tx(20, 'cat_market', 'acc_card', 1385.40, note: 'Haftalık market', hour: 18),
      tx(13, 'cat_market', 'acc_card', 975.60, hour: 20),
      tx(6, 'cat_market', 'acc_card', 1610.90, note: 'Aylık büyük alışveriş', mood: Mood.stressed, hour: 19),
      tx(1, 'cat_market', 'acc_cash', 245, note: 'Fırın', hour: 8),

      // Yeme & içme
      tx(51, 'cat_food', 'acc_cash', 320, note: 'Öğle yemeği', hour: 13),
      tx(44, 'cat_food', 'acc_cash', 185, note: 'Kahve', mood: Mood.happy, hour: 10),
      tx(38, 'cat_food', 'acc_card', 640, note: 'Akşam yemeği', mood: Mood.happy, hour: 20),
      tx(31, 'cat_food', 'acc_card', 1150, note: 'Gece siparişi', mood: Mood.stressed, hour: 23),
      tx(25, 'cat_food', 'acc_cash', 210, note: 'Kahve', hour: 10),
      tx(17, 'cat_food', 'acc_card', 890, note: 'Arkadaşlarla yemek', mood: Mood.happy, hour: 21),
      tx(10, 'cat_food', 'acc_card', 760, note: 'Gece siparişi', mood: Mood.stressed, hour: 23),
      tx(3, 'cat_food', 'acc_cash', 160, note: 'Kahve', mood: Mood.neutral, hour: 9),
      tx(0, 'cat_food', 'acc_cash', 275, note: 'Öğle yemeği', hour: 13),

      // Ulaşım
      tx(49, 'cat_transport', 'acc_card', 500, note: 'Toplu taşıma kartı', hour: 8),
      tx(30, 'cat_transport', 'acc_card', 1200, note: 'Benzin', hour: 17),
      tx(19, 'cat_transport', 'acc_card', 500, note: 'Toplu taşıma kartı', hour: 8),
      tx(4, 'cat_transport', 'acc_cash', 350, note: 'Taksi', mood: Mood.stressed, hour: 22),

      // Eğlence, giyim, sağlık
      tx(41, 'cat_fun', 'acc_card', 450, note: 'Sinema', mood: Mood.happy, hour: 20),
      tx(26, 'cat_fun', 'acc_card', 1800, note: 'Konser bileti', mood: Mood.happy, hour: 15),
      tx(8, 'cat_fun', 'acc_card', 300, note: 'Bowling', mood: Mood.happy, hour: 21),
      tx(34, 'cat_clothes', 'acc_card', 2450, note: 'Mont', mood: Mood.sad, hour: 22),
      tx(12, 'cat_clothes', 'acc_card', 1199, note: 'Ayakkabı', mood: Mood.sad, hour: 23),
      tx(27, 'cat_health', 'acc_cash', 680, note: 'Eczane', hour: 16),
    ];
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
      // Demo: Market ~%90 (turuncu), Giyim limiti aşıyor (kırmızı).
      budget('cat_market', 4500),
      budget('cat_food', 3000),
      budget('cat_transport', 1500),
      budget('cat_fun', 1500),
      budget('cat_clothes', 1000),
    ];
  }

  // ------------------------------------------------------------ Abonelikler

  List<Subscription> get subscriptions => [
        Subscription(
          id: 'sub_series',
          name: 'Dizi Platformu',
          amount: 229.99,
          billingCycle: BillingCycle.monthly,
          nextPaymentDate: _daysLater(14),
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
          nextPaymentDate: _daysLater(5),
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
          nextPaymentDate: _daysLater(16),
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
          nextPaymentDate: _daysLater(120),
          categoryId: 'cat_subs',
          accountId: 'acc_card',
          iconKey: 'cloud',
          colorValue: 0xFF3B82F6,
        ),
      ];

  // ------------------------------------------------------- Birikim hedefleri

  List<SavingsGoal> get goals => [
        SavingsGoal(
          id: 'goal_holiday',
          name: 'Yaz Tatili',
          targetAmount: 30000,
          savedAmount: 12500,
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
          savedAmount: 18000,
          iconKey: 'shield',
          colorValue: 0xFF0F766E,
          createdAt: _daysAgo(90),
          emoji: '🛟',
        ),
      ];
}

enum AccountType { cash, bank, card }

enum TransactionType { income, expense }

/// Duygu Etiketi: harcamayı yaparken nasıl hissediyordun?
enum Mood { happy, neutral, sad, stressed }

enum BillingCycle { monthly, yearly }

extension AccountTypeLabel on AccountType {
  String get label => switch (this) {
        AccountType.cash => 'Nakit',
        AccountType.bank => 'Banka',
        AccountType.card => 'Kredi Kartı',
      };
}

extension MoodLabel on Mood {
  String get label => switch (this) {
        Mood.happy => 'Mutlu',
        Mood.neutral => 'Nötr',
        Mood.sad => 'Üzgün',
        Mood.stressed => 'Stresli',
      };

  String get emoji => switch (this) {
        Mood.happy => '😊',
        Mood.neutral => '😐',
        Mood.sad => '😢',
        Mood.stressed => '😡',
      };
}

extension BillingCycleLabel on BillingCycle {
  String get label => switch (this) {
        BillingCycle.monthly => 'Aylık',
        BillingCycle.yearly => 'Yıllık',
      };
}

enum AccountType { cash, bank, card }

enum TransactionType { income, expense }

/// Duygu Etiketi: harcamayı yaparken nasıl hissediyordun?
enum Mood { happy, neutral, sad, stressed }

enum BillingCycle { monthly, yearly }

/// Pişmanlık testi cevabı.
enum RegretAnswer { worth, unsure, regret }

extension RegretAnswerLabel on RegretAnswer {
  String get label => switch (this) {
        RegretAnswer.worth => 'Değdi',
        RegretAnswer.unsure => 'Kararsızım',
        RegretAnswer.regret => 'Pişmanım',
      };

  String get emoji => switch (this) {
        RegretAnswer.worth => '👍',
        RegretAnswer.unsure => '😐',
        RegretAnswer.regret => '👎',
      };
}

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

  /// İçgörü cümleleri için: "Stresliyken ortalama %40 daha fazla..."
  String get whileLabel => switch (this) {
        Mood.happy => 'Mutluyken',
        Mood.neutral => 'Nötrken',
        Mood.sad => 'Üzgünken',
        Mood.stressed => 'Stresliyken',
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

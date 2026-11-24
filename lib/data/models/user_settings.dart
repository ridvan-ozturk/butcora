class UserSettings {
  const UserSettings({
    this.hourlyWage,
    this.themeModeIndex = 0,
    this.hasSeeded = false,
    this.onboardingDone = false,
  });

  /// Emek Saati: saatlik kazanç (₺). Bir harcamanın kaç saatlik emek
  /// ettiğini hesaplamak için kullanılır. Girilmediyse null.
  final double? hourlyWage;

  /// ThemeMode.values indeksi (0 = sistem, 1 = açık, 2 = koyu).
  final int themeModeIndex;

  /// Demo verisi yüklendi mi?
  final bool hasSeeded;

  /// İlk açılış tanıtımı tamamlandı mı?
  final bool onboardingDone;

  UserSettings copyWith({
    double? hourlyWage,
    int? themeModeIndex,
    bool? hasSeeded,
    bool? onboardingDone,
  }) {
    return UserSettings(
      hourlyWage: hourlyWage ?? this.hourlyWage,
      themeModeIndex: themeModeIndex ?? this.themeModeIndex,
      hasSeeded: hasSeeded ?? this.hasSeeded,
      onboardingDone: onboardingDone ?? this.onboardingDone,
    );
  }
}

class UserSettings {
  const UserSettings({
    this.hourlyWage,
    this.themeModeIndex = 0,
    this.hasSeeded = false,
    this.onboardingDone = false,
    this.regretThreshold,
    this.shakeToHide = true,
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

  /// Pişmanlık testi: bu tutarın üstündeki giderler sorulur. null = varsayılan.
  final double? regretThreshold;

  /// Salla-Gizle açık mı?
  final bool shakeToHide;

  static const defaultRegretThreshold = 500.0;

  double get effectiveRegretThreshold => regretThreshold ?? defaultRegretThreshold;

  UserSettings copyWith({
    double? hourlyWage,
    int? themeModeIndex,
    bool? hasSeeded,
    bool? onboardingDone,
    double? regretThreshold,
    bool? shakeToHide,
  }) {
    return UserSettings(
      hourlyWage: hourlyWage ?? this.hourlyWage,
      themeModeIndex: themeModeIndex ?? this.themeModeIndex,
      hasSeeded: hasSeeded ?? this.hasSeeded,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      regretThreshold: regretThreshold ?? this.regretThreshold,
      shakeToHide: shakeToHide ?? this.shakeToHide,
    );
  }
}

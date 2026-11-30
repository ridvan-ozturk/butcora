# BUTCORA

Mobil Uygulamalar dersi projesi. Teslim tarihi: **27.11.2026**.
Referans uygulama paisa-tracker.app; amaç ondan daha özgün bir uygulama.

## UYGULAMA
BUTCORA – Türkçe arayüzlü, offline çalışan kişisel bütçe uygulaması.
Para birimi ₺, tarih formatı tr_TR.

## TEKNOLOJİ
- Flutter (stable, null-safety), Material 3
- State yönetimi: flutter_riverpod
- Yerel veritabanı: hive_ce + hive_ce_flutter (internet ve backend yok)
- Grafikler: fl_chart
- Bildirimler: flutter_local_notifications
- Tarih ve para formatı: intl
- Yönlendirme: go_router
- Font: Google Fonts'tan Poppins, `assets/fonts/` altında gömülü ve pubspec `fonts:` ile tanımlı
  (offline çalışsın diye google_fonts paketi kullanılmıyor; v9 ayrıca `material_ui` TextTheme'iyle uyumsuz).

## MİMARİ
`lib/` altında feature-first yapı:
- `core/` – tema, sabitler, yardımcılar, router
- `data/` – modeller, Hive adapter'ları, repository'ler
- `features/<özellik>/` – ekranlar, widget'lar, provider'lar
- `core/logic/` – SAF DART hesaplama fonksiyonları (Flutter import'u yok, testlenebilir):
  `health_score`, `month_end_forecast`, `labor_time`, `mood_insight`, `subscription_logic`
  (yenileme), `savings_logic`, `date_utils`. Widget'larda hesap yapma; buraya yaz.
- `core/services/notification_service.dart` – abonelik hatırlatmaları (inexact zamanlama,
  kesin alarm izni gerekmez). Ödeme günü geçen abonelikler `LocalDatabase.open()` içinde
  otomatik gider işlemine dönüşür.
- Alttan açılan sayfalarda `useRootNavigator: true` kullan (yoksa alt menünün altında kalır).
  Diyalog içindeki TextEditingController'ı diyalogun kendi State'inde tut; dönüşten hemen
  sonra dispose etmek çökmeye yol açıyor.

## TELEFONDA TEST
- Otomatik dokunuştan önce BUTCORA'nın önde olduğunu kontrol et
  (`dumpsys activity activities | grep topResumedActivity`); değilse dokunma.
  Uygulama dışındaki hiçbir şeye (sistem izin pencereleri, bildirimler) dokunma, kullanıcıya söyle.
- `adb install -r` veriyi korur; `flutter install` uygulamayı kaldırıp kurar (seed yeniden yüklenir).

## ÇEKİRDEK ÖZELLİKLER
Hesaplar (nakit/banka/kart), kategoriler (ikon + renk), gelir/gider işlemleri,
aylık kategori bütçeleri, özet ekranı ve grafikler.

## ÖZGÜN ÖZELLİKLER
Abonelik Radarı, Emek Saati, Duygu Etiketi, Finansal Sağlık Skoru,
Birikim Hedefleri, Ay Sonu Tahmini.

## TASARIM
Kendine özgü bir kimlik. Ana renk koyu zümrüt yeşili (#0F766E), vurgu rengi altın (#F59E0B).
Açık ve koyu tema, köşeler yuvarlak (16), kartlar sade, font "Poppins".

## KURALLAR
- Kodlar okunaklı olsun, gereksiz soyutlama yapma.
- Her adımdan sonra `flutter analyze` hatasız geçmeli.
- Arayüz metinleri Türkçe, kod ve değişken isimleri İngilizce olsun.
- İlk açılışta örnek veri (seed) yükle ki demo boş görünmesin.

## ORTAM NOTU (Windows)
- Proje yolu: `C:\dev\butcora_git` (gerçek klasör, junction yok). Tüm komutlar burada çalıştırılır.
  Kullanıcı klasörü yolunda "ı" olduğu için Dart analiz sunucusu ve Gradle orada sorun çıkarıyor.
- `PUB_CACHE=C:\dev\pub-cache`, `JAVA_HOME=C:\dev\jdk-21`, `ANDROID_HOME=C:\dev\android-sdk` (kullanıcı ortam değişkenleri).
- Visual Studio Build Tools 2022 (C++) kurulu: `flutter test` çalışır (hive_ce_flutter native hook'u derler).
  Doğrulama: `flutter analyze` + `flutter test` + telefonda kurulum.
- GitHub: `origin` = https://github.com/ridvan-ozturk/butcora (branch `main`), `gh` yok, düz git kullan.
- Commit mesajlarına Co-Authored-By veya Claude satırı ekleme.
- Android: AGP 9.5.2, Gradle 9.6.0, `compileSdk = 37` (androidx.core 1.19 gerektiriyor), core library
  desugaring açık (flutter_local_notifications). NDK 28.2 elle kuruldu. Bunları geri alma.

## VERİ KATMANI
- Modeller `lib/data/models/`, Hive adapter'ları `lib/data/hive/hive_adapters.dart` içindeki `@GenerateAdapters`
  ile üretilir. Model değişince: `dart run build_runner build --delete-conflicting-outputs`.
  `hive_adapters.g.yaml` tip ID'lerini sabitler; silme. Yeni alanlar nullable ya da varsayılanlı olmalı.
- `LocalDatabase` (`lib/data/local_database.dart`) kutuları açar. Demo verisi açılışta DEĞİL,
  onboarding bitince `seedDemo()` ile yüklenir (`UserSettings.onboardingDone`, `hasSeeded`).
  `resetToDemo()` her şeyi silip demo verisini yeniden yükler (tema ve saatlik ücret korunur).
  Toplu veri değişiminden sonra `reloadAllData(ref)` çağır.
- Seed (`lib/data/seed/seed_data.dart`) sunum için ayarlı: 24-27'si arasında kurulunca skor ~70,
  Ay Sonu Tahmini "Dikkat", Giyim bütçesi aşılmış, Spor Salonu kullanılmıyor, hedefler %60/%25, seri 🔥3.
  Bu ayın işlemleri ayın günlerine sabit; son 3 gün bugüne göre. Değiştirirsen değerleri yeniden kontrol et.
- Router `routerProvider` (`core/router/app_router.dart`): onboarding bitmeden her yol `/onboarding`'e gider.
- Logo/ikon/splash: `ButcoraLogo` widget'ından `flutter test tool/generate_logo_test.dart` ile üretilir,
  ardından `dart run flutter_launcher_icons` ve `dart run flutter_native_splash:create`.
- Provider'lar `lib/data/providers.dart` içinde: her liste için `RepositoryListNotifier` (save/delete),
  `settingsProvider`, türetilmiş `accountBalancesProvider`, `totalBalanceProvider`, `categoriesByIdProvider`.
- İkonlar Hive'da string anahtar olarak saklanır (`AppIcons`), renkler `int` (ARGB).

## EKSTRALAR (Aylık Özet, widget, simülatör)
- Aylık Özet: `core/logic/monthly_wrap.dart` + `features/wrapped/`; hikâye ekranı `/wrapped`.
- Ana ekran widget'ı: `home_widget`, Kotlin `ButcoraWidgetProvider` + `res/layout/butcora_widget.xml`.
  Değerler `core/logic/widget_data.dart` (anahtarlar Kotlin ile aynı). "+ Ekle" -> `butcora://add`.
  AndroidManifest'te `flutter_deeplinking_enabled=false`: yerleşik deep link aynı adresi router'a verip
  "/"'a atıyordu; bağlantıları `HomeWidgetService` ile kendimiz işliyoruz. Geri açma.
- Widget testinde home_widget kanalları mock'lanır (`test/widget_test.dart`).
- Ya Olsaydı?: `core/logic/what_if.dart`, `/what-if`. Veriyi değiştirmez; kopya üzerinde skor yeniden hesaplanır.

## EKSTRALAR 2 (v2.0) – Duygusal Finans
- Ağaç: `core/logic/tree_logic.dart` + `features/home/widgets/butcora_tree.dart` (CustomPainter, sabit
  Random tohumu). Sürekli animasyon var: widget testlerinde `pumpAndSettle` yerine `pump(süre)` kullan.
- Soğuma Odası: `WishItem` modeli (Hive typeId 11/12), `core/logic/cooling_logic.dart`, `/cooling`.
- Pişmanlık: `Transaction.regret` (RegretAnswer, typeId 13), `core/logic/regret_logic.dart`, `/regret`,
  eşik `UserSettings.regretThreshold`. Sabit giderler `core/logic/fixed_costs.dart` (ikon: home/receipt/subscriptions).
- Bildirimler TEK yerden: `core/logic/reminders.dart` -> `remindersProvider` (app.dart) -> `scheduleAll`.
  Yeni hatırlatma eklerken buraya ekle; ayrı `cancelAll` çağırma. Payload = açılacak rota.
- Salla-Gizle: `core/logic/shake_detector.dart`, `core/services/privacy.dart`; `formatMoney` global
  `moneyHidden` bayrağına bakar. Hesap katmanının ürettiği cümlelerde `maskAmounts()` kullan.
- Hızlı giriş: `core/logic/quick_entry_parser.dart` (kural tabanlı, Türkçe İ/ı için `trLower`).
- Gelecekteki Sen: `core/logic/future_projection.dart`, `/future` (extra: senaryo aylık tasarrufu).
- Türkçe yüzde ekleri: `core/logic/tr_suffix.dart` (percentPossessive/Accusative/Ablative). `%X'i` elle yazma.
- Tutar + "-lik" ekini elle yazma (sayının okunuşuna göre değişir); cümleyi ekten kaçınarak kur.
- Ekran görüntüleri: Samsung demo modunda saat/pil değişmiyor; `docs/screenshots` üst çubuğu Pillow ile
  12:00/pil dolu olarak yeniden çizildi. Bildirim (WhatsApp vb.) düşen görüntüyü kullanma.
- Demo verisinde duygu anlatısı STRES üzerine kurulu (sunum notu buna dayanır): içgörü "Stresliyken … %48 daha
  fazla", pişmanlık "Stresliyken … %60'ından". Seed'deki duygu/pişmanlık etiketlerini değiştirirsen
  docs/SUNUM.md 7. adımı ve README örneklerini yeniden kontrol et.
- Ayarlar: "Örnek verileri yükle" = `resetToDemo()`; "Tüm verileri sil" = `clearAllData()` (varsayılan
  kategoriler + tek "Nakit" hesabı kalır, ayarlar korunur, `hasSeeded` true kalır ki demo geri gelmesin).
  Bildirimler ayrıca iptal edilmez: `reloadAllData` sonrası `remindersProvider` boş liste -> `scheduleAll`.
- Hakkında: `features/about/about_screen.dart`, `/about`; sürüm `package_info_plus` ile pubspec'ten.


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
- Proje yolu: `C:\dev\butcora` (gerçek klasör, junction yok). Tüm komutlar burada çalıştırılır.
  Kullanıcı klasörü yolunda "ı" olduğu için Dart analiz sunucusu ve Gradle orada sorun çıkarıyor.
- `PUB_CACHE=C:\dev\pub-cache`, `JAVA_HOME=C:\dev\jdk-21`, `ANDROID_HOME=C:\dev\android-sdk` (kullanıcı ortam değişkenleri).
- Visual Studio C++ henüz kurulu değil: hive_ce_flutter'ın native build hook'u yüzünden
  `flutter test` ve Windows masaüstü derlemesi çalışmaz. Doğrulama `flutter analyze` + telefonda `flutter run` ile yapılır.
- Android: AGP 9.5.2, Gradle 9.6.0, `compileSdk = 37` (androidx.core 1.19 gerektiriyor), core library
  desugaring açık (flutter_local_notifications). NDK 28.2 elle kuruldu. Bunları geri alma.

## VERİ KATMANI
- Modeller `lib/data/models/`, Hive adapter'ları `lib/data/hive/hive_adapters.dart` içindeki `@GenerateAdapters`
  ile üretilir. Model değişince: `dart run build_runner build --delete-conflicting-outputs`.
  `hive_adapters.g.yaml` tip ID'lerini sabitler; silme. Yeni alanlar nullable ya da varsayılanlı olmalı.
- `LocalDatabase` (`lib/data/local_database.dart`) kutuları açar, ilk açılışta `SeedData` yükler
  (`UserSettings.hasSeeded`). Seed tarihleri `DateTime.now()`'a göre hesaplanır.
- Provider'lar `lib/data/providers.dart` içinde: her liste için `RepositoryListNotifier` (save/delete),
  `settingsProvider`, türetilmiş `accountBalancesProvider`, `totalBalanceProvider`, `categoriesByIdProvider`.
- İkonlar Hive'da string anahtar olarak saklanır (`AppIcons`), renkler `int` (ARGB).

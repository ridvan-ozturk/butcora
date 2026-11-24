<p align="center">
  <img src="docs/logo.png" width="96" alt="BUTCORA logosu">
</p>

<h1 align="center">BUTCORA</h1>

<p align="center"><b>Sadece ne harcadığını değil, neden harcadığını da gör.</b></p>

<p align="center">
Türkçe arayüzlü, tamamen çevrimdışı çalışan kişisel bütçe uygulaması · Flutter · Mobil Uygulamalar dersi projesi
</p>

---

## Paisa'dan Farkımız

[Paisa](https://paisa-tracker.app) gibi uygulamalar harcamayı **kaydeder**. BUTCORA ise harcamayı **yorumlar**:

| Özellik | Ne yapar? |
|---|---|
| 📡 **Abonelik Radarı** | Aylık ve yıllık abonelik yükünü gösterir ("Yılda ₺18.859 ödüyorsun"). Yenilemeden bir gün önce bildirim gönderir, ödeme günü gelince gider işlemini kendisi oluşturur. 30 gündür "kullanıyorum" onayı almayan aboneliği 💤 rozetiyle işaretler ve iptal edersen yılda ne kadar tasarruf edeceğini söyler. |
| ⏱ **Emek Saati** | Harcamayı paraya değil zamana çevirir: tutar yazılırken canlı olarak "⏱ = 3 sa 20 dk çalışma" görünür. İstatistik'te "Bu ay harcamaların için X saat çalıştın" kartı vardır. |
| 😊 **Duygu Analizi** | Her gidere isteğe bağlı bir duygu (😊😐😢😡) eklenir. Uygulama duygu başına ortalama harcamayı karşılaştırıp gerçek veriden bir cümle çıkarır: "Stresliyken ortalama %40 daha fazla harcıyorsun." |
| 🩺 **Finansal Sağlık Skoru** | Bütçeye uyum, birikim oranı, abonelik yükü ve kayıt düzenliliğinden 0-100 arası bir skor. Dokununca bileşen dökümü ve en zayıf alanlara göre 3 kişisel öneri açılır. |
| 🐷 **Kumbara** | Emojili birikim hedefleri. "Günde ₺54,79 ayırmalısın" hesabı yapar, hedefe ulaşınca konfeti patlar. |
| 📉 **Ay Sonu Tahmini** | Bu ayın günlük ortalama harcamasıyla ayı kaç ₺ artıda ya da ekside kapatacağını tahmin eder: yeşil "Rahatsın", turuncu "Dikkat", kırmızı "Ay sonunda ₺X eksidesin". |
| 🔥 **Kayıt serisi** | Ana Sayfa'da "🔥 3 gün üst üste kayıt" rozeti; kayıt alışkanlığını oyunlaştırır. |
| 🎁 **Aylık Özet (Wrapped)** | "Kasım Özetin hazır" kartına dokununca Instagram hikâyesi gibi otomatik ilerleyen 8 kart açılır: toplam harcama, en çok harcanan kategori, emek saati karşılığı, en pahalı duygu, en çok harcanan gün, abonelik yükü, sağlık skoru ve gelecek ay için kişisel tavsiye. Rakamlar sayarak artar, son kart PNG olarak paylaşılır. |
| 📱 **Ana ekran widget'ı** | Android ana ekranında sağlık skoru ve bugünkü harcama; "+ Ekle" uygulamayı doğrudan işlem ekleme ekranında açar. Veri değiştikçe kendiliğinden güncellenir. |
| 🧪 **Ya Olsaydı? simülatörü** | Abonelikleri kapatıp kategorileri "%X azaltarak" senaryo kurarsın; aylık/yıllık tasarruf, emek saati karşılığı, Kumbara hedeflerine kaç gün erken ulaşacağın ve sağlık skorunun nasıl değişeceği (ör. "69 → 84") canlı görünür. Hiçbir veri değişmez. |

## Ekran Görüntüleri

| Tanıtım | Ana Sayfa | İşlem Ekle (Emek Saati) |
|:---:|:---:|:---:|
| <img src="docs/screenshots/00_onboarding.png" width="220"> | <img src="docs/screenshots/01_ana_sayfa.png" width="220"> | <img src="docs/screenshots/02_islem_ekle.png" width="220"> |
| **Sağlık Skoru Dökümü** | **Duygu Analizi** | **Abonelik Radarı** |
| <img src="docs/screenshots/05_saglik_skoru.png" width="220"> | <img src="docs/screenshots/03_duygu_analizi.png" width="220"> | <img src="docs/screenshots/04_abonelik_radari.png" width="220"> |
| **Kumbara** | **Ya Olsaydı? Simülatörü** | **Aylık Özet: Toplam** |
| <img src="docs/screenshots/06_kumbara.png" width="220"> | <img src="docs/screenshots/10_ya_olsaydi.png" width="220"> | <img src="docs/screenshots/07_ozet_toplam.png" width="220"> |
| **Aylık Özet: Duygu** | **Aylık Özet: Tavsiye ve Paylaş** | |
| <img src="docs/screenshots/08_ozet_duygu.png" width="220"> | <img src="docs/screenshots/09_ozet_tavsiye.png" width="220"> | |

### Ana ekran widget'ını ekleme (Android)

Ana ekranda boş bir yere basılı tut → **Widget'lar** → listeden **BUTCORA**'yı bul → 4×2 widget'ı sürükleyip bırak. Widget, uygulama açıldığında ve her kayıttan sonra güncellenir.

## Temel Özellikler

- **Hesaplar:** nakit, banka, kredi kartı; başlangıç bakiyesi ve güncel bakiye
- **Kategoriler:** ikon ve renk seçimi, gelir/gider ayrımı
- **İşlemler:** büyük tutar girişi, kategori ızgarası, tarih, not, duygu etiketi; arama, kategori/hesap filtresi, kaydırarak silme ve **Geri al**
- **Bütçeler:** kategori başına aylık limit, %80'de turuncu, %100'de kırmızı ilerleme çubuğu, geçen aydan kopyalama
- **İstatistik:** ay seçici, kategori dağılımı pasta grafiği, son 6 ayın gelir/gider sütun grafiği
- **Ayarlar:** açık/koyu/sistem tema, saatlik ücret, CSV dışa aktarma (Excel uyumlu), demo verisine sıfırlama
- **Diğer:** 3 sayfalık ilk açılış tanıtımı, kodla üretilmiş ikon ve açılış ekranı, Türkçe tarih ve ₺ biçimi, tamamen çevrimdışı

## Teknolojiler

| Alan | Paket |
|---|---|
| Arayüz | Flutter (Material 3), gömülü Poppins fontu |
| Durum yönetimi | `flutter_riverpod` |
| Yerel veritabanı | `hive_ce` + `hive_ce_flutter` (kod üretimli adapter'lar) |
| Grafikler | `fl_chart` |
| Bildirimler | `flutter_local_notifications` + `timezone` |
| Yönlendirme | `go_router` (alt menü için `StatefulShellRoute`) |
| Biçimlendirme | `intl` (tr_TR) |
| Ana ekran widget'ı | `home_widget` (Kotlin `AppWidgetProvider` + RemoteViews) |
| Diğer | `share_plus`, `confetti`, `flutter_launcher_icons`, `flutter_native_splash` |

## Mimari

Özellik bazlı (feature-first) klasör yapısı:

```
lib/
├── core/
│   ├── logic/        # SAF DART hesaplamalar (Flutter'a bağımlı değil, birim testli)
│   │   ├── health_score.dart        month_end_forecast.dart
│   │   ├── labor_time.dart          mood_insight.dart
│   │   ├── subscription_logic.dart  savings_logic.dart
│   │   ├── monthly_wrap.dart        what_if.dart
│   │   └── widget_data.dart  streak.dart  csv_export.dart  date_utils.dart
│   ├── services/     # bildirim ve ana ekran widget'ı servisleri
│   ├── router/       # go_router + onboarding yönlendirmesi
│   └── theme/  constants/  utils/  widgets/
├── data/
│   ├── models/       # Account, Category, Transaction, Budget, Subscription, SavingsGoal, UserSettings
│   ├── hive/         # @GenerateAdapters ile üretilen adapter'lar
│   ├── repositories/ # HiveRepository<T>, SettingsRepository
│   ├── seed/         # demo verisi
│   ├── local_database.dart
│   └── providers.dart
└── features/         # home, transactions, stats, budgets, subscriptions, goals,
                      # accounts, categories, settings, onboarding, more, shell,
                      # wrapped (Aylık Özet), what_if (simülatör)
```

### Veri akışı

```mermaid
flowchart LR
    UI["Ekran (ConsumerWidget)"] -- "ref.watch" --> P["Liste provider'ı<br/>RepositoryListNotifier"]
    UI -- "save / delete" --> P
    P -- "okuma / yazma" --> R["HiveRepository&lt;T&gt;"]
    R --> H[("Hive kutuları<br/>telefon belleği")]
    P -- "değişince" --> D["Türetilmiş provider'lar<br/>bakiye, skor, tahmin, seri"]
    D -- "saf fonksiyon çağrısı" --> L["core/logic<br/>(saf Dart)"]
    D -- "ref.watch" --> UI
```

Bir işlem kaydedildiğinde liste provider'ı Hive'a yazar ve state'i yeniler. Ona bağlı bakiye, sağlık skoru, ay sonu tahmini ve kayıt serisi provider'ları kendiliğinden yeniden hesaplanır, ekranlar güncellenir. Hesaplamalar `core/logic` altındaki saf fonksiyonlardadır; widget'larda hesap yapılmaz.

## Hesaplama Formülleri

### Finansal Sağlık Skoru (0-100)

| Bileşen | Ağırlık | Tam puan | Hesap |
|---|---:|---|---|
| Bütçeye uyum | **%35** | Hiçbir bütçe aşılmadı | Her bütçe: aşılmadıysa 1; aşıldıysa `1 − 2 × aşım oranı` (%50 ve üzeri aşımda 0). Bütçelerin ortalaması. Bütçe yoksa 0,5. |
| Birikim oranı | **%30** | Gelirin ≥ %20'si birikti | `(gelir − gider) / gelir`, son 30 gün; `oran / 0,20` (0-1 arasında sınırlanır) |
| Abonelik yükü | **%15** | Aylık abonelik ≤ gelirin %5'i | `%5` → 1, `%20` → 0, arası doğrusal |
| Kayıt düzenliliği | **%20** | Son 14 günün ≥ 10'unda kayıt | `kayıtlı gün / 10` |

`skor = Σ (bileşen puanı × ağırlık) × 100`. Etiketler: 80+ Çok iyi, 60+ İyi, 40+ Geliştirilebilir, altı Riskli. Öneriler en çok puan kaybedilen 3 bileşenden gelir ve kişiseldir (ör. "Giyim bütçeni %30 aştın").

### Ay Sonu Tahmini

```
günlük ortalama  = bu ay bugüne kadarki gider / bugünün gün numarası
tahmini gider    = bugüne kadarki gider + günlük ortalama × kalan gün
ay sonu net      = bu ayın geliri − tahmini gider
```

- `net < 0` → 🔴 "Ay sonunda ₺X eksidesin"
- `net < gelirin %20'si` → 🟠 "Dikkat"
- aksi halde → 🟢 "Rahatsın"

### Diğerleri

- **Emek Saati:** `dakika = tutar / saatlik ücret × 60` (ücret 0 veya boşsa gösterilmez)
- **Duygu içgörüsü:** Son 90 gün. Taban "Nötr" ortalamasıdır (en az 2 işlem); yoksa etiketsiz + nötr giderlerin ortalaması. En yüksek ortalamalı duygu (en az 2 işlem) `ortalama / taban − 1` ile karşılaştırılır; %10'dan küçük fark "belirgin değil" sayılır. En az 4 etiketli işlem gerekir.
- **Kumbara:** `günlük tutar = (hedef − biriken) / kalan gün`
- **Ya Olsaydı?:** Kategori temeli son 30 günün harcamasıdır (abonelik kategorisi hariç, iki kez sayılmasın). `aylık tasarruf = Σ kapatılan aboneliklerin aylık maliyeti + Σ (kategori temeli × azaltma oranı)`. Skor, senaryo uygulanmış kopya veriyle yeniden hesaplanır (kapatılan aboneliğin ödemeleri çıkarılır, azaltılan kategorilerin giderleri küçültülür). Kumbara: `yeni süre = kalan / (mevcut günlük hız + aylık tasarruf / 30)`.
- **Aylık Özet:** En pahalı duygu, ortalaması en yüksek ve en az 2 işlemi olan duygudur. Tavsiye önceliği: kullanılmayan abonelik → gelirden fazla harcama → en büyük kategoriyi %10 azaltma.
- **Abonelik yenileme:** Ödeme günü geçmiş her dönem için gider işlemi oluşur, tarih 1 ay (yıllıkta 12 ay) ileri alınır; 31 Ocak → 28 Şubat gibi ay sonu korunur.

## Kurulum

Gereksinimler: Flutter (stable), Android SDK. Uygulama internet gerektirmez.

```bash
git clone https://github.com/ridvan-ozturk/butcora2.git
cd butcora2
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Hive adapter'ları (repoda hazır, model değişince gerekli)
flutter run
```

Release APK:

```bash
flutter build apk --release
```

İlk açılışta 3 sayfalık tanıtım gelir; "Atla" veya "Başla" sonrası demo verisi yüklenir. Ayarlar > "Verileri sıfırla" ile demo verisi bugüne göre yeniden kurulur.

## Testler

```bash
flutter test
```

**Sonuç: 77 test, hepsi geçiyor** (`+77: All tests passed!`)

| Dosya | Kapsam | Test |
|---|---|---:|
| `test/logic/health_score_test.dart` | ağırlıklar, boş veri, ideal durum, bütçe aşımı, sıfır gelir, abonelik eşikleri, 0-100 sınırı | 9 |
| `test/logic/month_end_forecast_test.dart` | normal tahmin, ayın son günü, Şubat, sıfır gelir, Dikkat/Rahatsın sınırı, boş veri | 8 |
| `test/logic/labor_time_test.dart` | hesaplama, ücret 0/negatif/boş, biçimlendirme | 8 |
| `test/logic/mood_insight_test.dart` | boş veri, yetersiz etiket, nötr tabanı, genel taban, küçük fark | 6 |
| `test/logic/subscription_logic_test.dart` | toplamlar, 30 gün kuralı, yenileme, kaçırılan dönemler, yıllık, 31 Ocak → Şubat | 11 |
| `test/logic/streak_savings_test.dart` | kayıt serisi (boş, kırılma, ay geçişi), Kumbara günlük tutarı ve konfeti koşulu | 10 |
| `test/logic/csv_date_test.dart` | CSV biçimi, tarih yardımcıları (artık yıl) | 5 |
| `test/logic/what_if_test.dart` | boş veri, tasarruf ve emek saati, skor iyileşmesi, abonelik ödemesi eşleşmesi, Kumbara erken bitiş, tarihsiz hedef | 9 |
| `test/logic/monthly_wrap_test.dart` | boş veri, en çok kategori/gün, en pahalı duygu (≥2 işlem), ücret 0, tavsiye öncelikleri, Aralık → Ocak | 7 |
| `test/logic/widget_data_test.dart` | bugünkü harcama, boş veri, gece yarısı sınırı | 3 |
| `test/widget_test.dart` | onboarding → demo verisi → Ana Sayfa akışı | 1 |

---

Mobil Uygulamalar dersi projesi · 2026

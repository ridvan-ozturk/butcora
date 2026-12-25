<p align="center">
  <img src="docs/logo.png" width="96" alt="BUTCORA logosu">
</p>

<h1 align="center">BUTCORA</h1>

Mobil Uygulamalar dersi için Flutter ile Türkçe bir bütçe uygulaması yaptım. Gelir ve giderleri telefonda saklamak için Hive, ekrandaki bilgileri güncel tutmak için Riverpod kullandım. Uygulama internet olmadan çalışıyor.

<p align="center"><a href="https://github.com/ridvan-ozturk/butcora/releases/download/v2.2.0/BUTCORA-2.2.0.apk"><img src="docs/butcora-apk.svg" width="254" alt="BUTCORA APK indir · Android 7.0+ · v2.2.0 · 59,5 MB"></a></p>

## İlk açılışta ne göreceksin?

Tanıtımı geçince örnek işlemler yükleniyor. Böylece kendi bilgilerini girmeden grafikleri ve bütçeleri inceleyebilirsin. Hızlı giriş alanına **“kahve 85 dün”** yazmayı dene. Kaydetmeden önce uygulamanın yazdıklarından hangi tutarı, kategoriyi ve tarihi çıkardığını görebilirsin.

Kendi kayıtlarınla başlamak için Ayarlar’da **Tüm verileri sil (boş başla)** seçeneği var. Bu işlemden sonra kategoriler ve bir Nakit hesabı kalıyor. **Örnek verileri yükle** ise mevcut kayıtları silip örnekleri geri getiriyor. İki seçenek de kayıtları sildiği için saklamak istediğin işlemleri önce CSV olarak dışa aktar.

## Harcamalara neden duygu ekledim?

[Paisa](https://paisa-tracker.app) gibi bir bütçe uygulamasında harcamaları takip edebiliyorsun. Ben bir de **“Stresliyken ortalama ne kadar harcıyorum?”** sorusuna cevap aradım. Bunun için giderlere isteğe bağlı duygu etiketi ekledim. Uygulama yeterli kayıt olduğunda etiketlere göre ortalamaları karşılaştırıyor.

**Pişmanlık Testi** ile de aynı harcamaya birkaç gün sonra nasıl baktığını takip edebiliyorsun. Belirlediğin tutarın üzerindeki bir alışverişten üç gün sonra uygulama o alışverişten memnun kalıp kalmadığını soruyor. Sabit giderleri bu hesaba katmadım.

## Projede denediğim birkaç şey

- **Hızlı giriş.** “Market 450 stresli” ve “maaş 35000 gelir” gibi ifadeleri telefon üzerinde ayıran bir [metin ayrıştırıcı](lib/core/logic/quick_entry_parser.dart) yazdım. Türkçe karakterleri ve farklı tutar yazımlarını test ettim.
- **Soğuma Odası.** Almayı düşündüğün bir şeyi 24, 48 veya 72 saat bekletebiliyorsun. Süre bitince bildirim geliyor. Almaktan vazgeçtiğin tutarı birikim hedefine aktarabiliyorsun.
- **BUTCORA Ağacı.** Bütçenin durumunu bir ağaçla göstermeyi denedim. Puan yükseldikçe yapraklar çoğalıyor. Kumbaradaki birikim arttıkça daldaki meyve büyüyor.
- **Ya Olsaydı?** Bir aboneliği iptal etmenin veya bir kategoride daha az harcamanın bütçeye etkisini hesaplıyorum. Senaryoyu denerken asıl kayıtlar değişmiyor.
- **Salla-Gizle.** Telefonun hareket sensörünü kullanarak ekrandaki tutarları gizleyip tekrar gösterebileceğin bir özellik ekledim.

## Ekran Görüntüleri

| Tanıtım | Ana Sayfa: Ağaç + Skor | Akıllı Hızlı Giriş |
|:---:|:---:|:---:|
| <img src="docs/screenshots/00_onboarding.png" width="220"> | <img src="docs/screenshots/01_ana_sayfa.png" width="220"> | <img src="docs/screenshots/02_hizli_giris.png" width="220"> |
| **Ağacın neden böyle?** | **Salla-Gizle** | **Bekleyen Değerlendirmeler** |
| <img src="docs/screenshots/03_agac.png" width="220"> | <img src="docs/screenshots/04_salla_gizle.png" width="220"> | <img src="docs/screenshots/05_pismanlik_bekleyen.png" width="220"> |
| **Soğuma Odası** | **Pişmanlık + Duygu Analizi** | **Abonelik Radarı** |
| <img src="docs/screenshots/06_soguma_odasi.png" width="220"> | <img src="docs/screenshots/07_pismanlik_duygu.png" width="220"> | <img src="docs/screenshots/08_abonelik_radari.png" width="220"> |
| **Kumbara** | **Ya Olsaydı?** | **Gelecekteki Sen** |
| <img src="docs/screenshots/09_kumbara.png" width="220"> | <img src="docs/screenshots/10_ya_olsaydi.png" width="220"> | <img src="docs/screenshots/11_gelecek.png" width="220"> |
| **Aylık Özet: En çok** | **Aylık Özet: Tavsiye** | **İşlem Ekle (Emek Saati)** |
| <img src="docs/screenshots/12_ozet_kategori.png" width="220"> | <img src="docs/screenshots/13_ozet_tavsiye.png" width="220"> | <img src="docs/screenshots/14_islem_ekle.png" width="220"> |

### Ana ekran widget'ını ekleme (Android)

Ana ekranda boş bir yere basılı tut → **Widget'lar** → listeden **BUTCORA**'yı bul → 4×2 widget'ı sürükleyip bırak. Widget, uygulama açıldığında ve her kayıttan sonra güncellenir.

## Hesaplar ve istatistikler

Nakit, banka ve kredi kartı hesaplarını ayrı takip edebiliyorsun. Kategori başına aylık sınır koyup son altı ayın gelir ve giderlerini grafiklerde karşılaştırabilirsin. Abonelik Radarı yaklaşan ödemeleri hatırlatıyor. Saatlik ücretini girersen bir harcama için kaç saat çalışman gerektiğini de görebiliyorsun. Aylık özeti de görsel olarak paylaşabiliyorsun.

<details>
<summary>Hesaplar, bütçeler ve diğer ekranlar</summary>

- **Hesaplar:** nakit, banka, kredi kartı; başlangıç bakiyesi ve güncel bakiye
- **Kategoriler:** ikon ve renk seçimi, gelir/gider ayrımı
- **İşlemler:** büyük tutar girişi, kategori ızgarası, tarih, not, duygu etiketi; arama, kategori/hesap filtresi, kaydırarak silme ve **Geri al**
- **Bütçeler:** kategori başına aylık limit, %80'de turuncu, %100'de kırmızı ilerleme çubuğu, geçen aydan kopyalama
- **İstatistik:** ay seçici, kategori dağılımı pasta grafiği, son 6 ayın gelir/gider sütun grafiği
- **Ayarlar:** açık/koyu/sistem tema, saatlik ücret, CSV dışa aktarma (Excel uyumlu), demo verisine sıfırlama
- **Diğer:** 3 sayfalık ilk açılış tanıtımı, kodla üretilmiş ikon ve açılış ekranı, Türkçe tarih ve ₺ biçimi, tamamen çevrimdışı

</details>

## Kodu çalıştırmak istersen

Android için Flutter ve Android SDK gerekiyor. Ben yayımladığım [2.2.0 sürümünü](https://github.com/ridvan-ozturk/butcora/releases/tag/v2.2.0) Flutter 3.50.1 ile derledim.

```bash
git clone https://github.com/ridvan-ozturk/butcora.git
cd butcora
flutter pub get
flutter run
```

Hive için üretilen dosyalar depoda var. Modelleri değiştirirsen `dart run build_runner build --delete-conflicting-outputs` ile yeniden oluşturabilirsin.

APK oluşturmak için `flutter build apk --release` komutunu kullanabilirsin. Depodaki varsayılan ayar test anahtarını kullanıyor. GitHub’daki APK’yı ayrı bir yayın anahtarıyla imzaladım.

## Kodu nasıl düzenledim?

Hesaplamaları ekran kodundan ayırıp [lib/core/logic](lib/core/logic/) klasörüne koydum. Örneğin [ay sonu tahmini](lib/core/logic/month_end_forecast.dart) için bugüne kadarki günlük harcama ortalamasını ayın kalan günlerine uyguluyorum. Böylece hesabı kontrol etmek için uygulamayı açmam gerekmiyor.

<details>
<summary>Kullandığım paketler, klasörler ve veri akışı</summary>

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
| Sensör | `sensors_plus` (Salla-Gizle) |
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
│   │   ├── tree_logic.dart          cooling_logic.dart   regret_logic.dart
│   │   ├── quick_entry_parser.dart  shake_detector.dart  future_projection.dart
│   │   ├── reminders.dart  fixed_costs.dart  tr_suffix.dart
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
                      # wrapped (Aylık Özet), what_if (simülatör), cooling (Soğuma Odası),
                      # regret (Pişmanlık), future (Gelecekteki Sen)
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

</details>

<details>
<summary>Puanı, tahminleri ve birikim hedeflerini nasıl hesapladım?</summary>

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

### Diğer hesaplamalar

- **Emek Saati:** `dakika = tutar / saatlik ücret × 60` (ücret 0 veya boşsa gösterilmez)
- **Duygu içgörüsü:** Son 90 gün. Taban "Nötr" ortalamasıdır (en az 2 işlem); yoksa etiketsiz + nötr giderlerin ortalaması. En yüksek ortalamalı duygu (en az 2 işlem) `ortalama / taban − 1` ile karşılaştırılır; %10'dan küçük fark "belirgin değil" sayılır. En az 4 etiketli işlem gerekir.
- **Kumbara:** `günlük tutar = (hedef − biriken) / kalan gün`
- **Ya Olsaydı?:** Kategori temeli son 30 günün harcamasıdır (abonelik kategorisi hariç, iki kez sayılmasın). `aylık tasarruf = Σ kapatılan aboneliklerin aylık maliyeti + Σ (kategori temeli × azaltma oranı)`. Skor, senaryo uygulanmış kopya veriyle yeniden hesaplanır (kapatılan aboneliğin ödemeleri çıkarılır, azaltılan kategorilerin giderleri küçültülür). Kumbara: `yeni süre = kalan / (mevcut günlük hız + aylık tasarruf / 30)`.
- **Aylık Özet:** En pahalı duygu, ortalaması en yüksek ve en az 2 işlemi olan duygudur. Tavsiye önceliği: kullanılmayan abonelik → gelirden fazla harcama → en büyük kategoriyi %10 azaltma.
- **Pişmanlık Testi:** Eşiğin (varsayılan ₺500) üstündeki, sabit gider (kira, fatura, abonelik) olmayan giderler 3 gün sonra sorulur (30 günden eskiler sorulmaz). `pişmanlık oranı = 👎 sayısı / cevap sayısı`; içgörü en az 2 cevaplı, oranı en yüksek kategori ve duygudan kurulur.
- **BUTCORA Ağacı:** Skor 0-39 çıplak (yaprak yoğunluğu 0→0,25, düşen yapraklar), 40-69 yeşil (0,5→0,8), 70-100 gür (0,85→1) + `3 + (skor−70)×9/30` altın çiçek. Meyve yarıçapı kumbara hedefinin doluluk oranıyla büyür.
- **Gelecekteki Sen:** `aylık birikim = son 90 günün (gelir − gider) × 30/90 (+ senaryo tasarrufu)`; `N yıl sonra = bugünkü bakiye + aylık birikim × 12N`. Hedefler tarihi yakın olan önce sırayla doldurulur. Enflasyon/faiz yok.
- **Salla-Gizle:** Yerçekimsiz ivme > 14 m/s² olan en az 3 tepe, 0,9 sn içinde (tepeler arası ≥ 80 ms), sonrasında 1,5 sn bekleme.
- **Abonelik yenileme:** Ödeme günü geçmiş her dönem için gider işlemi oluşur, tarih 1 ay (yıllıkta 12 ay) ileri alınır; 31 Ocak → 28 Şubat gibi ay sonu korunur.

</details>

## Testler

Ayın son gününde tahminin ne olacağı, 31 Ocak’ta başlayan bir aboneliğin Şubat’ta hangi gün yenileneceği ve “1.250,50” gibi tutarların nasıl okunacağı için testler yazdım.

```bash
flutter test
```

Test paketinde 19 dosyaya yayılmış 136 test var. Windows’ta Hive CE Flutter yerel bileşenlerini derlemek için bir C derleyicisi gerekir.

<details>
<summary>Test dosyaları ve kontrol ettiğim durumlar</summary>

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
| `test/logic/monthly_wrap_test.dart` | boş veri, en çok kategori/gün (sabit giderler hariç), en pahalı duygu (≥2 işlem), ücret 0, tavsiye öncelikleri, Aralık → Ocak | 8 |
| `test/logic/widget_data_test.dart` | bugünkü harcama, boş veri, gece yarısı sınırı | 3 |
| `test/logic/quick_entry_parser_test.dart` | örnek yazımlar, tutar biçimleri (1.250,50 / 2k / 35 bin), göreli tarihler, eş anlamlılar, Türkçe İ/ı, gelir/gider, not | 18 |
| `test/logic/regret_logic_test.dart` | sorulacak harcamalar (eşik, 3 gün, 30 gün, sabit gider), kategori/duygu içgörüsü, Türkçe yüzde ekleri | 10 |
| `test/logic/cooling_logic_test.dart` | geri sayım, hazır olma, ilerleme, kurtarılan para, Aldım işlemi | 7 |
| `test/logic/reminders_test.dart` | abonelik/soğuma/pişmanlık bildirimleri, geçmiş ve kararı verilenler hariç, kimlik çakışması | 4 |
| `test/logic/shake_detector_test.dart` | eşik altı, tek darbe, 3 tepe, pencere, bekleme süresi | 6 |
| `test/logic/tree_logic_test.dart` | evre sınırları (40/70), yaprak ve çiçek, meyveler, açıklama | 5 |
| `test/logic/future_projection_test.dart` | 90 gün ortalaması, 1/5/10 yıl, hedef sırası, senaryo (kapatılan abonelik maliyetten düşer), ay sonu | 7 |
| `test/clear_all_data_test.dart` | verilerin silinmesi, varsayılan hesap ve kategoriler, ayarların korunması, demo verisinin geri gelmemesi | 1 |
| `test/widget_test.dart` | onboarding → demo verisi → Ana Sayfa akışı | 1 |

</details>

Mobil Uygulamalar dersi · 2026

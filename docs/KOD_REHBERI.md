# BUTCORA – Kod Rehberi (15 dakikada proje)

Bu belge, kodla ilgili sorulara hazırlık için projenin nasıl çalıştığını sade bir dille anlatır. Dosya bağlantıları tıklanabilir; satır numaraları v2.1 içindir.

**Tek cümleyle mimari:** Veri Hive'da durur → repository ile okunur/yazılır → Riverpod provider'ları veriyi ekranlara dağıtır → hesaplamalar Flutter'dan bağımsız **saf Dart fonksiyonlarında** yapılır → ekranlar sadece gösterir.

---

## 1. Klasör yapısı (3 dk)

```
lib/
├── main.dart              Uygulama başlangıcı: Hive'ı açar, Riverpod'a verir
├── app.dart               MaterialApp, tema, router, bildirim ve widget güncellemeleri
├── core/                  Özelliklerden bağımsız ortak parçalar
│   ├── logic/             ★ SAF DART HESAPLAMALAR (skor, tahmin, ağaç, ayrıştırıcı...)
│   ├── services/          Telefona dokunan servisler (bildirim, ana ekran widget'ı, sallama)
│   ├── router/            Sayfa yolları (go_router)
│   ├── theme/ constants/  Renkler, Poppins, ikonlar
│   └── utils/ widgets/    ₺ biçimlendirme, ortak küçük widget'lar
├── data/                  Veri katmanı
│   ├── models/            Account, Category, Transaction, Budget, Subscription, SavingsGoal, WishItem, UserSettings
│   ├── hive/              Hive adapter'ları (koddan üretilir, elle yazılmaz)
│   ├── repositories/      HiveRepository<T>: tek bir kutu için ekle/sil/listele
│   ├── seed/              Demo verisi
│   ├── local_database.dart  Tüm kutuları açan sınıf
│   └── providers.dart     Veri provider'ları (Riverpod)
└── features/              Her özellik kendi klasöründe: ekranlar + o özelliğe özel provider'lar
    home, transactions, stats, budgets, subscriptions, goals, cooling, regret,
    what_if, future, wrapped, accounts, categories, settings, onboarding, more, shell
test/
├── logic/                 core/logic için birim testleri (135 testin 134'ü)
└── widget_test.dart       Onboarding → demo verisi → Ana Sayfa akış testi
```

**Hocaya söylenecek:** "Feature-first yapı kullandık: her özellik kendi klasöründe. Ortak hesaplamaları `core/logic` altına, veriyi `data` altına ayırdık. Böylece bir ekranı değiştirmek hesaplamayı, hesaplamayı değiştirmek ekranı bozmuyor."

---

## 2. Veri Hive'dan ekrana nasıl geliyor? (5 dk)

Örnek: Ana Sayfa'daki **toplam bakiye** ve **işlem listesi**.

```mermaid
flowchart LR
    A["main.dart<br/>LocalDatabase.open()"] --> B["databaseProvider<br/>(override)"]
    B --> C["transactionsProvider<br/>RepositoryListNotifier"]
    C --> D["totalBalanceProvider<br/>healthScoreProvider<br/>monthEndForecastProvider"]
    C --> E["Ekran: ref.watch(...)"]
    D --> E
    E -- "save()" --> C
    C -- "box.put()" --> H[("Hive kutusu")]
```

**Adım adım:**

1. **Açılış** – [`main.dart`](../lib/main.dart) satır 20: `LocalDatabase.open()` Hive'ı başlatır, adapter'ları kaydeder ve her model için bir kutu (box) açar ([`local_database.dart`](../lib/data/local_database.dart) satır 42–60). Ardından satır 27'de bu nesne Riverpod'a verilir: `databaseProvider.overrideWithValue(db)`.

2. **Repository** – [`hive_repository.dart`](../lib/data/repositories/hive_repository.dart): Her kutu için aynı genel sınıf: `getAll()`, `save()` (`box.put(id, item)`), `delete()`. Bütün modeller bunu kullanıyor; her model için ayrı repository yazmadık.

3. **Liste provider'ı** – [`providers.dart`](../lib/data/providers.dart) satır 21–47, `RepositoryListNotifier<T>`:
   ```dart
   List<T> build() => _load();          // ilk açılışta Hive'dan oku
   Future<void> save(T item) async {
     await _repo.save(item);            // Hive'a yaz
     state = _load();                   // state değişti → dinleyen her şey yeniden çizilir
   }
   ```
   `transactionsProvider`, `accountsProvider`, `goalsProvider`... hepsi bu tek sınıftan üretiliyor (satır 49 ve sonrası).

4. **Türetilmiş provider'lar** – Başka provider'ları `ref.watch` ile izleyip hesap yapan provider'lar. Örneğin `totalBalanceProvider` ([`providers.dart`](../lib/data/providers.dart) satır 150) hesap bakiyelerini topluyor. `healthScoreProvider` ve `monthEndForecastProvider` ise [`home_providers.dart`](../lib/features/home/home_providers.dart) içinde.

5. **Ekran** – Örneğin [`forecast_card.dart`](../lib/features/home/widgets/forecast_card.dart) satır 15: `final f = ref.watch(monthEndForecastProvider);` Widget sadece sonucu gösteriyor, hesap yapmıyor.

**Sihir şurada:** Hızlı girişten bir işlem kaydedilince `transactionsProvider` değişir. Ona `ref.watch` ile bağlı olan bakiye, sağlık skoru, **ağaç**, ay sonu tahmini, Wrapped ve ana ekran widget'ı kendiliğinden yeniden hesaplanır. Hiçbir yerde "şimdi skoru güncelle" diye elle çağrı yok.

**Hocaya söylenecek:** "Riverpod'da veri tek yönlü akıyor: Hive → provider → ekran. Ekran değişiklik isteyince notifier önce Hive'a yazıyor, sonra state'i yeniliyor; ona bağlı her şey otomatik güncelleniyor."

---

## 3. Sağlık skoru kodda nerede? (3 dk)

**Dosya:** [`lib/core/logic/health_score.dart`](../lib/core/logic/health_score.dart). Flutter import'u yok; sadece Dart.

- **Ağırlıklar** (satır 67–70): bütçe `0.35`, birikim `0.30`, abonelik `0.15`, düzenlilik `0.20`.
- **Ana fonksiyon** `computeHealthScore(...)` (satır 91): dört bileşeni hesaplar ve `puan = değer × ağırlık × 100` değerlerini toplar.
  ```dart
  final components = [
    _budgetComponent(...),        // satır 123
    _savingsComponent(...),       // satır 203
    _subscriptionComponent(...),  // satır 228
    _regularityComponent(...),    // satır 257
  ];
  final total = components.fold(0.0, (sum, c) => sum + c.points);
  ```
- Her bileşen 0–1 arası bir `value`, ekranda görünen bir `detail` ("Son 30 günde gelirinin %7'sini biriktirdin") ve bir `tip` (öneri) döndürür.
- **Öneriler:** En çok puan kaybedilen 3 bileşenin önerisi seçilir.
- **Bağlantı:** [`home_providers.dart`](../lib/features/home/home_providers.dart) satır 20'deki `healthScoreProvider` bu fonksiyonu işlemler, bütçeler ve aboneliklerle çağırır. Ağaç da (`treeStateProvider`, satır 33) skoru buradan alır.

| Bileşen | Kural |
|---|---|
| Bütçeye uyum | Aşılmayan bütçe 1 puan; %X aşımda `1 − 2X` (%50 aşımda 0); bütçe yoksa 0,5 |
| Birikim | Son 30 gün `(gelir − gider) / gelir`; %20 ve üstü tam puan |
| Abonelik | Aylık abonelik / gelir: %5 ve altı 1, %20 ve üstü 0 |
| Düzenlilik | Son 14 günün kaçında kayıt var; 10 gün tam puan |

---

## 4. Ay sonu tahmini kodda nerede? (2 dk)

**Dosya:** [`lib/core/logic/month_end_forecast.dart`](../lib/core/logic/month_end_forecast.dart), fonksiyon `forecastMonthEnd` (satır 42).

```dart
final elapsedDays = now.day;                                 // bugün dahil geçen gün
final remaining = daysInMonth(now.year, now.month) - now.day;
final dailyAverage = spent / elapsedDays;                    // satır 60
final projectedExpense = spent + dailyAverage * remaining;   // satır 61
final net = income - projectedExpense;                       // satır 62
```

- `net < 0` → kırmızı "Ay sonunda ₺X eksidesin"
- `net < gelir × 0,20` (`warningRatio`, satır 40) → turuncu "Dikkat"
- aksi halde → yeşil "Rahatsın"

Bu ayın dışındaki ve ileri tarihli işlemler sayılmıyor. **Testler:** [`test/logic/month_end_forecast_test.dart`](../test/logic/month_end_forecast_test.dart): ayın son günü, Şubat, sıfır gelir, %20 sınırı.

---

## 5. Bir özellik eklemek için hangi dosyalara dokunulur? (2 dk)

Gerçek örnek: **Soğuma Odası** (sırayla):

| # | Dosya | Ne yapıldı |
|---|---|---|
| 1 | [`data/models/wish_item.dart`](../lib/data/models/wish_item.dart) | Yeni model: isim, tutar, kategori, süre, durum |
| 2 | [`data/hive/hive_adapters.dart`](../lib/data/hive/hive_adapters.dart) | `AdapterSpec<WishItem>()` eklendi → `dart run build_runner build` adapter'ı üretti |
| 3 | [`data/local_database.dart`](../lib/data/local_database.dart) | `wishes` kutusu açıldı; demo yükleme ve sıfırlamaya eklendi |
| 4 | [`data/providers.dart`](../lib/data/providers.dart) | `wishesProvider` = `RepositoryListNotifier<WishItem>` (yeni sınıf yazmadan) |
| 5 | [`core/logic/cooling_logic.dart`](../lib/core/logic/cooling_logic.dart) | Saf hesaplar: kalan süre, hazır mı, kurtarılan para |
| 6 | [`test/logic/cooling_logic_test.dart`](../test/logic/cooling_logic_test.dart) | 7 birim testi |
| 7 | [`features/cooling/cooling_screen.dart`](../lib/features/cooling/cooling_screen.dart) | Ekran: `ref.watch(wishesProvider)` ile listeler, `save()` ile kaydeder |
| 8 | [`core/router/app_router.dart`](../lib/core/router/app_router.dart) | `/cooling` yolu |
| 9 | [`features/more/more_screen.dart`](../lib/features/more/more_screen.dart) + Ana Sayfa kartı | Menüden ve Ana Sayfa'dan erişim |
| 10 | [`core/logic/reminders.dart`](../lib/core/logic/reminders.dart) | Süre dolunca bildirim (tüm bildirimler tek listede) |

**Kural:** Hesap → `core/logic` + test; veri → `data`; görünüm → `features/<özellik>`. Hesaplama içermeyen bir özellik (ör. yeni bir ayar) için yalnızca model, provider ve ekran yeterli.

---

## Olası kod soruları – kısa cevaplar

- **"Neden hesapları widget'ın içine yazmadınız?"** Test edilebilsin diye. `core/logic` Flutter'a bağımlı değil; `flutter test` ile ekran açmadan saniyeler içinde 134 birim testi çalışıyor.
- **"Riverpod yerine setState olmaz mıydı?"** Aynı veri (işlemler) 10'dan fazla ekran ve hesapta kullanılıyor. setState ile her birini elle güncellemek gerekirdi; Riverpod'da bağımlılıklar kendiliğinden güncelleniyor.
- **"Hive adapter'ı nedir?"** Dart nesnesini diske yazılacak byte'lara çeviren kod. `@GenerateAdapters` ile otomatik üretiliyor ([`hive_adapters.g.dart`](../lib/data/hive/hive_adapters.g.dart)); alan ID'leri `hive_adapters.g.yaml`'da sabit, böylece eski veriler bozulmuyor.
- **"Bildirimler nasıl çalışıyor?"** [`reminders.dart`](../lib/core/logic/reminders.dart) tüm hatırlatmaları (abonelik, soğuma, pişmanlık) tek listede hesaplıyor; [`app.dart`](../lib/app.dart) bu liste değişince `flutter_local_notifications` ile hepsini yeniden kuruyor.
- **"Demo verisi nereden?"** [`seed_data.dart`](../lib/data/seed/seed_data.dart); tarihler bugüne göre hesaplanıyor, onboarding bitince yükleniyor.
- **"Kaç satır kod?"** `lib/` altında üretilmiş dosyalar hariç yaklaşık 11.400 satır Dart.

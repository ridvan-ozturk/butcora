# BUTCORA – Demo Akışı (3-4 dakika)

**Hazırlık (sunumdan önce):**
- BUTCORA widget'ını ana ekrana ekle (ana ekranda boş yere basılı tut → Widget'lar → BUTCORA).
- Telefon koyu temada, uygulama Ana Sayfa'da açık.
- Gerekirse Ayarlar > "Verileri sıfırla ve demo verisini yükle" ile demo verisini o güne göre yenile.
- Bildirim izni açık olsun.
- Sunum öncesi bir kez Kumbara'ya gir; Yaz Tatili %60 görünmeli (konfeti demosu bunun üstüne kurulu).

| # | Süre | Ekran / Eylem | Söylenecek cümle |
|---|---|---|---|
| 1 | 0:00 | (İsteğe bağlı) Tanıtım ekranının görüntüsü veya uygulamanın açılışı: zümrüt zemin, altın "B" | "BUTCORA, internetsiz çalışan bir bütçe uygulaması; ama asıl farkı, sadece ne harcadığınızı değil, neden harcadığınızı da göstermesi." |
| 2 | 0:15 | **Ana Sayfa** üstü: 🔥 seri rozeti ve **Sağlık Skoru (~70)** | "Açılışta 0'dan dolan bu gösterge Finansal Sağlık Skorum; dört bileşenden hesaplanıyor." |
| 3 | 0:30 | Skora dokun → **döküm ve öneriler** | "Bütçe, birikim, abonelik ve düzenlilik puanlarını görüyorum; öneriler genel değil, benim verimden geliyor: 'Giyim bütçeni %30 aştın' gibi." |
| 4 | 0:55 | Kapat, aşağı kaydır → **Ay Sonu Tahmini (turuncu "Dikkat")** | "Bu gidişle ayı gelirimin %20'sinden azını biriktirerek kapatacağımı, yani dikkat etmem gerektiğini söylüyor." *(Rakam demo gününe göre değişir; ekranda yazanı oku.)* |
| 5 | 1:10 | **"İşlem ekle"** → `1250` yaz | "Tutarı yazarken hemen altında bunun 5 saatlik emeğim olduğunu görüyorum; bu Emek Saati özelliği." |
| 6 | 1:30 | Kategori seç, duygu olarak **😡 Stresli** seç → Kaydet | "Her harcamaya isteğe bağlı bir duygu ekleyebiliyorum." |
| 7 | 1:45 | **İstatistik** → aşağı kaydır → **Duygu analizi** | "Uygulama bu etiketlerden kendi içgörüsünü çıkarıyor: üzgünken nötre göre daha fazla harcıyorum. Yukarıda da bu ay kaç saat çalıştığımın karşılığını harcadığım yazıyor." |
| 8 | 2:15 | **Daha Fazla → Abonelik Radarı** | "Yıllık abonelik yükümü gösteriyor; Spor Salonu'nu 52 gündür kullandığımı onaylamadığım için 'kullanılmıyor olabilir' diyor ve iptal edersem yılda 14.400 ₺ tasarruf edeceğimi hesaplıyor. Yenilemeden bir gün önce de bildirim geliyor." |
| 9 | 2:45 | Geri → **Kumbara** → Yaz Tatili'ne **Para ekle `12000`** | "Hedefe ulaşmak için günde ne kadar ayırmam gerektiğini söylüyor; hedef dolunca da..." *(konfeti)* "...kutluyor." |
| 10 | 3:10 | **Daha Fazla → Ya Olsaydı?** → Spor Salonu'nu kapat, Market'i %30 azalt | "Ya Spor Salonu'nu iptal edip markette %30 tasarruf etseydim? Yılda ne kadar biriktireceğimi, kaç saat daha az çalışacağımı, hedeflerime kaç gün erken ulaşacağımı ve skorumun 69'dan 84'e çıkacağını anında görüyorum; ama verim değişmiyor." |
| 11 | 3:35 | Ana Sayfa → **🎁 Kasım Özetin hazır** → 2-3 kart geç | "Ay sonunda Instagram hikâyesi gibi bir özet hazırlanıyor: en pahalı duygum, en çok harcadığım gün, Aralık için tavsiye. Son kart tek dokunuşla resim olarak paylaşılıyor." |
| 12 | 3:55 | Telefonun **ana ekranı → BUTCORA widget'ı** → "+ Ekle" | "Uygulamayı açmadan skorumu ve bugünkü harcamamı görüyorum; '+ Ekle' doğrudan işlem ekranını açıyor." |
| 13 | 4:10 | Kapanış | "Tüm veriler sadece telefonda, Hive'da tutuluyor. Hesaplamalar saf Dart fonksiyonlarında ve 77 testle doğrulanıyor." |

> Süre sıkışırsa 10. adımı (Bütçeler yerine) ve 11. adımı kısaltın; widget'ı sunumdan önce ana ekrana ekleyin.

> Not: Adım 9'daki para ekleme kalıcıdır. Tekrar demo yapacaksan Ayarlar > "Verileri sıfırla" ile geri al.

---

## Hocanın Sorabileceği Sorular

**1. Neden Hive? Neden SQLite değil?**
Uygulama tamamen çevrimdışı ve veriler basit nesneler (hesap, işlem, abonelik...); karmaşık ilişkisel sorgu gerekmiyor. Hive saf Dart ile yazılmış, anahtar-değer tabanlı ve hızlı. Adapter'lar `hive_ce_generator` ile koddan üretiliyor, yani SQL şeması ve migration yazmaya gerek kalmıyor. Bakımı süren topluluk sürümü `hive_ce`'yi kullandık.

**2. Sağlık skoru nasıl hesaplanıyor?**
Dört bileşen var: bütçeye uyum %35, birikim oranı (son 30 gün, %20 birikim tam puan) %30, abonelik yükünün gelire oranı (%5 ve altı tam, %20 ve üstü sıfır) %15, son 14 günde kayıt düzenliliği %20. Her bileşen 0-1 arası puanlanır ve ağırlıkla çarpılıp toplanır. Öneriler en çok puan kaybettiren üç bileşenden geliyor.

**3. Veriler nerede tutuluyor? Güvende mi?**
Yalnızca telefonda, uygulamanın kendi depolama alanındaki Hive kutularında. İnternet izni kullanılmıyor, sunucu yok, hiçbir veri dışarı gönderilmiyor; bildirimler de telefonda üretiliyor. Kullanıcı isterse CSV olarak kendisi dışa aktarabiliyor.

**4. Ay sonu tahmini neye göre yapılıyor?**
Bu ay bugüne kadarki giderin günlük ortalaması alınıyor ve kalan gün sayısıyla çarpılıp eklenerek ay sonu gideri tahmin ediliyor. Bu ayın gelirinden çıkarılıyor. Sonuç eksiyse kırmızı, gelirin %20'sinden azsa turuncu "Dikkat", fazlaysa yeşil "Rahatsın".

**5. Kodun doğru çalıştığını nasıl gösterdiniz? / Mimari neden böyle?**
Hesaplamaları widget'lardan ayırıp `lib/core/logic` altında Flutter'a bağımlı olmayan saf Dart fonksiyonları olarak yazdık. Bu sayede 77 testle test edebildik; boş veri, sıfır gelir, ayın son günü, 31 Ocak → Şubat gibi sınır durumları da dahil. Durum yönetiminde Riverpod kullanıyoruz: bir işlem kaydedilince ona bağlı bakiye, skor ve tahmin provider'ları kendiliğinden yeniden hesaplanıyor.

**Ek – "Duygu analizi gerçek veriden mi?"**
Evet. Kullanıcının duygu etiketli giderlerinin duygu başına ortalaması alınıyor ve "Nötr" ortalamasıyla karşılaştırılıyor. En az 4 etiketli işlem yoksa ya da fark %10'un altındaysa uygulama abartılı bir cümle kurmuyor, bunu açıkça söylüyor.

**Ek – "Ya Olsaydı? simülatörü verileri değiştiriyor mu?"**
Hayır. Ekran kendi geçici durumunu tutuyor; `simulateWhatIf` fonksiyonu verinin bir kopyası üzerinde senaryoyu uygulayıp sağlık skorunu aynı formülle yeniden hesaplıyor. Ekrandan çıkınca her şey eski haline döner.

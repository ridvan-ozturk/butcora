# BUTCORA – Sunum Akışı (5 dakika)

**Ana fikir: Duygusal Finans.** Harcamalarımızı çoğu zaman mantık değil duygu yönetir. BUTCORA bu duyguları görünür kılar, dürtüleri yavaşlatır ve iyi alışkanlıkları ödüllendirir.

## Hazırlık (sunumdan önce)

- Ayarlar > **Verileri sıfırla ve demo verisini yükle**: demo verisi o güne göre kurulur.
- Telefon **koyu temada**, BUTCORA **Ana Sayfa'da** açık. **Salla-Gizle açık** olsun.
- Bildirim izni verilmiş olsun.
- (İsteğe bağlı) Ana ekrana BUTCORA widget'ını ekle.
- Akış sırasında para ekleme ve karar verme kalıcıdır; tekrar prova edeceksen her seferinde sıfırla.

## Akış

| # | Süre | Ekran / eylem | Söylenecek cümle |
|---|---|---|---|
| 1 | 0:00 | **Ana Sayfa: BUTCORA Ağacı** | "BUTCORA'nın kalbinde bu ağaç var: finansal sağlığımı yansıtıyor. Skorum 69, yaprakları yeşil; 70'i geçince altın çiçekler açacak. Dallardaki meyveler kumbara hedeflerim, doldukça büyüyorlar." |
| 2 | 0:25 | Ağaca dokun → **"Ağacın neden böyle?"** → kapat | "Ağaç bana neden böyle olduğunu ve onu nasıl büyüteceğimi söylüyor." |
| 3 | 0:45 | **Hızlı giriş** satırına `kahve 85 dün stresli` yaz → önizleme → **Kaydet** | "Kayıt girmek 3 saniye: tek satır yazıyorum. Tutarı, kategoriyi, dünü ve duygumu internetsiz anlıyor, kaydetmeden önce gösteriyor." |
| 4 | 1:10 | Telefonu **salla** → tutarlar ₺••• → tekrar salla | "Toplu taşımada biri ekrana baksa, telefonu sallamam yeterli; bütün tutarlar gizleniyor. Tekrar salladığımda geri geliyor." |
| 5 | 1:35 | **Soğuma Odası** kartı → Kablosuz kulaklık → **Karar ver** → **🏖️ Yaz Tatili** çipini seç → **Vazgeçtim** | "Canım bir şey çektiğinde hemen almıyorum; buraya bırakıyorum. Süre dolunca soruyor. Vazgeçtim: bu para tatil hedefime gitti. Bu oda bana şimdiye kadar 8 bin lira kurtardı." |
| 6 | 2:15 | Ana Sayfa → **Bekleyen değerlendirmeler** → Gece siparişi: **👎 Pişmanım** | "Büyük harcamalardan 3 gün sonra 'memnun musun?' diye soruyor." |
| 7 | 2:35 | **İstatistik** → aşağı kaydır → **Duygu analizi + Pişmanlık analizi** | "Cevaplar birikince kendimle ilgili gerçeği görüyorum: stresliyken nötr günlerime göre yaklaşık %50 daha fazla harcıyorum ve stresliyken yaptığım harcamaların çoğundan pişman oluyorum." |
| 8 | 3:10 | Daha Fazla → **Ya Olsaydı?** → Spor Salonu'nu kapat, Market'i %30 azalt | "Peki ne değiştirmeliyim? Spor salonunu iptal edip markette %30 tasarruf etsem yılda ne kadar biriktireceğimi, hedeflerime kaç gün erken ulaşacağımı, skorumun nasıl yükseleceğini anında görüyorum." |
| 9 | 3:40 | **"Bu senaryoyla 10 yıl sonrasını gör"** | "Gelecekteki Ben: bu küçük değişiklik 10 yılda yüz binlerce liraya dönüşüyor." |
| 10 | 4:05 | Ana Sayfa → **🎁 Kasım Özetin hazır** → 3-4 kart geç → **Paylaş**'ı göster | "Ay sonunda Instagram hikâyesi gibi bir özet geliyor: en çok nereye harcadım, en pahalı duygum ne oldu, Aralık için ne yapmalıyım. Tek dokunuşla paylaşılabiliyor." |
| 11 | 4:40 | Kapanış | "Hepsi tamamen çevrimdışı; veriler sadece telefonda. Hesaplamaların tamamı saf Dart fonksiyonlarında ve 135 birim testiyle doğrulanıyor." |

> **Süre sıkışırsa:** 2. ve 9. adımı atla. **Salla-Gizle çalışmazsa** (ör. masada sallamak zor): Ana Sayfa'daki 👁 göz düğmesine dokun.

---

## Hocanın Sorabileceği Sorular

**1. Neden Hive? Neden SQLite değil?**
Uygulama tamamen çevrimdışı ve veriler basit nesneler (hesap, işlem, istek...); karmaşık ilişkisel sorgu gerekmiyor. Hive saf Dart ile yazılmış, hızlı bir anahtar-değer veritabanı. Adapter'lar koddan üretiliyor (`hive_ce_generator`), SQL şeması ve migration yazmaya gerek kalmıyor. Yeni alanlar (ör. pişmanlık cevabı) eski kayıtları bozmadan eklenebiliyor.

**2. Sağlık skoru nasıl hesaplanıyor?**
Dört bileşen: bütçeye uyum %35, birikim oranı (son 30 gün, %20 birikim tam puan) %30, abonelik yükünün gelire oranı (%5 ve altı tam, %20 ve üstü sıfır) %15, son 14 günde kayıt düzenliliği %20. Ağaç da doğrudan bu skordan besleniyor: 0-40 çıplak, 40-70 yeşil, 70+ çiçekli.

**3. Veriler nerede tutuluyor? Güvende mi?**
Yalnızca telefonda, uygulamanın kendi depolama alanındaki Hive kutularında. İnternet kullanılmıyor, sunucu yok; bildirimler bile telefonda üretiliyor. Hızlı giriş ayrıştırıcısı da tamamen çevrimdışı. Salla-Gizle ise ekrandaki tutarları başkalarından gizliyor.

**4. Duygu ve pişmanlık içgörüleri gerçek veriden mi?**
Evet. Duygu analizi, etiketli giderlerin duygu başına ortalamasını "Nötr" ortalamasıyla karşılaştırıyor. Pişmanlık analizi, 3 gün sonra verilen 👍/😐/👎 cevaplarından kategori ve duygu başına pişmanlık oranı hesaplıyor. Yeterli veri yoksa (ör. bir grupta 2'den az cevap) uygulama abartılı bir cümle kurmuyor, bunu açıkça söylüyor.

**5. Hızlı giriş nasıl anlıyor? Yapay zekâ mı?**
Hayır, internet gerektirmeyen kural tabanlı bir ayrıştırıcı. Metni kelimelere bölüyor ve sırayla şunları buluyor: tarih ifadeleri (dün, pazartesi, 3 gün önce), ilk sayıyı tutar olarak (1.250,50 / 2k / 35 bin), duygu kelimeleri ve kategori (kategori adı veya eş anlamlılar: benzin → Ulaşım, migros → Market). Türkçe büyük-küçük harf (İ/ı) ayrıca ele alınıyor. 18 birim testi var.

**6. Salla-Gizle neden yanlışlıkla tetiklenmiyor?**
Yerçekimi çıkarılmış ivme 1,4 g'yi geçen en az 3 güçlü tepe, 0,9 saniye içinde gelmeli. Tek bir darbe (masaya bırakma) ya da yürüme bu koşulu sağlamıyor. Bir sallamadan sonra 1,5 saniye yeni sallama sayılmıyor. Bu mantık da saf Dart'ta ve testli.

**7. Mimari neden böyle?**
Hesaplamaları widget'lardan ayırıp `lib/core/logic` altında Flutter'a bağımlı olmayan saf Dart fonksiyonları olarak yazdık; bu sayede 135 birim testiyle sınır durumları dahil test ediliyor. Riverpod ile bir işlem kaydedilince bakiye, skor, ağaç, tahmin ve widget otomatik güncelleniyor.

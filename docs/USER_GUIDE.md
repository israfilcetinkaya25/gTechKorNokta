# G-TECH Mobil — Kullanıcı Kılavuzu

> **Önce okuyun.** Bu uygulama eğitim ve araştırma prototipidir. Sertifikalı bir otomotiv güvenlik sistemi değildir; gerçek trafikte güvenlik amacıyla kullanılmamalıdır. Fren, gaz veya direksiyona müdahale etmez. Sürüş sırasında ekrana bakmayın ve uygulamayı kullanmayın.

Bu kılavuz uygulamanın 0.10.0 sürümünü anlatır. Uygulama yalnızca Android emülatöründe denenmiştir; gerçek telefonda, gerçek araçta ve gerçek harici donanımla denenmemiştir (bkz. [KNOWN_ISSUES.md](KNOWN_ISSUES.md)).

## 1. Kurulum

1. Flutter 3.32 kurulu bir bilgisayarda depo klasöründe `flutter pub get` ve `flutter build apk --debug` çalıştırın.
2. `build/app/outputs/flutter-apk/app-debug.apk` dosyasını cihaza kurun (`adb install` veya dosyayı cihaza kopyalayarak).
3. İlk açılışta kısa bir tanıtım ve güvenlik uyarısı gösterilir; uyarıyı okuyup onaylayarak devam edin. Araç profili sonradan Araçlar sekmesinden seçilir.

Uygulama internet gerektirmez. Hiçbir veri cihazdan dışarı gönderilmez; dışa aktarma yalnızca siz paylaş düğmesine bastığınızda yapılır.

## 2. Veri etiketleri

Ekranlardaki her değer, nereden geldiğini gösteren bir etiket taşır:

| Etiket | Anlamı |
|---|---|
| SENTETİK | Yazılımın ürettiği simülasyon verisi |
| GERÇEK | Telefonun fiziksel sensöründen gelen veri |
| KAYIT | Daha önce kaydedilmiş bir oturumun yeniden oynatılması |
| SAHTE DONANIM | Simülasyon verisinin harici donanım protokolünden geçirilmiş hâli — gerçek kart yoktur |
| ÖRNEK | Doğrulanmamış örnek değer (hazır profil ölçüleri, montaj önerileri) |
| VARSAYIM / TAHMİN / KULLANICI GİRDİ | Ölçülmemiş, varsayılan, tahmin edilen veya kullanıcının girdiği değer |
| DENEYSEL | Doğrulanmamış ayar (ör. risk eşikleri) |

"Veri yok" ile "hedef yok" aynı şey değildir: bir sensör veri yollamıyorsa uygulama o taraf için "hedef yok" demez, "sensör arızası / veri yetersiz" der.

## 3. Çalışma modları

Ayarlar → Çalışma modu:

- **Tam simülasyon:** bütün sensörler yazılımla üretilir. Uygulamayı tanımak için bununla başlayın.
- **Telefon sensörleri:** telefonun ivmeölçeri, jiroskobu ve GPS'i kullanılır; isterseniz kamera da açılır. Araçta algılama sensörü olmadığı için kör nokta riski çoğunlukla "veri yetersiz" olarak bildirilir. Konum ve kamera izni yalnızca bu mod / kamera başlatılınca istenir.
- **Hibrit:** aracın hareketi telefondan, çevredeki nesneler simülasyondan gelir. Gerçek ve sentetik veri ayrı etiketlenir ve aynı takipte birleştirilmez.
- **Kayıt oynatma:** Raporlar ekranından bir kayıt seçildiğinde geçilir.

## 4. Ana sekmeler

- **Panel:** en yüksek risk seviyesi, bölge durumları, sensör sağlığı, etkin mod ve profil.
- **Radar:** aracın üstten görünümü; risk bölgeleri, sensör kapsaması, takip edilen nesneler ve hız vektörleri. Simülasyonda nesnelerin gerçek konumu ayrı bir katman olarak açılabilir.
- **Simülasyon:** 20 hazır senaryo, oynat / duraklat / hız, elle sürüş, sahneye nesne ekleme ve sürükleme, sensör arızası enjekte etme.
- **Araçlar:** 10 hazır örnek profil ve kendi profilleriniz. Hazır profil ölçüleri örnektir; belirli bir marka veya modele ait değildir.
- **Diğer:** aşağıdaki ekranlar.

## 5. "Diğer" menüsü

| Ekran | Ne işe yarar |
|---|---|
| Sensör merkezi | Sensör başına durum, son veri zamanı, veri kaybı; sensörü aç / kapat; telefon sensörlerinin canlı değerleri |
| Uyarı geçmişi | Verilen uyarılar; gerçek / simülasyon süzgeci |
| Kamera | Cihaz üstü nesne algılama. Görüntü kaydedilmez ve cihazdan çıkmaz. Kamera mesafesi yalnızca tahmindir |
| Füzyon, Takip, Risk analizi | Algılama hattının ara değerleri (hangi sensör hangi hedefe katkı verdi, takip durumu, risk nedeni) |
| Sensör yerleşimi | Kendi profilinizde sensör ekleme, sürükleme, döndürme, görüş açısı / menzil; bölgelerin kapsanma oranı. Hazır profili düzenlemek için önce kopyasını oluşturun |
| Kalibrasyon | Telefonun montaj eğimi ve jiroskop sapması (araç dururken), ileri yön (düz hızlanırken), kameranın konumu. Ölçülmeyen değer "kalibre edilmedi" kalır |
| Teknik montaj rehberi | Etkin profile göre örnek sensör yerleşimi ve genel yönergeler |
| Harici donanım | GT1 satır protokolünün durumu ve sahte düğüm denemesi. Gerçek donanım bağlantısı yoktur |
| Test merkezi | Senaryoları uygulama içinden koşar; kesinlik, duyarlılık, gecikme gibi ölçütleri simülasyonun referans verisinden hesaplar |
| İstatistikler | Test sonuçlarının ve uyarı / oturum sayılarının özeti |
| Raporlar | Oturum kaydını aç / kapat, kayıtları oynat, CSV / JSON dışa aktar |
| Sistem sağlığı | Veri tabanı, döngü hızı, sensör durumları, olay günlüğü |
| Ayarlar | Tema, dil, hız birimi, uyarı kanalları, risk eşikleri (deneysel), kayıt saklama süresi |
| Hakkında | Sürüm ve sorumluluk reddi |

## 6. Sık kullanılan işler

**Bir senaryoyu izlemek:** Simülasyon → senaryo seç → Oynat. Radar sekmesine geçip nesneleri ve uyarıları izleyin.

**Oturum kaydedip oynatmak:** Raporlar → "Oturumları kaydet"i açın → senaryoyu çalıştırıp bitirin → Raporlar'da kaydı seçip "Oynat". Oynatma sırasında ekranlarda KAYIT etiketi görünür.

**Veriyi dışa aktarmak:** Raporlar → kaydın yanındaki dışa aktarma menüsü → CSV veya JSON. Dosya uygulamanın geçici klasörüne yazılır ve sistemin paylaşım penceresi açılır.

**Kendi aracınızı tanımlamak:** Araçlar → yeni profil → ölçüleri girin → Sensör yerleşimi ekranında sensörleri düzenleyin → kapsama oranlarını denetleyin.

**Harici donanım protokolünü denemek:** Diğer → Harici donanım → "Sahte donanım düğümü"nü açın → Simülasyon'da bir senaryo başlatın → ekrana dönüp kabul / ret sayaçlarını izleyin. "Hat hatası üret" açılırsa bozuk satırların reddedildiği görülür.

## 7. Sınırlar

- Sanal sensör modelleri temsilîdir; gerçek bir radarın, LiDAR'ın veya kameranın performansını göstermez. Test merkezindeki oranlar yalnızca simülasyon için geçerlidir.
- Risk eşikleri deneyseldir; hiçbir standarda (UNECE R151 / R159 dâhil) uygunluk iddia edilmez.
- Kamera ile mesafe ölçülmez, yalnızca kaba tahmin yapılır.
- Telefon kalibrasyonu gerçek araçta doğrulanmamıştır.
- Ses, titreşim ve konuşmalı uyarı gerçek cihazda doğrulanmamıştır. Türkçe konuşma motoru cihazda yoksa konuşmalı uyarı sessiz kalır.
- Harici donanım için yalnızca protokol ve sahte düğüm vardır.

Sorun bildirirken Sistem sağlığı ekranındaki olay günlüğünü ve uygulama sürümünü ekleyin.

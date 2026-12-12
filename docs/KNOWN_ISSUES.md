# Bilinen Sorunlar ve Sınırlamalar

## Algılama ve risk

| # | Konu | Etki | Durum |
|---|---|---|---|
| 1 | Takip edilen nokta, nesnenin sensöre en yakın yüzey noktasıdır | Uzun nesnelerin (kamyon, duvar) yanından geçerken hız kestirimi sapar; tek nesne birden fazla takip üretebilir | Açık — nesne boyutu kestirimi gerekli |
| 2 | Ultrasonik sensör yalnızca mesafe verir | Yönü bilinmeyen takipler radarda "?" ile gösterilir, diğer sensörlerle birleştirilmez | Tasarım gereği |
| 3 | Otomobil varsayılan yerleşiminde tam arkayı gören radar yok | Geri manevrada sabit engel ancak ≤ 4,5 m'de algılanır; uyarı referansa göre ~1,7 s geç | Açık — yerleşim düzenleyicisi (Aşama 12) ile değiştirilebilecek |
| 4 | Dar geçit senaryosunda parçalı ultrasonik takipler | Yanlış takip sayısı yüksek (kesinlik 0,84) | Açık |
| 5 | Yüksek bağıl hızda takip başlangıcı | İlk karelerde yanlış eşleşme (kesinlik 0,77) | Açık |
| 6 | Treyler, yanındaki hedefi örtüyor | Treylerli araçta duyarlılık 0,52 | Açık — treyler üzerine sensör yerleşimi gerekli |
| 7 | Risk eşikleri deneyseldir | Saha verisiyle doğrulanmadı | Kalıcı uyarı; arayüzde DENEYSEL etiketli |
| 8 | Ortam etkileri (yağmur, sis, ışık) temsilîdir | Gerçek sensör davranışını göstermez | Kalıcı uyarı |
| 9 | `RiskConfig`'in dört alanı (`maxPathPositionStd`, `maxPathVelocityStd`, `minHitsForPath`, `lowSpeedManeuver`) kaydedilmiyor | Bu değerler her zaman varsayılanda kalır; arayüzden de değiştirilemez | Açık — küçük |

## Uygulama

| # | Konu | Etki | Durum |
|---|---|---|---|
| 10 | Oynatmada ileri/geri sarma yok | Kayıt yalnızca baştan oynatılır (hız 0,25×–4× ayarlanabilir) | Açık |
| 10j | Oynatmada radar "gerçek konum" katmanı ve sanal dünya gösterilmez | Kayıtta yalnızca sensör çerçeveleri vardır; simülasyonun gerçek durumu kaydedilmez | Tasarım gereği |
| 10k | Uzun oturumun çerçeve dışa aktarması belleğe tümüyle yüklenir | Çok uzun kayıtlarda yavaşlık veya bellek sorunu olabilir; 71 s'lik (3571 çerçeve) kayıtla denendi | Açık |
| 10l | Kayıtta kamera algılamaları saklanır, görüntü saklanmaz | Oynatmada kamera önizlemesi yoktur | Tasarım gereği (gizlilik) |
| 10d | Kameranın konumu ve görüş açısı varsayımdır | Kamera her zaman "arkada, ortada, geriye bakıyor" kabul edilir; yön ve mesafe tahminleri gerçek montajla uyuşmayabilir | Aşama 12 (kalibrasyon) |
| 10e | Kamera mesafesi kaba tahmindir | Nesnenin gerçek boyu tipik değerden farklıysa hata büyür; kesilmiş nesnede tahmin yoktur | Kalıcı sınırlama; arayüzde "tahmin" etiketli |
| 10f | Modelin doğruluğu bu uygulamada ölçülmedi | Yanlış veya kaçan algılama oranı bilinmiyor; gece, yağmur, ters ışık denenmedi | Açık — etiketli gerçek görüntü verisi gerekir (test merkezi yalnızca simülasyon referansıyla ölçer) |
| 10g | Kamera yalnızca tek yöne bakar | Tek telefon kamerası bütün kör noktaları göremez | Kalıcı sınırlama |
| 10h | Telefon yatay tutulduğunda görüntü dönüşü cihazda denenmedi | Dönüş hesabı birim testlidir ama yatay konum yalnızca kodla doğrulandı | Fiziksel cihaz denemesi |
| 10i | Hata ayıklama (debug) APK'sı büyük (≈ 240 MB) ve INTERNET izni içerir | Flutter'ın hata ayıklama derlemesine özgüdür; sürüm derlemesinde INTERNET izni yoktur | Aşama 15 (sürüm APK'sı) |
| 10a | Telefonun montaj açısı kalibre edilmiyor | İvme değerleri cihaz eksenlerinde kalır; boyuna/yanal ivme hesaplanmaz | Aşama 12 |
| 10b | Telefon modunda vites ve sinyal bilgisi yok | Geri gidiş ve dönüş niyeti bilinmez; GPS hızı işaretsizdir | Harici donanım (Aşama 14) |
| 10c | Hibrit modda gerçek sensörler yalnızca izlenir | Gerçek hareket simülasyonu etkilemez (bilinçli karar) | Tasarım gereği |
| 11 | Senaryo adları ve açıklamaları yalnızca Türkçe | İngilizce arayüzde senaryo metinleri Türkçe kalır | Açık |
| 12 | Sensör yerleşimi arayüzden düzenlenemiyor | Yerleşim geometriden otomatik türetilir | Aşama 12 |
| 13 | Dışa aktarılan dosyanın paylaşım hedefine ulaşması ve tablo programında açılması denenmedi | Emülatörde yalnızca dosyanın yazıldığı ve paylaşım sayfasının açıldığı görüldü | Fiziksel cihaz denemesi |
| 14 | Kalibrasyon, sensör yerleşimi, montaj rehberi ekranları yok | "Diğer" menüsünde aşama numarasıyla devre dışı gösterilir | Aşama 12–13 |
| 14c | Test merkezinin ölçütleri yalnızca simülasyona aittir | Sanal sensör modellerine karşı ölçülür; gerçek sensör başarımını göstermez. Gerçek veri için doğruluk ölçütü yoktur | Kalıcı uyarı; arayüzde SENTETİK etiketli |
| 14d | Uygulama içi test, ayarlardaki risk eşikleriyle koşar | Eşikler değiştirilmişse sonuçlar `docs/TEST_RESULTS.md` tablosundan farklı olabilir; sonuçta hangi eşiklerin kullanıldığı saklanmaz | Açık — küçük |
| 14e | Toplu koşu, çalışan senaryo bitmeden durdurulamaz | "Durdur" o anki senaryodan sonra etkili olur | Tasarım gereği |
| 14f | Olay günlüğünde kamera ve telefon sensörü hataları yok | Günlük yalnızca oturum, sensör arızası geçişi ve test koşularını tutar | Açık — küçük |
| 14a | Sağ arkadaki hedefin takibinde sol yan kamera da "katkı veren sensör" olarak göründü (varsayılan senaryo, 6. saniye) | Sanal kameranın aracın kendi gövdesinin arkasını görmesi veya yön eşleştirmesi kaynaklı olabilir; **nedeni incelenmedi** | Açık — incelenecek |
| 14b | Analiz ekranları anlık değerleri gösterir; geçmiş grafiği yok | Zaman içindeki değişim izlenemez (çerçeve CSV dışa aktarmasıyla dışarıda incelenebilir) | Açık |
| 15 | Profil dışa aktarma panoya kopyalama ile yapılıyor | Profil için dosya paylaşımı yok (oturum ve uyarı dışa aktarması dosya ile yapılır) | Açık — küçük |
| 16 | Elle sürüşte hedef hız üst sınırı 90 km/h | — | Tasarım gereği |

## Doğrulama eksikleri

| # | Konu |
|---|---|
| 17 | Fiziksel Android cihazda denenmedi (telefon sensörleri ve kamera yalnızca emülatörde denendi; gerçek cihazdaki çıkarım hızı bilinmiyor) |
| 18 | Ses, titreşim ve konuşma çıkışı gerçek donanımda doğrulanmadı |
| 19 | Türkçe konuşma motoru cihazda kurulu değilse konuşmalı uyarı sessiz kalır; hata yalnızca içeride tutulur, kullanıcıya gösterilmez |
| 20 | CI iş akışı henüz GitHub'da çalıştırılmadı |
| 21 | Sürüm (release) imzalaması yapılandırılmadı |
| 22 | Uygulama simgesi Flutter varsayılanı |

## Geliştirme ortamı

| # | Konu | Çözüm |
|---|---|---|
| 23 | Proje D:, pub önbelleği C: sürücüsündeyken Kotlin artımlı derleme hata veriyor | `android/gradle.properties` içinde `kotlin.incremental=false` |
| 24 | `gh` (GitHub CLI) kurulu değil | Depo işlemleri `git` ile yapılır; PR ve sürüm işlemleri web arayüzünden |

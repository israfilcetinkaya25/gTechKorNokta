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
| 10 | Oynatma modu yok; telefon modunda kamera yok | Oynatma seçilemez; telefon modu yalnızca IMU ve GPS okur, nesne algılamaz | Aşama 08, 10 |
| 10a | Telefonun montaj açısı kalibre edilmiyor | İvme değerleri cihaz eksenlerinde kalır; boyuna/yanal ivme hesaplanmaz | Aşama 12 |
| 10b | Telefon modunda vites ve sinyal bilgisi yok | Geri gidiş ve dönüş niyeti bilinmez; GPS hızı işaretsizdir | Harici donanım (Aşama 14) |
| 10c | Hibrit modda gerçek sensörler yalnızca izlenir | Gerçek hareket simülasyonu etkilemez (bilinçli karar) | Tasarım gereği |
| 11 | Senaryo adları ve açıklamaları yalnızca Türkçe | İngilizce arayüzde senaryo metinleri Türkçe kalır | Açık |
| 12 | Sensör yerleşimi arayüzden düzenlenemiyor | Yerleşim geometriden otomatik türetilir | Aşama 12 |
| 13 | Kaydedilen oturumlar oynatılamıyor ve dışa aktarılamıyor | "Oturumları kaydet" yalnızca veriyi saklar | Aşama 10 |
| 14 | Füzyon, takip, risk analizi, test merkezi, istatistik, kalibrasyon, sistem sağlığı, montaj rehberi, kamera ekranları yok | "Diğer" menüsünde aşama numarasıyla devre dışı gösterilir | Aşama 08–13 |
| 15 | Profil dışa aktarma panoya kopyalama ile yapılıyor | Dosya paylaşımı yok | Aşama 10 |
| 16 | Elle sürüşte hedef hız üst sınırı 90 km/h | — | Tasarım gereği |

## Doğrulama eksikleri

| # | Konu |
|---|---|
| 17 | Fiziksel Android cihazda denenmedi (telefon sensörleri yalnızca emülatörün sanal sensörleriyle denendi) |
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

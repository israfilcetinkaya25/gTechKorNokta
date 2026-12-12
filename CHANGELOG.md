# Değişiklik Günlüğü

## [0.10.0] — 12.12.2026 — Ön sürüm (Aşama 15)

### Eklendi

- Kullanıcı kılavuzu (`docs/USER_GUIDE.md`).
- Sürüm APK'sı derlemesi denendi: hata ayıklama anahtarıyla imzalı olarak derlendi; emülatörde açılıp simülasyon oturumu başlatıldı.

### Düzeltildi

- `RiskConfig`'in dört alanı (`maxPathPositionStd`, `maxPathVelocityStd`, `minHitsForPath`, `lowSpeedManeuver`) JSON'a yazılmıyor ve `copyWith` ile varsayılana dönüyordu. 1 yeni test (toplam 239).

### Not

- Bu sürüm 1.0.0 değildir: gerçek cihaz, gerçek araç ve gerçek harici donanım doğrulaması yapılmadı.

## [0.9.0] — 12.12.2026 — Harici donanım protokolü ve sahte düğüm (Aşama 14)

### Eklendi

- GT1 satır protokolü (`$GT1,<tür>,<JSON>*HH`): el sıkışma ve sensör çerçevesi, XOR sağlama toplamı; kodlayıcı / çözücü (saf Dart).
- Bağlantı çözücü: saat kayması, sıra numarası denetimi, kayıp çerçeve sayımı, neden bazında ret sayaçları.
- `HardwareTransport` arayüzü, `ExternalSensorProvider` ve sahte düğüm (`MockHardwareTransport`, isteğe bağlı hat hatası).
- "Harici donanım" ekranı: durum, sayaçlar, ret nedenleri, protokol özeti; SAHTE DONANIM etiketi.
- 13 yeni test (toplam 238).

### Not

- Gerçek donanım bağlantısı **yoktur**: taşıma katmanı (BLE / Wi-Fi / USB) ve kart yazılımı yazılmadı, gerçek kartla deneme yapılmadı.

## [0.8.0] — 12.12.2026 — Montaj rehberi (Aşama 13)

### Eklendi

- Teknik montaj rehberi ekranı: önerilen yerleşim çizimi, sensör başına montaj bilgisi, bölge kapsaması, sensör türüne göre yönergeler, telefon yerleşimi, güvenlik ve sınırlar.
- 4 yeni test (toplam 225).

### Kaldırıldı

- "Diğer" menüsündeki "sonraki aşamada eklenecek" yer tutucuları (bütün ekranlar eklendi).

## [0.7.0] — 12.12.2026 — Kalibrasyon ve sensör yerleşimi (Aşama 12)

### Eklendi

- Sensör yerleşim düzenleyicisi: üstten görünümde sensör ekleme, sürükleme, döndürme, görüş açısı / menzil / yükseklik, aç-kapa, silme; otomatik yerleşime dönüş; yerleşim doğrulaması.
- Risk bölgelerinin geometrik kapsanma oranı.
- Kalibrasyon merkezi: durağan ölçüm (eğim, yer çekimi, jiroskop sapması), ileri yön ölçümü, kamera konumu.
- Jiroskop sapması düzeltmesi; ileri yön ölçüldüyse boyuna / yanal ivme gösterimi.
- 21 yeni test (toplam 221).

### Değişti

- `CalibrationProfile` yeniden tasarlandı: ölçülmeyen bütün değerler null (önceden varsayılan sayılar taşıyordu; hiçbir yerde kullanılmıyordu).
- Kamera sensörünün konumu ve görüş açısı kalibrasyondan okunur; girilmediyse varsayım kullanılır.
- `Vec3` türü `lib/core/math/vec3.dart` dosyasına taşındı.

## [0.6.0] — 12.12.2026 — Test merkezi, istatistik, sistem sağlığı (Aşama 11)

### Eklendi

- Test ve doğrulama merkezi: senaryolar uygulama içinden ayrı yalıtkanda koşulur (tek / toplu, durdurulabilir; senaryonun aracı veya etkin profil); sonuçlar saklanır.
- İstatistik ekranı: test özeti, senaryo başına kesinlik / duyarlılık, uyarı ve oturum sayımları (gerçek ve sentetik ayrı).
- Sistem sağlığı ekranı: veri tabanı, algılama döngüsü, sensör durumu, kayıt sayıları, olay günlüğü.
- Olay günlüğü: oturum başlangıç / bitişi, sensör arızası geçişleri, test koşuları.
- Test sonuçları için CSV / JSON dışa aktarma.
- 13 yeni test (toplam 200).

### Değişti

- Paneldeki "Sistem sağlığı" kutusu sistem sağlığı ekranını açar.

## [0.5.0] — 12.12.2026 — Kayıt, oynatma ve dışa aktarma (Aşama 10)

### Eklendi

- Raporlar ekranı: oturum kaydı anahtarı, kayıtlı oturum listesi, oynatma, silme.
- Kayıt oynatma modu (`ReplaySensorProvider`): kayıtlı sensör çerçeveleri algılama hattına özgün zamanlamayla yeniden verilir; KAYIT etiketi; duraklat / sıfırla / hız.
- Oturum kaydına profil kopyası ve sinyal / vites değişiklikleri eklendi.
- CSV dışa aktarma (uyarılar, oturum özeti, sensör çerçeveleri) ve tek oturum için JSON; sistem paylaşım sayfası (`share_plus` 12.0.2).
- 8 yeni test (toplam 187).

### Değişti

- `SensorManager.setProviders` sağlayıcı listesini anında değiştirir (eski sağlayıcılar arka planda durdurulur).
- Çalışma modu seçicisindeki "Kayıt oynatma" artık Raporlar ekranını açar.

## [0.4.0] — 12.12.2026 — Analiz ekranları (Aşama 09)

### Eklendi

- Sensör füzyonu analizi: işlenen / atılan çerçeve ve ölçüm sayaçları, sensör başına katkı, araç hareket kestirimi.
- Nesne takibi ekranı: takip başına konum, hız, bağıl hız, belirsizlik, güven, yaş, katkı veren sensörler, GERÇEK / SENTETİK / TAHMİN etiketleri.
- Risk analizi ekranı: taraf başına seviye; her değerlendirmenin nedenleri ve ara değerleri.
- Hat çıktısına füzyon sayaçlarının değişmez kopyası (`FusionSnapshot`).
- 4 yeni test (toplam 179).

## [0.3.0] — 12.12.2026 — Kamera ve nesne algılama (Aşama 08)

### Eklendi

- Kamera ve yapay zekâ ekranı: canlı önizleme, algılama kutuları, model adı, ölçülen çıkarım hızı ve gecikme, güven eşiği.
- Cihaz üstü nesne algılama: EfficientDet-Lite0 (COCO), `tflite_flutter` ile ayrı yalıtkanda.
- `CameraSensorProvider`: algılamalar ortak sensör sözleşmesiyle hatta girer; mesafe yalnızca tahmin olarak işaretlenir.
- Kamera izni kullanım anında; reddedilirse uygulama kamerasız çalışır.
- 20 yeni test (toplam 175).

### Değişti

- Eklentilerin eklediği kullanılmayan izinler (ses kaydı, depolama, telefon durumu) kaldırıldı.

### Doğrulanmadı

- Gerçek cihazda çıkarım hızı, yatay tutuş, gerçek trafik görüntüsü. Modelin doğruluğu ölçülmedi.

## [0.2.0] — 12.12.2026 — Telefon sensörleri (Aşama 07)

### Eklendi

- Çalışma modu seçimi: tam simülasyon, telefon sensörleri, hibrit.
- `PhoneSensorProvider`: ivmeölçer, jiroskop ve GPS verisi ortak sensör sözleşmesiyle; montajdan bağımsız sapma hızı.
- Konum izni kullanım anında istenir; reddedilirse uygulama GPS'siz çalışır.
- Sensör merkezinde telefon sensörlerinin canlı ham değerleri; GERÇEK / SENTETİK kaynak etiketleri.
- 10 yeni test (toplam 155).

### Değişti

- Oturum duraklatılınca telefon sensörleri (konum dahil) hemen durdurulur.
- Senaryo koşucusu, beklentisi karşılanmayan senaryo varsa hata koduyla çıkar.

### Doğrulanmadı

- Telefon modu gerçek araç içinde, gerçek hareketle.

## [0.1.0] — 12.12.2026 — İlk çevrimdışı MVP

### Eklendi

- Flutter projesi (`gtech_mobile`, Android), katmanlı mimari.
- Çekirdek: 2B geometri, tohumlu rastgele sayı üreteci, istatistik yardımcıları.
- Modeller: araç profili ve geometrisi, sensör yapılandırması, ölçümler, takipler, risk, senaryo.
- Parametrik risk bölgesi ve sensör yerleşimi üretimi; 10 hazır örnek araç profili.
- Simülasyon motoru (sabit adım, belirlenimci), sanal radar / LiDAR / ultrasonik / kamera / IMU / GPS / tekerlek hızı.
- 20 hazır senaryo, arıza enjeksiyonu (bağlantı kopması, engelleme, gürültü).
- Sensör sağlığı izleme, araç hareket kestirimi, sensör füzyonu, nesne takibi, risk motoru, uyarı yöneticisi.
- Arayüzsüz senaryo koşucusu ve ölçüm tablosu (`tools/run_scenarios.dart`).
- SQLite veri tabanı (şema v2), sürümlü göçler, saklama süresi.
- Ekranlar: açılış, ilk kurulum, ana panel, canlı radar, simülasyon laboratuvarı, araç profilleri ve düzenleyici, sensör merkezi, uyarı geçmişi, ayarlar, hakkında.
- Görsel, sesli, titreşimli ve konuşmalı uyarılar.
- Türkçe / İngilizce dil, açık / koyu tema, telefon / tablet düzeni.
- Proje belgeleri, CI iş akışı, GitHub şablonları.

### Doğrulandı

- 145 birim ve widget testi, statik analiz, 19 senaryo beklentisi, hata ayıklama APK'sı, emülatörde elle deneme.

### Doğrulanmadı

- Fiziksel cihaz, gerçek ses / titreşim / konuşma çıkışı, sürüm APK'sı, CI koşusu.

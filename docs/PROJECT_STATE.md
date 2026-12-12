# Proje Durumu

**Son güncelleme:** 12.12.2026
**Dal:** `develop` (uzak depoya gönderildi: `origin/develop`)
**Sürüm:** 0.10.0 (ön sürüm) — çevrimdışı MVP + telefon sensörleri + kamera + analiz ekranları + kayıt oynatma ve dışa aktarma + test merkezi, istatistik ve sistem sağlığı + kalibrasyon ve sensör yerleşim düzenleyicisi + montaj rehberi + harici donanım satır protokolü ve sahte düğüm + kullanıcı kılavuzu

## Aşama durumu

| Aşama | Konu | Durum |
|---|---|---|
| 00 | Ortam denetimi, depo | Tamamlandı |
| 01 | Proje iskeleti, tema, gezinme, dil | Tamamlandı |
| 02 | Araç profilleri, yerel veri tabanı | Tamamlandı |
| 03 | 2B radar ekranı | Tamamlandı |
| 04 | Simülasyon motoru, sanal sensörler, 20 senaryo | Tamamlandı |
| 05 | Füzyon, takip, risk motoru | Tamamlandı (analiz ekranları Aşama 09'da) |
| 06 | Uyarı sistemi, MVP | Tamamlandı — **ilk çevrimdışı MVP** |
| 07 | Telefon sensörleri (IMU, GPS), çalışma modları | Tamamlandı |
| 08 | Kamera ve cihaz üstü nesne algılama | Tamamlandı (gerçek cihazda ve gerçek araçta denenmedi) |
| 09 | Füzyon / takip / risk analiz ekranları | Tamamlandı |
| 10 | Kayıt, yeniden oynatma, CSV/JSON dışa aktarma | Tamamlandı |
| 11 | Test ve istatistik merkezi, sistem sağlığı ekranı | Tamamlandı (ölçütler yalnızca simülasyon referansından; gerçek veri için doğruluk ölçütü yok) |
| 12 | Kalibrasyon, sensör yerleşim düzenleyicisi | Tamamlandı (kalibrasyon yordamları gerçek araçta denenmedi) |
| 13 | Montaj rehberi | Tamamlandı (öneriler örnek değerlerdir; gerçek montajla doğrulanmadı) |
| 14 | Harici donanım (DENEYAP/ESP32) protokolü ve sahte adaptör | Tamamlandı — yalnızca yazılım (protokol, çözücü, sahte düğüm). Gerçek kart ve taşıma katmanı yok |
| 15 | Son belgeler, sürüm APK'sı, kullanıcı kılavuzu | Tamamlandı — ön sürüm (0.10.0). Gerçek cihaz, gerçek araç ve gerçek donanım doğrulaması yok; 1.0.0 değildir |

## Çalışan özellikler

- İlk kurulum (güvenlik uyarısı onayı zorunlu), açılış ekranı.
- Ana panel: risk seviyesi, etkin profil, mod, hedef sayısı, sensör durumu, hız, performans.
- Canlı radar: yakınlaştırma / kaydırma / sıfırlama, katmanlar (bölgeler, kapsama, ham algılama, tahmini yol, şeritler, gerçek konum), hedefe dokununca ayrıntı.
- Simülasyon laboratuvarı: 20 hazır senaryo, başlat / duraklat / adım / sıfırla, 0,25×–4× hız, elle sürüş, nesne ekleme / sürükleme / silme, sahneyi senaryo olarak kaydetme.
- Araç profilleri: 10 hazır örnek, oluşturma / düzenleme / kopyalama / silme, JSON içe ve dışa aktarma, canlı önizleme.
- Çalışma modları: tam simülasyon, telefon sensörleri, hibrit (panelden seçilir); kayıt oynatma (Raporlar ekranından bir oturum seçilerek).
- Telefon sensörleri: ivmeölçer, jiroskop, GPS; konum izni oturum başlatılırken istenir; duraklatınca dinleme durur.
- Kamera ve yapay zekâ ekranı: telefonun arka kamerasıyla cihaz üstü nesne algılama (EfficientDet-Lite0, COCO); yaya, bisiklet, motosiklet, otomobil, kamyon, otobüs, hayvan. Varsayılan kapalıdır; kamera izni oturum başlatılırken istenir. Görüntü kaydedilmez. Mesafe yalnızca "tahmin" olarak gösterilir; tahmine dayalı risk "orta"yı aşamaz.
- Analiz ekranları: sensör füzyonu (sayaçlar, sensör başına katkı, araç hareket kestirimi), nesne takibi (her takibin konumu, hızı, belirsizliği, kaynağı), risk analizi (taraf başına seviye, nedenler, TTC, en küçük mesafe, yaklaşma hızı, güven).
- Raporlar: oturum kaydını açma/kapama, kayıtlı oturumların listesi (tarih, senaryo, profil, süre, çerçeve ve uyarı sayısı), oynatma, silme; uyarı geçmişi, oturum özeti ve sensör çerçeveleri için CSV, tek oturum için JSON dışa aktarma (sistem paylaşım sayfasıyla; dosya kullanıcı seçmeden cihazdan çıkmaz).
- Kayıt oynatma: kaydedilen sensör çerçeveleri özgün zamanlamasıyla algılama hattına yeniden verilir; ekranlarda KAYIT etiketi görünür; oynatılan uyarılar geçmişe yeniden yazılmaz.
- Test ve doğrulama merkezi: 20 hazır senaryo ve kullanıcı senaryoları uygulama içinden arayüzsüz koşulur (tek tek veya toplu, durdurulabilir; senaryonun kendi aracıyla veya etkin profille). Kesinlik, duyarlılık, konum/hız hatası, uyarı gecikmesi, yanlış alarm oranı simülasyonun referans verisine karşı hesaplanır, SENTETİK etiketiyle saklanır; CSV / JSON dışa aktarılır.
- İstatistikler: her senaryo + araç çifti için en yeni koşudan özet ve senaryo başına kesinlik/duyarlılık çubukları; uyarı geçmişi seviye × gerçek/sentetik sayımı; oturum sayıları. Gerçek veri için doğruluk ölçütü hesaplanmaz ve bu açıkça yazılır.
- Sistem sağlığı: veri tabanı durumu ve boyutu, algılama döngüsü hızı ve işlem süresi, sensör durum sayıları, saklanan kayıt sayıları, olay günlüğü (oturum başlangıç/bitişi, sensör arızası geçişleri, test koşuları).
- Sensör yerleşim düzenleyicisi: kullanıcı profilinin algılama sensörleri üstten görünüm üzerinde eklenir (radar, ultrasonik, LiDAR, kamera), sürüklenerek taşınır, döndürülür, görüş açısı ve menzili değiştirilir, kapatılır, silinir; "otomatik yerleşime dön". Hazır profil önce kopyalanır. Her risk bölgesinin geometrik kapsanma oranı gösterilir.
- Kalibrasyon merkezi: dururken ölçüm (telefonun eğimi, yer çekimi, jiroskop sapması), düz hızlanmada ileri yönün ölçümü, kameranın araç üzerindeki konumu / bakış yönü / görüş açısı. Ölçülmeyen değer "kalibre edilmedi" kalır. Jiroskop sapması dönüş hızından çıkarılır; ileri yön ölçüldüyse boyuna / yanal ivme gösterilir.
- Teknik montaj rehberi: etkin araç profili için önerilen yerleşimin çizimi, sensör başına konum (ön / arka uca ve orta eksene göre), yükseklik, bakış yönü, görüş açısı / menzil ve gördüğü bölgeler; bölge kapsaması; sensör türüne göre genel yönergeler; telefonun yerleştirilmesi; güvenlik ve sınırlar. ÖRNEK etiketlidir.
- Harici donanım (yalnızca yazılım): sürümlü ve sağlama toplamlı satır protokolü (GT1), çözücü, `ExternalSensorProvider` ve sahte düğüm. Sahte düğüm açıkken simülasyon çerçeveleri protokolden geçerek alınır; ekranda bağlantı durumu, kabul / ret / kayıp sayıları ve ret nedenleri görünür. **Gerçek kart, gerçek taşıma katmanı (BLE / Wi-Fi / USB) yoktur.**
- Sensör merkezi: sensör başına durum, son veri zamanı, veri kaybı, aç/kapat; telefon sensörlerinin canlı ham değerleri.
- Uyarılar: görsel şerit, ses, titreşim, konuşma; geçmiş (gerçek / simülasyon süzgeci).
- Ayarlar: tema, dil, hız birimi, uyarı kanalları, deneysel risk eşikleri, performans modu, kayıt saklama, geçmişi silme.

## Doğrulama durumu (12.12.2026)

| Denetim | Sonuç |
|---|---|
| `flutter analyze` | Sorun yok |
| `flutter test` | 239 / 239 geçti |
| `dart run tools/run_scenarios.dart` | Beklentisi olan 19 senaryonun 19'u geçti |
| `flutter build apk --debug` | Başarılı (son derleme 0.9.0 kodunda; 0.10.0 için sürüm derlemesi yapıldı) |
| Emülatör (Pixel 6a AVD) | Kurulum, ilk kurulum akışı, panel, radar, simülasyon, profil ekranları elle denendi |
| Telefon modu (emülatörün sanal sensörleriyle) | Konum izni penceresi kullanım anında açıldı; IMU ve GPS "Etkin" göründü; risk "Veri yetersiz" bildirildi |
| Analiz ekranları (emülatör, varsayılan senaryo 6. saniyede duraklatılarak) | Üç ekran da hattın değerlerini gösterdi; hata kaydı yok |
| Kayıt ve oynatma (emülatör) | Varsayılan senaryo kaydedildi (3571 çerçeve, 1 uyarı); oynatmada 7. saniyede aynı "orta risk · sağ kör noktada motosiklet" uyarısı görüldü; oynatma 14. saniyede bitti |
| Dışa aktarma (emülatör) | Çerçeve CSV'si yazıldı (≈ 284 kB) ve sistem paylaşım sayfası açıldı. Paylaşım hedefine gönderme ve dosyanın bir tablo programında açılması **denenmedi** |
| Test merkezi (emülatör) | 20 senaryo ayrı yalıtkanda 8 saniyeden kısa sürede koştu; 19 geçti, 1 beklentisiz; satırlardaki kesinlik/duyarlılık değerleri komut satırı koşucusuyla aynı. İstatistik ve sistem sağlığı ekranları sonuçları gösterdi |
| Sensör yerleşimi (emülatör) | Hazır profilden kopya oluşturuldu, LiDAR eklendi, çizimde sürüklendi, kaydedildi |
| Kalibrasyon (emülatörün sanal sensörleriyle) | Durağan ölçüm kaydedildi (eğim 85°, 9,81 m/s², sapma 0); sanal ivme verilerek ileri yön ölçüldü ve durum "Kalibre edildi" oldu. **Gerçek araçta denenmedi**; ölçülen yönün doğruluğu sınanmadı |
| Montaj rehberi | Yalnızca widget testiyle doğrulandı; emülatörde ayrıca denenmedi |
| Harici donanım | Protokol ve sahte düğüm birim + widget testleriyle doğrulandı; emülatörde ayrıca denenmedi. **Gerçek donanımla denenmedi** (kart tarafı yazılımı ve taşıma katmanı yok) |
| Kamera (emülatörün yapay kamerasıyla) | Kamera izni kullanım anında soruldu; önizleme geldi; model yüklendi ve kare işledi (emülatörde ≈ 0,8 kare/s — gerçek cihaz hızı değildir) |
| Model (emülatörde, gerçek bir sokak fotoğrafıyla, elle) | Otobüs ve üç yaya doğru kutularla algılandı; dört görüntü dönüş açısında aynı sonuç. Tek fotoğraf — doğruluk ölçümü değildir |
| Kamera (gerçek cihaz, gerçek araç, canlı trafik görüntüsü) | **Denenmedi** |
| Telefon modu (gerçek araç içinde, gerçek hareketle) | **Denenmedi** |
| Fiziksel cihaz | **Denenmedi** (bağlı cihaz yoktu) |
| Ses / titreşim / konuşma çıkışı | **Doğrulanmadı** (emülatör sessiz başlatıldı; kod yolu yalnızca sahte çıkışla test edildi) |
| Sürüm (release) APK'sı | Hata ayıklama anahtarıyla imzalı sürüm APK'sı derlendi (`flutter build apk --release`, 88,2 MB). Emülatörde (Pixel 6a AVD) kuruldu, açıldı ve tam simülasyon oturumu başlatıldı (14 / 14 sensör etkin). Kod küçültmenin (R8) model / kamera yolunu bozup bozmadığı **denenmedi**. Dağıtım için gerçek imza anahtarı yapılandırılmadı |
| CI (GitHub Actions) | İş akışı yazıldı, **henüz çalıştırılmadı** (dal uzak depoya gönderilmedi) |

## Ortam

Windows 11, Flutter 3.32.1 / Dart 3.8.1, Android SDK (compileSdk 36, minSdk 24), NDK 27.0.12077973, JDK 21.

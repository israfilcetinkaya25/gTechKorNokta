# Proje Durumu

**Son güncelleme:** 12.12.2026
**Dal:** `develop` (yerelde; uzak depoda yalnızca `main` üzerinde ilk commit var)
**Sürüm:** 0.4.0 — çevrimdışı MVP + telefon sensörleri + kamera ile nesne algılama + analiz ekranları

## Aşama durumu

| Aşama | Konu | Durum |
|---|---|---|
| 00 | Ortam denetimi, depo | Tamamlandı |
| 01 | Proje iskeleti, tema, gezinme, dil | Tamamlandı |
| 02 | Araç profilleri, yerel veri tabanı | Tamamlandı (sensör yerleşim düzenleyicisi Aşama 12'de) |
| 03 | 2B radar ekranı | Tamamlandı |
| 04 | Simülasyon motoru, sanal sensörler, 20 senaryo | Tamamlandı |
| 05 | Füzyon, takip, risk motoru | Tamamlandı (analiz ekranları Aşama 09'da) |
| 06 | Uyarı sistemi, MVP | Tamamlandı — **ilk çevrimdışı MVP** |
| 07 | Telefon sensörleri (IMU, GPS), çalışma modları | Tamamlandı (montaj kalibrasyonu Aşama 12'de) |
| 08 | Kamera ve cihaz üstü nesne algılama | Tamamlandı (gerçek cihazda ve gerçek araçta denenmedi; kamera kalibrasyonu Aşama 12'de) |
| 09 | Füzyon / takip / risk analiz ekranları | Tamamlandı |
| 10 | Kayıt, yeniden oynatma, CSV/JSON dışa aktarma | Kısmen: çerçeve kaydı var, oynatma ve dışa aktarma yok |
| 11 | Test ve istatistik merkezi, sistem sağlığı ekranı | Kısmen: arayüzsüz senaryo koşucusu var, ekranı yok |
| 12 | Kalibrasyon, sensör yerleşim düzenleyicisi | Başlanmadı |
| 13 | Montaj rehberi | Başlanmadı |
| 14 | Harici donanım (DENEYAP/ESP32) protokolü ve sahte adaptör | Başlanmadı (arayüz hazır: `SensorProvider`) |
| 15 | Son belgeler, sürüm APK'sı | Başlanmadı |

## Çalışan özellikler

- İlk kurulum (güvenlik uyarısı onayı zorunlu), açılış ekranı.
- Ana panel: risk seviyesi, etkin profil, mod, hedef sayısı, sensör durumu, hız, performans.
- Canlı radar: yakınlaştırma / kaydırma / sıfırlama, katmanlar (bölgeler, kapsama, ham algılama, tahmini yol, şeritler, gerçek konum), hedefe dokununca ayrıntı.
- Simülasyon laboratuvarı: 20 hazır senaryo, başlat / duraklat / adım / sıfırla, 0,25×–4× hız, elle sürüş, nesne ekleme / sürükleme / silme, sahneyi senaryo olarak kaydetme.
- Araç profilleri: 10 hazır örnek, oluşturma / düzenleme / kopyalama / silme, JSON içe ve dışa aktarma, canlı önizleme.
- Çalışma modları: tam simülasyon, telefon sensörleri, hibrit (panelden seçilir; oynatma Aşama 10'da).
- Telefon sensörleri: ivmeölçer, jiroskop, GPS; konum izni oturum başlatılırken istenir; duraklatınca dinleme durur.
- Kamera ve yapay zekâ ekranı: telefonun arka kamerasıyla cihaz üstü nesne algılama (EfficientDet-Lite0, COCO); yaya, bisiklet, motosiklet, otomobil, kamyon, otobüs, hayvan. Varsayılan kapalıdır; kamera izni oturum başlatılırken istenir. Görüntü kaydedilmez. Mesafe yalnızca "tahmin" olarak gösterilir; tahmine dayalı risk "orta"yı aşamaz.
- Analiz ekranları: sensör füzyonu (sayaçlar, sensör başına katkı, araç hareket kestirimi), nesne takibi (her takibin konumu, hızı, belirsizliği, kaynağı), risk analizi (taraf başına seviye, nedenler, TTC, en küçük mesafe, yaklaşma hızı, güven).
- Sensör merkezi: sensör başına durum, son veri zamanı, veri kaybı, aç/kapat; telefon sensörlerinin canlı ham değerleri.
- Uyarılar: görsel şerit, ses, titreşim, konuşma; geçmiş (gerçek / simülasyon süzgeci).
- Ayarlar: tema, dil, hız birimi, uyarı kanalları, deneysel risk eşikleri, performans modu, kayıt saklama, geçmişi silme.

## Doğrulama durumu (12.12.2026)

| Denetim | Sonuç |
|---|---|
| `flutter analyze` | Sorun yok |
| `flutter test` | 179 / 179 geçti |
| `dart run tools/run_scenarios.dart` | Beklentisi olan 19 senaryonun 19'u geçti |
| `flutter build apk --debug` | Başarılı |
| Emülatör (Pixel 6a AVD) | Kurulum, ilk kurulum akışı, panel, radar, simülasyon, profil ekranları elle denendi |
| Telefon modu (emülatörün sanal sensörleriyle) | Konum izni penceresi kullanım anında açıldı; IMU ve GPS "Etkin" göründü; risk "Veri yetersiz" bildirildi |
| Analiz ekranları (emülatör, varsayılan senaryo 6. saniyede duraklatılarak) | Üç ekran da hattın değerlerini gösterdi; hata kaydı yok |
| Kamera (emülatörün yapay kamerasıyla) | Kamera izni kullanım anında soruldu; önizleme geldi; model yüklendi ve kare işledi (emülatörde ≈ 0,8 kare/s — gerçek cihaz hızı değildir) |
| Model (emülatörde, gerçek bir sokak fotoğrafıyla, elle) | Otobüs ve üç yaya doğru kutularla algılandı; dört görüntü dönüş açısında aynı sonuç. Tek fotoğraf — doğruluk ölçümü değildir |
| Kamera (gerçek cihaz, gerçek araç, canlı trafik görüntüsü) | **Denenmedi** |
| Telefon modu (gerçek araç içinde, gerçek hareketle) | **Denenmedi** |
| Fiziksel cihaz | **Denenmedi** (bağlı cihaz yoktu) |
| Ses / titreşim / konuşma çıkışı | **Doğrulanmadı** (emülatör sessiz başlatıldı; kod yolu yalnızca sahte çıkışla test edildi) |
| Sürüm (release) APK'sı | Derlenmedi (imzalama yapılandırılmadı) |
| CI (GitHub Actions) | İş akışı yazıldı, **henüz çalıştırılmadı** (dal uzak depoya gönderilmedi) |

## Ortam

Windows 11, Flutter 3.32.1 / Dart 3.8.1, Android SDK (compileSdk 36, minSdk 24), NDK 27.0.12077973, JDK 21.

# Yol Haritası

Aşamalar sırayla yürütülür. Her aşamanın sonunda: biçimlendirme, analiz, test, derleme, belge güncellemesi, commit ve kısa rapor.

| Aşama | Konu | Kabul ölçütü | Durum |
|---|---|---|---|
| 00 | Ortam denetimi | Araç sürümleri doğrulandı, depo hazır | ✔ |
| 01 | İskelet | Uygulama açılır; tema, dil, gezinme çalışır | ✔ |
| 02 | Araç profilleri ve veri tabanı | Profil oluşturulur, kalıcıdır; şema sürümlü | ✔ |
| 03 | Radar ekranı | Profil değişince çizim değişir; yakınlaştırma / kaydırma / dokunma | ✔ |
| 04 | Simülasyon | Sabit adımlı, tohumlu; 20 senaryo | ✔ |
| 05 | Takip, füzyon, risk | Senaryolar beklentiyi karşılar; yanlış alarm senaryosunda alarm yok | ✔ |
| 06 | Uyarılar ve MVP | Uçtan uca çevrimdışı çalışan APK | ✔ |
| 07 | Telefon sensörleri | IMU ve GPS gerçek veriyle okunur; izinler kullanım anında; bulunmayan sensör "yok" olarak bildirilir | ✔ |
| 08 | Kamera ve yapay zekâ | Cihaz üstü nesne algılama; görüntü kaydedilmez; mesafe "tahmin" etiketli | ✔ |
| 09 | Analiz ekranları | Füzyon, takip ve risk hesabının ara değerleri izlenir | ✔ |
| 10 | Kayıt ve oynatma | Oturum kaydedilir, yeniden oynatılır; CSV / JSON dışa aktarma | ✔ |
| 11 | Test ve istatistik | Senaryo testleri uygulamadan koşulur; ölçütler yalnızca referans veriden | ✔ |
| 12 | Kalibrasyon ve sensör yerleşimi | Sensör konumu düzenlenir; telefon montaj kalibrasyonu | ✔ |
| 13 | Montaj rehberi | Araç türüne göre sensör yerleşim önerileri | ✔ |
| 14 | Harici donanım | DENEYAP / ESP32 veri protokolü ve sahte adaptör (gerçek donanım yok) | ✔ |
| 15 | Sürüm | Son belgeler, sürüm APK'sı, kullanıcı kılavuzu (ön sürüm 0.10.0) | ✔ |

Aşama 06 sonrası her aşama, çalışan MVP'yi bozmadan eklenir.

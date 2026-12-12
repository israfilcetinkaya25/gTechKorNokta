# Sıradaki Adımlar

## Hemen (kullanıcı kararı gerekir)

1. **`develop` dalını GitHub'a göndermek** — onay bekliyor. Gönderildikten sonra CI iş akışının ilk koşusu izlenecek.
2. **Fiziksel cihazda deneme** — APK: `build/app/outputs/flutter-apk/app-debug.apk`. Özellikle ses, titreşim ve Türkçe konuşma (Ayarlar → "Uyarıyı dene") ile telefon sensörleri modu (Panel → Çalışma modu) ve kamera (Diğer → Kamera ve yapay zekâ) denenecek. Ayrıca Diğer → Raporlar'dan bir dışa aktarma dosyasının paylaşılıp açılması. Kamera ekranındaki çıkarım hızı not edilmeli.

## Aşama 07 — Telefon sensörleri (tamamlandı)

Kalan doğrulama: gerçek cihazla araç içinde deneme (GPS hızı ve sapma hızı gerçek hareketle).

Özgün plan:

1. `sensors_plus`, `geolocator`, `permission_handler` sürümlerini pub.dev'de ve Flutter 3.32 ile doğrula; sabitle.
2. `PhoneSensorProvider`: ivmeölçer, jiroskop, manyetometre, GPS → `SensorFrame`.
3. Konum izni kullanım anında istenir; reddedilirse sensör "yok" olarak bildirilir, uygulama çalışmaya devam eder.
4. `capabilities()` cihazda bulunmayan sensörleri `available: false` döndürür.
5. Çalışma modu seçimi (panel + ayarlar); telefon sensörleri modunda SENTETİK etiketi kalkar, GERÇEK gösterilir.
6. `EgoEstimator` gerçek IMU/GPS ile denenir; telefon montaj açısı kalibrasyona (Aşama 12) kadar "tahmini" işaretlenir.
7. Testler: sahte platform kanallarıyla sağlayıcı testleri; izin reddi akışı.

## Aşama 08 — Kamera ve nesne algılama (tamamlandı)

Kalan doğrulama: gerçek cihazda hız ve yatay tutuş; gerçek trafik görüntüsüyle algılama.

Özgün plan:

1. `camera` + cihaz üstü model (aday: `tflite_flutter` + EfficientDet-Lite0 veya MediaPipe Tasks). Önce uyumluluğu doğrula.
2. Kamera izni kullanım anında; görüntü kaydedilmez, cihazdan çıkmaz.
3. Algılamalar `CameraDetection` olarak hatta girer; mesafe yalnızca tahmin olarak işaretlenir.
4. Model dosyasının lisansı `docs/REFERENCES.md` içine yazılır.

## Aşama 09 — Analiz ekranları (tamamlandı)

Özgün plan:

1. Füzyon ekranı: sensör başına algılama sayıları, eşleşme istatistikleri, ham noktalar.
2. Takip ekranı: takip listesi (kimlik, sınıf, konum, hız, belirsizlik, yaş, kaynak, tahmin işareti).
3. Risk ekranı: taraf başına değerlendirme, nedenler, TTC / CPA ara değerleri, güven.
4. "Diğer" menüsündeki üç devre dışı öğe etkinleştirilir.

## Aşama 10 — Kayıt, yeniden oynatma, dışa aktarma (tamamlandı)

Özgün plan:

1. `ReplaySensorProvider`: kaydedilmiş oturumun çerçevelerini zaman damgasına göre yeniden verir; `DataSource.replay` etiketi korunur.
2. Oturum listesi ekranı ("Raporlar"): kayıtlı oturumlar, süre, çerçeve ve uyarı sayısı; oynat / sil.
3. Çalışma modu seçicisinde "Kayıt oynatma" etkinleştirilir.
4. CSV / JSON dışa aktarma (uyarılar, oturum özeti, çerçeveler). Dosya paylaşımı için paket seçimi önce doğrulanır.
5. Aynı kayıt iki kez oynatıldığında aynı risk çıktısı (tekrarlanabilirlik testi).

## Aşama 11 — Test ve istatistik merkezi, sistem sağlığı (tamamlandı)

Özgün plan:

1. Test merkezi ekranı: senaryolar uygulama içinden arayüzsüz koşulur (tek veya toplu); sonuç `test_results` tablosuna yazılır.
2. Ölçütler (kesinlik, duyarlılık, konum/hız hatası, uyarı gecikmesi) yalnızca simülasyonun referans verisinden hesaplanır ve SENTETİK etiketiyle gösterilir; referansı olmayan oturum için ölçüt gösterilmez.
3. İstatistik ekranı: koşu geçmişi, senaryo başına son sonuç, uyarı sayıları (gerçek / sentetik ayrı).
4. Sistem sağlığı ekranı: sensör durumu, döngü süresi, kare hızı, veri tabanı boyutu, kayıt sayıları, günlükler.
5. Test sonuçlarının CSV / JSON dışa aktarması.

## Aşama 12 — Kalibrasyon ve sensör yerleşim düzenleyicisi (tamamlandı)

Kalan doğrulama: kalibrasyon yordamlarının gerçek araçta denenmesi.

Özgün plan:

1. Sensör yerleşim düzenleyicisi: profilin sensörleri araç çizimi üzerinde eklenir, taşınır, döndürülür, silinir; görüş açısı ve menzil düzenlenir; değişiklik kullanıcı profiline kaydedilir (hazır profil önce kopyalanır).
2. Kalibrasyon merkezi: telefonun montaj açısı (araç dururken yer çekimi vektöründen eğim; düz sürüşte ivme yönünden sapma — yapılamıyorsa "tahmini"), jiroskop sıfır kayması, kameranın konumu / bakış yönü / görüş açısı.
3. `CalibrationProfile` kaydedilir; kalibre edilmemiş değerler arayüzde "kalibre edilmedi" etiketiyle kalır, varsayım sayı uydurulmaz.
4. Kamera geometrisi kalibrasyondan okunur (KNOWN_ISSUES #10d).

## Aşama 13 — Montaj rehberi (tamamlandı)

Özgün plan:

1. Araç türüne göre sensör yerleşim önerileri (hangi bölge için hangi sensör, nereye, hangi yöne) — etkin profilin ölçülerinden türetilen ÖRNEK değerler; belirli bir ürün veya araç için doğrulanmış montaj talimatı değildir.
2. Telefon tutucu ve kamera yerleşimi için genel yönergeler; güvenlik uyarıları (sürücünün görüşünü kapatmama, hava yastığı bölgeleri, kablolama).
3. Önerilen yerleşimin tek dokunuşla düzenleyiciye aktarılması ve kapsama oranının gösterilmesi.

## Aşama 14 — Harici donanım protokolü ve sahte adaptör (tamamlandı — yalnızca yazılım)

Protokol (GT1), çözücü, `ExternalSensorProvider`, sahte düğüm ve bağlantı ekranı yazıldı. Gerçek donanım için kalanlar (bu projede donanım olmadan yapılamaz):

1. DENEYAP / ESP32 tarafında GT1 satırları üreten gönderici yazılımı.
2. Bir `HardwareTransport` uygulaması (USB seri, BLE veya Wi-Fi) — paket seçimi pub.dev'de sürüm ve Flutter 3.32 uyumu doğrulanarak yapılmalı; gerekli izinler kullanım anında istenmeli.
3. Gerçek sensörle uçtan uca deneme; saat kayması ve hata oranı ölçümü.

## Aşama 15 — Sürüm (tamamlandı — ön sürüm 0.10.0)

Kullanıcı kılavuzu yazıldı, sürüm APK'sı hata ayıklama anahtarıyla derlendi. Planlanan 16 aşama (00–15) yazılım olarak tamamlandı.

## Sıradaki: doğrulama (yazılım dışı kaynak gerektirir)

Öncelik sırasıyla:

1. **Dalın uzak depoya gönderilmesi** (kullanıcı onayı gerekir) ve CI iş akışının ilk kez çalıştırılması.
2. **Fiziksel Android cihazda deneme:** kurulum, izin akışları, ses / titreşim / konuşma, kamera hızı, sürüm APK'sının çalışması.
3. **Emülatörde elle deneme:** montaj rehberi ve harici donanım ekranları (şimdiye dek yalnızca otomatik testle doğrulandı).
4. **Gerçek araçta deneme (yolcu koltuğundan, güvenli ortamda):** telefon kalibrasyonu, GPS / IMU hareket kestirimi.
5. **Gerçek donanım:** Aşama 14 başlığındaki üç madde.
6. Dağıtım imza anahtarı (depo dışında tutulur) ve 1.0.0 için ölçüt listesi.

## Küçük işler (herhangi bir zamanda)

- Yerleşim düzenleyicisinde yakınlaştırma ve risk bölgesi düzenleme (KNOWN_ISSUES #12, #12b).

- Test sonucunda kullanılan risk eşiklerinin saklanması (KNOWN_ISSUES #14d).
- Kamera ve telefon sensörü hatalarının olay günlüğüne yazılması (#14f).

- Oynatmada ileri/geri sarma (KNOWN_ISSUES #10).
- Profil dışa aktarmasının dosya paylaşımıyla yapılması (#15).

- Sol yan kameranın sağ arkadaki hedefe katkı vermesinin nedeni (KNOWN_ISSUES #14a).

- Senaryo adlarının yerelleştirilmesi (#11).
- Konuşma motoru hatasının ayarlar ekranında gösterilmesi (#19).
- Uygulama simgesi (#22).
- `integration_test` ile bir uçtan uca akış.

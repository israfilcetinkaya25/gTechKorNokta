# Sıradaki Adımlar

## Hemen (kullanıcı kararı gerekir)

1. **`develop` dalını GitHub'a göndermek** — onay bekliyor. Gönderildikten sonra CI iş akışının ilk koşusu izlenecek.
2. **Fiziksel cihazda deneme** — APK: `build/app/outputs/flutter-apk/app-debug.apk`. Özellikle ses, titreşim ve Türkçe konuşma (Ayarlar → "Uyarıyı dene") ile telefon sensörleri modu (Panel → Çalışma modu) denenecek.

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

## Aşama 08 — Kamera ve nesne algılama

1. `camera` + cihaz üstü model (aday: `tflite_flutter` + EfficientDet-Lite0 veya MediaPipe Tasks). Önce uyumluluğu doğrula.
2. Kamera izni kullanım anında; görüntü kaydedilmez, cihazdan çıkmaz.
3. Algılamalar `CameraDetection` olarak hatta girer; mesafe yalnızca tahmin olarak işaretlenir.
4. Model dosyasının lisansı `docs/REFERENCES.md` içine yazılır.

## Küçük işler (herhangi bir zamanda)

- `RiskConfig.fromJson` / `copyWith` eksik dört alan (KNOWN_ISSUES #9).
- Senaryo adlarının yerelleştirilmesi (#11).
- Konuşma motoru hatasının ayarlar ekranında gösterilmesi (#19).
- Uygulama simgesi (#22).
- `integration_test` ile bir uçtan uca akış.

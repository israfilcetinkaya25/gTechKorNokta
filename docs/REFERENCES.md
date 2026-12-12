# Kaynaklar

## Kullanılan araç ve paketler

| Paket | Sürüm | Kullanım | Sayfa |
|---|---|---|---|
| Flutter | 3.32.1 | Uygulama çatısı | https://docs.flutter.dev |
| flutter_riverpod | 3.3.2 | Durum yönetimi | https://pub.dev/packages/flutter_riverpod |
| go_router | 17.0.0 | Yönlendirme | https://pub.dev/packages/go_router |
| sqflite | ^2.4.2 | Yerel veri tabanı | https://pub.dev/packages/sqflite |
| sqflite_common_ffi | ^2.3.6 | Testlerde SQLite | https://pub.dev/packages/sqflite_common_ffi |
| audioplayers | 6.6.0 | Uyarı sesi | https://pub.dev/packages/audioplayers |
| vibration | 3.1.8 | Titreşim | https://pub.dev/packages/vibration |
| flutter_tts | 4.2.5 | Konuşmalı uyarı | https://pub.dev/packages/flutter_tts |
| sensors_plus | 7.1.1 | İvmeölçer, jiroskop | https://pub.dev/packages/sensors_plus |
| geolocator | 14.0.2 | Konum, hız, konum izni | https://pub.dev/packages/geolocator |
| camera | 0.11.0 | Kamera önizleme ve kare akışı | https://pub.dev/packages/camera |
| tflite_flutter | 0.12.1 | Cihaz üstü model çıkarımı (LiteRT / TensorFlow Lite) | https://pub.dev/packages/tflite_flutter |
| share_plus | 12.0.2 | Dışa aktarılan dosya için sistem paylaşım sayfası | https://pub.dev/packages/share_plus |
| intl | ^0.20.2 | Yerelleştirme | https://pub.dev/packages/intl |

Kesin sürümler `pubspec.lock` dosyasındadır.

## Düzenlemeler (yalnızca bağlam; uygunluk iddiası yoktur)

- UNECE R151 — Kör Nokta Bilgi Sistemi (BSIS)
- UNECE R159 — Kalkış Bilgi Sistemi (MOIS)

Bu belgeler, sistemin hangi durumları ele alması gerektiğine dair fikir vermek için anılmıştır. Uygulama bu düzenlemelere göre test edilmemiştir ve uygunluğu doğrulanmamıştır.

## Yöntemler

- Sabit hızlı (CV) Kalman filtresi ve en yakın komşu veri ilişkilendirme — standart hedef takibi yöntemleri.
- Kinematik bisiklet modeli — araç hareketi için.
- En yakın yaklaşma noktası (CPA) ve çarpışmaya kalan süre (TTC) — standart tanımlar.
- xorshift32 — tekrarlanabilir sözde rastgele sayı üretimi.

## Varlıklar

- **Nesne algılama modeli:** `assets/models/efficientdet_lite0.tflite` — EfficientDet-Lite0, COCO 2017 ile eğitilmiş, 320×320 uint8 girdi, algılama son işlemi dâhil. Kaynak: TensorFlow Lite Task Library örnek modeli (`https://storage.googleapis.com/download.tensorflow.org/models/tflite/task_library/object_detection/android/lite-model_efficientdet_lite0_detection_metadata_1.tflite`). Lisans: Apache-2.0. Etiket dosyası (`coco_labels.txt`) modelin içindeki `labelmap.txt` dosyasından çıkarılmıştır. Modelin yayımlanan doğruluk değerleri bu uygulamada yeniden ölçülmemiştir.

- Uyarı sesleri `tools/gen_sounds.py` ile sentezlenmiştir; üçüncü taraf ses kaydı içermez.
- Simgeler Material Icons kümesindendir (Flutter ile gelir).
- Hazır araç profillerindeki ölçüler **örnek değerlerdir**; herhangi bir marka veya modele ait doğrulanmış veri değildir.

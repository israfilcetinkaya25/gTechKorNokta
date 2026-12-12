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

- Uyarı sesleri `tools/gen_sounds.py` ile sentezlenmiştir; üçüncü taraf ses kaydı içermez.
- Simgeler Material Icons kümesindendir (Flutter ile gelir).
- Hazır araç profillerindeki ölçüler **örnek değerlerdir**; herhangi bir marka veya modele ait doğrulanmış veri değildir.

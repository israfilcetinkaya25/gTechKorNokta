# Sensör Protokolü

## Ortak sözleşme

Bütün veri kaynakları `SensorProvider` arayüzünü uygular (`lib/domain/interfaces/sensor_provider.dart`):

```dart
abstract interface class SensorProvider {
  String get id;
  DataSource get source;
  List<SensorConfiguration> get sensors;
  bool get isRunning;
  Future<List<SensorCapability>> capabilities();
  Future<void> start();
  Future<void> stop();
  List<SensorFrame> poll(double sessionTime);
  String? get lastError;
}
```

| Kaynak | Sınıf | Durum |
|---|---|---|
| Simülasyon | `SimulatedSensorProvider` | Çalışıyor |
| Telefon | `PhoneSensorProvider` (IMU, GPS) | Çalışıyor |
| Telefon kamerası | `CameraSensorProvider` | Çalışıyor (emülatörde doğrulandı) |
| Kayıt oynatma | `ReplaySensorProvider` | Çalışıyor: kayıtlı çerçeveleri zaman damgası + sensör gecikmesi anında, `DataSource.replay` ve `originalSource` ile verir; kayıt bitince `finished` olur |
| Harici donanım | `ExternalSensorProvider` + sahte adaptör | Aşama 14 |

`SensorManager` kaynakları başlatır, durdurur, çerçevelerini birleştirir ve tek tek sensörlerin kapatılmasına izin verir.

## Kurallar

1. **Veri yok ≠ hedef yok.** Çalışan sensör her ölçüm döneminde çerçeve yollar; hedef yoksa `measurements` boştur. Çerçeve gelmemesi arızadır.
2. **Zaman damgası ölçüm anıdır.** Gecikme (`latency`) teslim anını etkiler, damgayı değil. Füzyon ölçümü, aracın o andaki pozuna göre yerleştirir.
3. **Sıra numarası** sensör başına birer artar; `SensorHealthMonitor` atlamalardan veri kaybını hesaplar.
4. **Bulunmayan sensör** `capabilities()` içinde `available: false` olarak bildirilir; yerine sahte veri üretilmez.
5. **Kaynak etiketi** her çerçevede bulunur ve takibe, risk değerlendirmesine, uyarı kaydına kadar taşınır.

## Telefon sensörleri

`PhoneSensorProvider`, `PhoneSensorSource` soyutlaması üzerinden çalışır (gerçek: `DevicePhoneSensorSource` — `sensors_plus`, `geolocator`; testte sahte kaynak).

- **IMU:** ivme ve dönüş hızı **cihaz eksenlerinde** bildirilir; telefonun araç içindeki montaj açısı kalibre edilmemiştir. Yalnızca düşey eksen etrafındaki dönüş hızı (`yawRate`) montajdan bağımsız hesaplanır: düşey yön, ivmeölçerin süzülmüş (yerçekimi) vektöründen alınır. İvmeölçer yoksa `yawRate` `null` kalır.
- **GPS:** hız ve yön ölçülemediğinde `null` bildirilir (Android'in 0 değeri "bilinmiyor" sayılır).
- **İzin:** konum izni oturum başlatılırken istenir. Reddedilirse GPS dinlenmez, IMU çalışmaya devam eder.
- **Durdurma:** oturum duraklatılınca veya uygulama arka plana geçince bütün dinleyiciler kapatılır.
- Yeni ölçüm yoksa çerçeve yollanmaz; sensör sağlığı bunu "veri yok" olarak gösterir.

## Telefon kamerası

`CameraSensorProvider`, `CameraDetectionSource` soyutlaması üzerinden çalışır (gerçek: `DeviceCameraDetectionSource` — `camera` + `ObjectDetectorModel`; testte sahte kaynak).

Kare → YUV 4:2:0'dan dik RGB'ye (320×320) → model → kutular → `CameraDetection` ölçümleri.

- **Varsayılan kapalıdır.** Kullanıcı kamera ekranından açar; izin oturum başlatılırken istenir; oturum duraklatılınca kamera kapanır.
- **Görüntü saklanmaz ve gönderilmez.** Kareler yalnızca bellekte işlenir; ses açılmaz.
- **Her işlenen kare bir çerçeve yollar**; ilgili nesne yoksa ölçüm listesi boştur.
- **Süzme:** güven puanı eşiğin (varsayılan 0,5) altındakiler ve araç/yaya/hayvan dışındaki etiketler hatta girmez.
- **Yön (`azimuth`):** kutunun merkezinden ve yatay görüş açısından. Görüş açısı cihazdan okunmaz: kalibrasyon merkezinde girilen değer, girilmediyse 0,87 rad VARSAYIMI kullanılır.
- **Mesafe (`estimatedRange`):** kutu yüksekliği ve sınıfın tipik boyundan TAHMİN. Kutu görüntünün üst/alt kenarına dayanıyorsa veya çok küçükse `null`. Hiçbir yerde ölçüm olarak sunulmaz; takipte `rangeIsEstimate` olarak taşınır ve risk "orta" ile sınırlanır.
- **Konum:** kalibrasyon merkezinde girildiyse o konum, yön ve görüş açısı kullanılır (`calibration: estimated`); girilmediyse kameranın aracın arkasında, ortada, geriye baktığı VARSAYILIR (`notCalibrated`).
- **Zaman damgası:** karenin alındığı an (çıkarım gecikmesi düşülür).
- **Sağlık:** beklenen en düşük hız 1 kare/s; gerçek hız ölçülüp kamera ekranında gösterilir.

### Modlara göre kullanım

| Mod | Simülasyon | Telefon sensörleri | Araç hareket kestirimi |
|---|---|---|---|
| Tam simülasyon | Evet | Hayır | Sanal sensörlerden |
| Telefon sensörleri | Hayır | Evet | Telefonun GPS hızı ve sapma hızından |
| Hibrit | Evet | Evet (yalnızca izlenir ve gösterilir) | Sanal sensörlerden — gerçek veri karıştırılmaz |

Telefon modunda araçta mesafe ölçen sensör olmadığı için risk motoru bölgeler için "veri yetersiz" bildirir. Kamera açıksa algılanan nesneler takip edilir, ancak mesafe tahmin olduğundan bunlara dayalı risk "orta"yı aşamaz. Hibrit modda kamera algılamaları yalnızca kamera ekranında gösterilir ve sağlığı izlenir; sanal sensörlerin takipleriyle birleştirilmez.

## Sensör sağlığı

| Durum | Koşul |
|---|---|
| `connecting` | Henüz çerçeve gelmedi, bekleme süresi dolmadı |
| `active` | Çerçeveler zamanında geliyor |
| `stale` | Son çerçeve beklenen dönemin birkaç katı kadar gecikti |
| `fault` | Uzun süredir çerçeve yok |
| `disabled` | Kullanıcı kapattı |

Çerçeve durumu ayrıca `blocked` (görüş kapalı) veya `degraded` (gürültülü) olabilir. Kör noktayı izleyen bir sensör arızalanırsa risk motoru o taraf için `sensorFault` değerlendirmesi üretir.

## Sanal sensör modelleri

`VirtualSensorModels` gerçek durumdan gürültülü, gecikmeli ve eksik olabilen ölçümler üretir: menzil ve görüş açısı sınırı, örtülme (aracın kendi gövdesi ve diğer nesneler), ölçüm gürültüsü, kaçırma olasılığı, yanlış hedef, gecikme. Yağmur, sis ve ışık etkileri **temsilîdir**; gerçek bir sensörün fiziksel performansı modellenmemiştir.

## Harici donanım (plan — uygulanmadı)

DENEYAP Kart / ESP32 tabanlı bir sensör düğümü için hedeflenen çerçeve içeriği `SensorFrame` JSON'unun aynısıdır (satır başına bir JSON, UTF-8). Taşıma katmanı (BLE, Wi-Fi veya USB seri), bağlantı el sıkışması ve zaman eşitlemesi Aşama 14'te belirlenecek ve gerçek donanımla doğrulanana kadar "tamamlandı" sayılmayacaktır.

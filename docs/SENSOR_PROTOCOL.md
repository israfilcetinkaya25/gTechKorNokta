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
| Telefon | `PhoneSensorProvider` (IMU, GPS) | Çalışıyor; kamera Aşama 08 |
| Kayıt oynatma | `ReplaySensorProvider` | Aşama 10 |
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

### Modlara göre kullanım

| Mod | Simülasyon | Telefon sensörleri | Araç hareket kestirimi |
|---|---|---|---|
| Tam simülasyon | Evet | Hayır | Sanal sensörlerden |
| Telefon sensörleri | Hayır | Evet | Telefonun GPS hızı ve sapma hızından |
| Hibrit | Evet | Evet (yalnızca izlenir ve gösterilir) | Sanal sensörlerden — gerçek veri karıştırılmaz |

Telefon modunda araçta algılama sensörü olmadığı için risk motoru her taraf için "veri yetersiz" bildirir.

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

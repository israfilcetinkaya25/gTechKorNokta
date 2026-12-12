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
| Harici donanım | `ExternalSensorProvider` + `HardwareTransport` | Satır protokolü ve çözücü çalışıyor; **yalnızca sahte düğümle** (`MockHardwareTransport`) denendi. Gerçek taşıma katmanı (BLE / Wi-Fi / USB) yok |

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

## Harici donanım satır protokolü (GT1)

> **Durum:** protokol, çözücü ve sağlayıcı yazıldı ve yalnızca yazılımsal sahte düğümle denendi. DENEYAP Kart / ESP32 üzerinde çalışan bir gönderici yazılımı, BLE / Wi-Fi / USB seri taşıma katmanı ve gerçek kartla deneme **yoktur**. Aşağıdaki tanım, kart tarafı yazılırken uyulacak sözleşmedir.

### Satır biçimi

```
$GT1,<tür>,<JSON>*HH\n
```

| Parça | Anlam |
|---|---|
| `$` | Satır başı |
| `GT1` | Protokol adı (`GT`) ve sürümü (`1`). Başka sürüm `badVersion` ile reddedilir |
| `<tür>` | `H` el sıkışma, `F` sensör çerçevesi |
| `<JSON>` | Tek satırlık UTF-8 JSON nesnesi (satır sonu içermez) |
| `*HH` | Sağlama toplamı: `$` ile **son** `*` arasındaki bütün UTF-8 baytlarının XOR'u, iki haneli onaltılık (büyük/küçük harf kabul edilir) |

Satır en çok 32 768 karakterdir. Satır sonu `\n` veya `\r\n` olabilir. Birimler SI'dır (m, s, m/s, radyan).

### H — el sıkışma

```
$GT1,H,{"node":"deneyap-1","fw":"1.0.0","t":12.500,"sensors":["radar_rear_left","radar_rear_right"]}*HH
```

| Alan | Zorunlu | Anlam |
|---|---|---|
| `node` | evet | Düğüm adı |
| `fw` | hayır | Düğüm yazılım sürümü |
| `t` | evet | Satır gönderilirken düğüm saati (s, düğüm açılışından beri) |
| `sensors` | hayır | Düğümün veri yollayacağı sensör kimlikleri (bilgi amaçlı) |

El sıkışma bağlantı kurulunca ve düğüm her yeniden başladığında yollanır. Alıcı `saat kayması = alım anındaki oturum saati − t` değerini saklar ve sıra numarası takibini sıfırlar. El sıkışmadan önce gelen çerçeveler `noHandshake` ile reddedilir.

### F — sensör çerçevesi

```
$GT1,F,{"id":"radar_rear_left","ty":"radar","t":12.650,"n":42,"st":"ok","m":[{"kind":"radar","range":8.2,"azimuth":-0.12,"radialVelocity":-1.4}]}*HH
```

| Alan | Zorunlu | Anlam |
|---|---|---|
| `id` | evet | Sensör kimliği; uygulamadaki araç profilinde bulunmalıdır |
| `ty` | evet | Sensör türü (`SensorType` adı); profildeki türle aynı olmalıdır |
| `t` | evet | ÖLÇÜM anı, düğüm saatinde (s) |
| `n` | evet | Sensör başına artan sıra numarası (tam sayı, ≥ 0) |
| `st` | hayır | `ok` (varsayılan), `degraded`, `blocked` |
| `m` | evet | Ölçüm listesi; biçim `docs/DATA_CONTRACTS.md` içindeki ölçüm JSON'larının aynısıdır |

- Sensör çalışıyor ama hedef görmüyorsa `"m":[]` ile çerçeve **yollanır**. Hiç satır gelmemesi veri yokluğudur ve sağlık izleyicisi tarafından arıza sayılır.
- Bilinmeyen değer alanı yazılmaz ya da `null` yazılır; uydurma sayı yollanmaz.
- Sensörün araç üzerindeki konumu ve bakış yönü karttan **gelmez**; uygulamadaki araç profilinin sensör yerleşimi kullanılır.
- Veri kaynağını düğüm bildirmez: alıcı gerçek taşımada `external`, sahte düğümde `simulated` yazar.

### Alıcının doğrulaması

| Ret nedeni | Koşul |
|---|---|
| `malformed` | `$` yok, `*HH` yok / yanlış yerde, alan eksik, ad `GT` değil |
| `tooLong` | Satır 32 768 karakterden uzun |
| `badChecksum` | Sağlama toplamı tutmuyor |
| `badVersion` | `GT1` dışında sürüm |
| `unknownType` | Tür `H` / `F` değil |
| `badPayload` | JSON bozuk, zorunlu alan eksik / yanlış türde, bilinmeyen sensör türü veya durum |
| `noHandshake` | El sıkışmadan önce çerçeve |
| `unknownSensor` | Kimlik profilde yok |
| `typeMismatch` | Tür profildekinden farklı |
| `outOfOrder` | Sıra numarası bir öncekinden büyük değil (yinelenen / geç gelen satır) |
| `badTimestamp` | Zaman sonlu değil, alım anından 0,5 s'den fazla ileride veya 5 s'den eski |

Reddedilen satır hiçbir zaman çerçeveye dönüşmez; ret sayısı neden bazında tutulur. Sıra numarasındaki boşluklar "kayıp çerçeve" olarak sayılır.

### Bilinen sınırlar

- Saat eşitleme tek noktalıdır: iletim gecikmesi el sıkışmadaki kaymaya karışır, saat sürüklenmesi düzeltilmez. Gerçek donanımda ölçülmemiştir.
- XOR sağlama toplamı tek bayt hatalarını yakalar; birbirini götüren çoklu hataları yakalamaz. Gürültülü hatta CRC gerekebilir.
- Uygulamadan düğüme komut (yapılandırma, zaman sorgusu) yoktur; protokol tek yönlüdür.
- LiDAR gibi büyük çerçeveler için JSON hantaldır; ikili biçim tanımlanmadı.

### Sahte düğüm (`MockHardwareTransport`)

Simülasyonun ürettiği sensör çerçevelerini GT1 satırlarına çevirip aynı çözücüden geçirir. Düğüm saati oturum saatinden 100 s ileridedir (saat kayması yolu denenir). İsteğe bağlı olarak satırların yaklaşık %5'i bozulur, kaybolur, yarıda kesilir veya yinelenir. Veri SENTETİK olarak etiketlenir ve arayüzde SAHTE DONANIM yazar; gerçek donanım bağlantısı gibi sunulmaz. "Diğer → Harici donanım" ekranından açılır.

# Veri Sözleşmeleri

Bütün modeller `lib/domain/models` altındadır, değişmezdir ve `toJson` / `fromJson` taşır. Birimler SI'dır: metre, saniye, m/s, radyan. Zaman damgaları oturum başından itibaren saniyedir.

## Genel kurallar

- Bilinmeyen değer `null` olur; alan atlanmaz, sayı uydurulmaz.
- Her ölçüm kaynağını taşır: `DataSource { phone, simulated, replay, external }`. `simulated` ve `replay` sentetik sayılır.
- Sayım türleri JSON'da adlarıyla (`"critical"`) saklanır; bilinmeyen ad güvenli varsayılana düşer.
- Şema sürümü: `SensorFrame.schemaVersion = 1`, `VehicleProfile.schemaVersion = 1`, `SimulationScenario.schemaVersion = 1`.

## SensorFrame

Bir sensörün tek ölçüm anı.

| Alan | Tür | Açıklama |
|---|---|---|
| `sensorId` | String | Profildeki sensör kimliği |
| `sensorType` | SensorType | |
| `source` | DataSource | |
| `timestamp` | double (s) | Ölçümün yapıldığı an (teslim anı değil) |
| `seq` | int | Sensör başına artan sıra numarası; atlama = kayıp çerçeve |
| `measurements` | List | Boş liste **"hedef yok"** demektir |
| `status` | FrameStatus | `ok`, `degraded`, `blocked` |
| `originalSource` | DataSource? | Yeniden oynatmada özgün kaynak |

Hiç çerçeve gelmemesi **"veri yok"** (arıza) demektir.

## Ölçüm türleri

| Tür | Başlıca alanlar |
|---|---|
| `RadarDetection` | mesafe, azimut, radyal hız (uzaklaşan pozitif), ölçüm belirsizlikleri |
| `LidarDetection` | ışın açıları ve mesafeleri (isabet yoksa `null`) |
| `UltrasonicMeasurement` | mesafe (`null` = menzilde yankı yok) |
| `CameraDetection` | sınıf, güven, normalleştirilmiş kutu (0–1), tahmini mesafe (`null` olabilir) |
| `ImuMeasurement` | ivme (m/s²), açısal hız (rad/s) |
| `GpsMeasurement` | konum, hız, yön, doğruluk |
| `ScalarMeasurement` | tekerlek hızı, direksiyon açısı, mafsal açısı vb. |

## TrackedObject

Araç çerçevesinde bir takip.

| Alan | Açıklama |
|---|---|
| `trackId` | Takip kimliği |
| `position`, `velocity`, `relativeVelocity` | Araç çerçevesinde; hız dünyaya göre, bağıl hız araca göre |
| `positionStd`, `velocityStd` | Kestirim belirsizliği (1σ) |
| `objectClass`, `classConfidence` | Sınıf bilgisi yoksa `unknown` |
| `confidence` | Takip güveni (0–1) |
| `age`, `timeSinceUpdate`, `hits` | |
| `confirmed` | En az 3 isabet |
| `coasting` | Son konum ölçüm değil, tahmin |
| `synthetic` | Sentetik veriden mi |
| `sensorIds` | Katkı veren sensörler |
| `rangeIsEstimate` | Mesafe kamera tahmini |
| `bearingAmbiguous` | Yalnızca mesafe ölçüldü, yön bilinmiyor |

## RiskAssessment / RiskSummary

`RiskAssessment`: `level`, `side`, `reasons` (öncelik sırasıyla), `trackId`, `objectClass`, `ttc` (yalnızca çarpışma geometrisi varsa), `minDistance`, `timeOfMinDistance`, `currentDistance`, `closingSpeed`, `zoneIds`, `confidence`, `synthetic`.

`RiskLevel`: `none`, `low`, `medium`, `high`, `critical`, `insufficientData`, `sensorFault`.

`RiskSummary`: `overall`, taraf başına seviye (`bySide`) ve öncelik sırasına dizilmiş değerlendirmeler.

## AlertEvent

`id`, `wallTime`, `sessionTime`, `level`, `side`, `reason`, `synthetic`, `channels` (`visual`, `sound`, `vibration`, `speech`, `log`), `objectClass`, `trackId`, `ttc`, `distance`, `sessionId`.

## VehicleProfile

`id`, `name`, `brand`, `model`, `type`, `geometry` (uzunluk, genişlik, yükseklik, dingil mesafesi, ön/arka çıkıntı, minimum dönüş yarıçapı, isteğe bağlı treyler), `sensors`, `zones`, `dataQuality` (`sample`, `userMeasured`, `verified`), `builtIn`, `autoZones`, `autoSensors`.

Geometri doğrulaması: `uzunluk = dingil mesafesi + ön çıkıntı + arka çıkıntı` (±2 cm), dönüş yarıçapı ≥ dingil mesafesi.

## SimulationScenario

`id`, `name`, `description`, `seed`, `duration`, `egoCommands`, `objects`, `environment` (ışık, yağmur, sis, yol düzeni), `faults` (bağlantı kopması, engelleme, gürültü artışı), `egoStart`, `egoInitialSpeed`, `vehicleProfileId`, beklentiler (`expectHazard`, `expectedSide`, `expectSensorFault`).

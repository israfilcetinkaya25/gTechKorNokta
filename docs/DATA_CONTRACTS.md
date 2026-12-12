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
| `originalSource` | DataSource? | Yeniden oynatmada özgün kaynak (oynatılan çerçevede `source = replay`) |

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

## Dışa aktarma biçimleri

Tanım: `lib/domain/algorithms/session_export.dart`. CSV dosyaları UTF-8 (BOM'lu), virgül ayırıcılı, nokta ondalıklıdır; birimler SI'dır; bilinmeyen değer boş hücredir.

| Dosya | İçerik |
|---|---|
| `gtech_alerts_*.csv` | Uyarı geçmişi: `alert_id, session_id, wall_time_utc, session_time_s, data, level, side, reason, object_class, track_id, ttc_s, distance_m, channels` |
| `gtech_sessions_*.csv` | Oturum özeti: `session_id, started_utc, ended_utc, mode, data, profile_id, scenario_id, seed, duration_s, frame_count, alert_count` |
| `gtech_frames_*.csv` | Bir oturumun sensör çerçeveleri, ölçüm başına bir satır (21 sütun): `timestamp_s, sensor_id, sensor_type, source, data, seq, status, kind, valid, range_m, azimuth_rad, radial_velocity_mps, object_class, confidence, range_is_estimate, speed_mps, yaw_rate_radps, latitude_deg, longitude_deg, value, unit`. Ölçümsüz çerçeve `kind = none` satırıyla yazılır ("hedef yok" bilgisi kaybolmaz) |
| `gtech_session_*.json` | Tek oturum: oturum kaydı (profil kopyası ve niyet değişiklikleriyle), çerçeveler ve o oturumun uyarıları |

`data` sütunu `real` veya `synthetic` değerini taşır; gerçek ve sentetik satırlar aynı dosyada bulunsa da her satırda ayrıca etiketlidir.

### Test sonuçları

| Dosya | İçerik |
|---|---|
| `gtech_tests_*.csv` | Koşu başına bir satır (28 sütun): `result_id, time_utc, data, scenario_id, profile_id, vehicle_type, mode, passed, failure_reasons, true_positives, false_positives, false_negatives, precision, recall, f1, position_mae_m, position_rmse_m, velocity_mae_mps, first_hazard_time_s, reference_hazard_time_s, alert_delay_s, false_alarm_rate, id_switches, alert_count, frame_count, seed, duration_s, compute_ms` |
| `gtech_tests_*.json` | `format: gtech-test-results`; her sonucun bütün ölçümleri (`TestResult.toJson`) |

`TestResult.metrics`, `ScenarioRunResult.toJson()` çıktısıdır; ek olarak `scenarioName` ve `profileName` taşır. Beklentisi olmayan senaryoda `passed` null (CSV'de boş hücre), ölçülemeyen ölçüt null olur. Başarısızlık nedenleri kodlardır: `expectedHazardNotRaised`, `unexpectedHazard`, `expectedSideNotRaised`, `expectedSensorFaultNotRaised`.

### Olay günlüğü (`logs` tablosu)

| Etiket | İleti örneği |
|---|---|
| `session` | `start mode=fullSimulation profile=builtin_car scenario=right_motorcycle`, `end mode=… duration=… frames=… alerts=… max=…` |
| `sensor` | `fault sensor=<sensör kimliği> t=3.20`, `recovered sensor=<sensör kimliği> t=5.00` |
| `test` | `batch done=20/20 failed=0 errors=0`, `run_error scenario=… error=…` |

## Kalibrasyon (`CalibrationProfile`, `settings` tablosunda `calibration` anahtarı)

Bütün alanlar boş (null) başlar; yalnızca ilgili adım yapıldığında dolar.

| Alan | Birim | Kaynak |
|---|---|---|
| `mountUp` | birim vektör [x, y, z], cihaz eksenleri | Dururken ölçüm: ortalama ivmenin yönü |
| `gravity` | m/s² | Aynı ölçümdeki ivme büyüklüğü (9,3–10,3 dışında ise kaydedilmez) |
| `gyroBias` | rad/s [x, y, z] | Dururken ölçüm: jiroskop ortalaması |
| `mountForward` | birim vektör, cihaz eksenleri | Düz hızlanma: yatay ortalama ivmenin yönü (≥ 0,6 m/s²) |
| `cameraX`, `cameraY`, `cameraHeight` | m, araç çerçevesi | Kullanıcı girer |
| `cameraYaw`, `cameraHorizontalFov` | rad | Kullanıcı girer |
| `mountCalibratedAtMs`, `forwardCalibratedAtMs`, `cameraSetAtMs` | epoch ms | — |

Cihaz eksenleri Android sözleşmesidir: x sağ, y üst kenar, z ekrandan dışarı. Araç ivmesi: `boyuna = (a − g·yukarı) · ileri`, `yanal = (a − g·yukarı) · (yukarı × ileri)`.

## Sensör yerleşimi

Elle düzenlenen yerleşim profilin `sensors` listesinde saklanır ve `autoSensors: false` olur. Yeni sensör kimlikleri `user_<tür>_<n>` biçimindedir. Doğrulama kodları: `duplicateId`, `emptyName`, `invalidNumber`, `outsideVehicle` (gövde + 0,5 m pay), `heightOutOfRange`, `fovOutOfRange`, `rangeOutOfRange`, `rateOutOfRange`.

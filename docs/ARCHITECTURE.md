# Mimari

## Katmanlar

```
presentation  →  app  →  domain  ←  infrastructure
                              ↑
                            core
```

| Katman | Klasör | İçerik | Bağımlılık kuralı |
|---|---|---|---|
| core | `lib/core` | `Vec2`, `Pose2`, çokgen geometrisi, tohumlu RNG, istatistik | Hiçbir şeye bağlı değil |
| domain | `lib/domain` | Modeller, depo ve sensör arayüzleri, algoritmalar | Yalnızca `core`; Flutter yok |
| infrastructure | `lib/infrastructure` | Simülasyon motoru, sanal sensörler, `SensorManager`, SQLite depoları, uyarı çıkışları | `domain` arayüzlerini uygular |
| app | `lib/app` | Tema, yönlendirme, Riverpod sağlayıcıları, `SessionController` | Hepsini birleştirir |
| presentation | `lib/presentation` | Ekranlar, `RadarView` | Durumu yalnızca sağlayıcılardan okur |

Desenler: MVVM (ekran ↔ Riverpod `Notifier`), Repository (arayüz `domain`'de, uygulama `infrastructure`'da), bağımlılık enjeksiyonu (`appServicesProvider` açılışta gerçek, testte bellek içi servislerle değiştirilir).

## Veri akışı

```
SensorProvider'lar (Simüle / Telefon / Kayıt / Harici)
        │  poll(sessionTime) → List<SensorFrame>
        ▼
   SensorManager ──► SensorHealthMonitor   (veri yok / gecikme / engel)
        │
        ▼
   EgoEstimator        tekerlek hızı, GPS hızı, jiroskop → araç pozu (odometri)
        │
        ▼
   SensorFusionEngine  ölçümleri zaman sırasına dizer, araç çerçevesine taşır,
        │              aracın kendi gövdesini/treylerini ayıklar
        ▼
   ObjectTrackingEngine  sabit hızlı Kalman filtresi, Mahalanobis eşleştirme,
        │                Doppler güncellemesi, 3 isabetle doğrulama
        ▼
   RiskEngine          süpürülen alan tahmini, TTC, bölge kuralları, gerekçeler
        │
        ▼
   AlertManager        histerezis, bekleme süresi, tekrar, tek ses kanalı önceliği
        │
        ▼
   AlertOutput (ses, titreşim, konuşma) + AlertRepository (kayıt) + arayüz
```

Bu zincirin tamamı `PerceptionPipeline.process(now, frames)` içinde toplanır ve saf Dart'tır. `SessionController` zinciri 50 ms'de bir (performans modunda 100 ms) çalıştırır.

## Harici donanım hattı

`HardwareTransport` (metin satırı taşır) → `HardwareLinkDecoder` (GT1 çözme, sağlama toplamı, saat kayması, sıra denetimi; `lib/domain/algorithms/hardware_protocol.dart`) → `ExternalSensorProvider` → `SensorManager`. Şu an tek taşıma `MockHardwareTransport`'tır: simülasyon sağlayıcısını sarar, verisi `simulated` etiketlidir. Gerçek taşıma katmanı yoktur. Ayrıntı: [SENSOR_PROTOCOL.md](SENSOR_PROTOCOL.md).

## Kamera hattı

`camera` kare akışı → `yuv420ToRgb` (dik, 320×320) → `ObjectDetectorModel` (ayrı yalıtkan) → `parseDetectionOutputs` → `CameraSensorProvider` → `CameraGeometry.toMeasurements` (etiket eşleme, yön, mesafe tahmini) → `SensorFrame`. Saf hesaplar (`CameraGeometry`) `lib/domain` içindedir; eklentiye bağlı kod `lib/infrastructure/camera` içindedir ve `CameraDetectionSource` arayüzüyle soyutlanır.

## Simülasyon

`SimulationEngine` sabit zaman adımlıdır (20 ms) ve arayüz kare hızından bağımsızdır. Aynı senaryo + profil + tohum her zaman aynı sensör çerçevelerini üretir (kendi xorshift32 üreteci, sensör başına ayrı akış).

Motorun gerçek durumu (`SimWorldView`) üç yerde kullanılır: sanal sensör modelleri, radardaki isteğe bağlı "gerçek konum" katmanı ve `ScenarioRunner` doğrulaması. **Risk motoruna verilmez.**

## Araç profilleri

`VehicleProfile` = geometri + sensör yerleşimi + risk bölgeleri. `VehicleDefaults`, geometriden bölgeleri ve sensörleri parametrik olarak türetir; profil `autoZones` / `autoSensors` işaretliyse ölçü değişince yeniden üretilir. Treylerli araçlarda bölgeler treylere bağlanabilir (`attachedToTrailer`) ve mafsal açısıyla birlikte döner.

## Koordinat sistemi

- Araç çerçevesi: orijin arka aks ortası, +X ileri, +Y sol, açılar radyan (saat yönünün tersi pozitif).
- Radar ekranı: ileri yön ekranın yukarısı, aracın solu ekranın solu.

## Durum yönetimi

| Sağlayıcı | Durum |
|---|---|
| `appServicesProvider` | Depolar, uyarı çıkışı, açılışta yüklenen veriler |
| `settingsProvider` | `AppSettings` (her değişiklik kaydedilir) |
| `customProfilesProvider`, `allProfilesProvider`, `activeProfileProvider` | Araç profilleri |
| `customScenariosProvider`, `builtInScenariosProvider` | Senaryolar |
| `sessionProvider` | Çalışan oturumun anlık görüntüsü (`SessionState`) |
| `alertHistoryProvider` | Uyarı geçmişi sorgusu |

## Yönlendirme

`go_router` ile: `/` (açılış) → `/onboarding` veya kabuk (`/dashboard`, `/radar`, `/simulation`, `/vehicles`, `/more`). Alt sayfalar: `/vehicles/edit/:id`, `/more/sensors`, `/more/alerts`, `/more/settings`, `/more/about`. Telefonda alt gezinme çubuğu, 720 dp ve üstünde yan ray kullanılır.

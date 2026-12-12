# Test Planı

## Düzeyler

| Düzey | Araç | Kapsam | Komut |
|---|---|---|---|
| Birim | `flutter_test` | Geometri, modeller, takip, risk, uyarı, sensör sağlığı, simülasyon, veri tabanı | `flutter test` |
| Widget | `flutter_test` | İlk kurulum, gezinme, simülasyon kontrolleri, profil seçimi, dil, tema | `flutter test test/app` |
| Senaryo (arayüzsüz) | `ScenarioRunner` | 20 senaryo, gerçek duruma karşı ölçüm | `dart run tools/run_scenarios.dart` |
| Bütünleşik (cihazda) | `integration_test` | **Henüz yazılmadı** (Aşama 11) | — |
| Elle | Emülatör / cihaz | Ekran görünümü, ses, titreşim, konuşma | — |

## Test dosyaları

| Dosya | Konu |
|---|---|
| `test/core/geometry_test.dart` | Vektör, poz, çokgen, ışın kesişimi, RNG tekrarlanabilirliği |
| `test/domain/models_test.dart` | JSON gidiş-dönüş, geometri doğrulaması, hazır profiller |
| `test/domain/tracking_test.dart` | Takip başlatma, doğrulama, silme, Doppler, yalnızca mesafe ölçümü |
| `test/domain/risk_engine_test.dart` | TTC, bölge kuralları, manevra, sensör arızası, yetersiz veri |
| `test/domain/alert_and_health_test.dart` | Histerezis, bekleme süresi, öncelik, sensör sağlığı |
| `test/simulation/simulation_test.dart` | Belirlenimcilik, araç modeli, sanal sensörler, senaryolar |
| `test/infrastructure/database_test.dart` | Depolar, toplu yazma, v1 → v2 göçü, saklama süresi |
| `test/app/app_test.dart` | Oturum denetleyicisi ve arayüz akışları |

## Senaryo doğrulaması

`ScenarioRunner` her senaryoyu arayüzsüz koşar ve algılama hattının çıktısını simülasyonun gerçek durumuyla karşılaştırır:

- **TP / FP / FN, kesinlik, duyarlılık** — doğrulanmış takiplerin gerçek nesnelerle eşleşmesi
- **Konum ve hız hatası (MAE)**
- **Uyarı gecikmesi** — gerçek duruma göre tehlikenin başladığı an ile ilk uyarı arasındaki fark
- **Kimlik değişimi** — aynı nesnenin takip kimliğinin değişme sayısı
- **Özet (digest)** — aynı tohumla sonucun bit düzeyinde aynı kaldığının denetimi

Senaryo beklentileri: `expectHazard` (tehlike uyarısı beklenir / beklenmez), `expectedSide`, `expectSensorFault`.

## Kurallar

- Ölçütler yalnızca gerçek referans verisinden hesaplanır. Referans yoksa değer `null` kalır ve "ölçülmedi" olarak gösterilir.
- Simülasyon ölçümleri her zaman **SENTETİK** etiketiyle raporlanır ve gerçek dünya başarımı olarak sunulmaz.
- Algılama, takip veya risk kodunu değiştiren her değişiklikten sonra senaryo tablosu yeniden koşulur ve `docs/TEST_RESULTS.md` güncellenir.

## Henüz kapsanmayanlar

- Fiziksel cihazda çalışma, gerçek ses / titreşim / konuşma çıkışı
- `integration_test` ile cihaz üstü akışlar
- Uzun süreli çalışma (bellek, pil, ısınma) ve düşük donanımlı cihaz başarımı
- Erişilebilirlik denetimi (ekran okuyucu, büyük yazı)
- Gerçek sensör verisiyle doğrulama

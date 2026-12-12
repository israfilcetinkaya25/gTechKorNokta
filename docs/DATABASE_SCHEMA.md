# Veri Tabanı Şeması

SQLite (`sqflite`), dosya adı `AppDatabase.fileName`, **şema sürümü 2**. Tanım: `lib/infrastructure/database/app_database.dart`.

Göçler sürüm sırasına göre bir listede tutulur; yeni kurulum bütün adımları, yükseltme yalnızca eksik adımları çalıştırır. v1 → v2 göçü testle doğrulanır (`test/infrastructure/database_test.dart`).

## Sürüm 1

| Tablo | Sütunlar | Not |
|---|---|---|
| `profiles` | `id` TEXT PK, `json` TEXT, `updated_at` INTEGER | Yalnızca kullanıcı profilleri; hazır profiller koddadır |
| `settings` | `key` TEXT PK, `value` TEXT | `app` (AppSettings), `calibration` (CalibrationProfile) |
| `scenarios` | `id` TEXT PK, `json` TEXT, `updated_at` INTEGER | Kullanıcı senaryoları |
| `alerts` | `id` TEXT PK, `wall_time` INTEGER, `session_id` TEXT, `synthetic` INTEGER, `level` TEXT, `json` TEXT | İndeks: `wall_time` |
| `logs` | `id` INTEGER PK AUTOINCREMENT, `time` INTEGER, `level` TEXT, `tag` TEXT, `message` TEXT | İndeks: `time` |

## Sürüm 2

| Tablo | Sütunlar | Not |
|---|---|---|
| `sessions` | `id` TEXT PK, `started_at` INTEGER, `json` TEXT | İndeks: `started_at` |
| `frames` | `id` INTEGER PK AUTOINCREMENT, `session_id` TEXT, `t` REAL, `sensor_id` TEXT, `json` TEXT | İndeks: `(session_id, t)`; toplu yazılır |
| `test_results` | `id` TEXT PK, `time` INTEGER, `scenario_id` TEXT, `profile_id` TEXT, `json` TEXT | İndeks: `time` |

Zamanlar epoch milisaniyesidir; `frames.t` oturum saniyesidir.

`sessions.json` (`SimulationSession`): kimlik, başlangıç/bitiş, mod, senaryo ve profil kimliği, çerçeve ve uyarı sayısı, sentetik işareti; ayrıca oynatma için `profile` (kayıt anındaki profilin tam kopyası) ve `intents` (sinyal / vites değişiklikleri: `time`, `indicator`, `gear`). Bu iki alan JSON içinde olduğundan şema sürümü değişmedi; eski kayıtlarda bulunmazlar ve o kayıtlar güncel profil ile, niyet bilgisi olmadan oynatılır.

## Saklama

- Açılışta, ayarlardaki saklama süresinden (varsayılan 30 gün, 0 = süresiz) eski uyarı, oturum, çerçeve ve günlük kayıtları silinir.
- "Bütün geçmiş kayıtları sil" profilleri ve ayarları korur.
- Sensör çerçeveleri yalnızca "Oturumları kaydet" açıksa yazılır. Kamera görüntüsü hiçbir zaman saklanmaz.

## Yeni göç ekleme

1. `_migrations` listesine yeni adımı ekleyin, `schemaVersion`'ı artırın.
2. Var olan adımları değiştirmeyin.
3. Önceki sürümden yükseltme testi ekleyin.
4. Bu belgeyi güncelleyin.

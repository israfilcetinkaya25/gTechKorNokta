# Katkı Kuralları

## Dallar

| Dal | Amaç |
|---|---|
| `main` | Kararlı, gösterilebilir sürüm |
| `develop` | Birleştirme dalı |
| `feature/<konu>` | Yeni özellik |
| `fix/<konu>` | Hata düzeltme |

Geçmiş yeniden yazılmaz, force push yapılmaz.

## Commit

Küçük ve tek konulu commit'ler; ilk satır ne yapıldığını söyler (Türkçe, emir kipi gerekmez):

```
Risk motoru: treylere bağlı bölgeler mafsal açısıyla döner
```

## Göndermeden önce

```bash
dart format lib test tools
flutter analyze
flutter test
dart run tools/run_scenarios.dart   # algılama / takip / risk kodu değiştiyse
```

Hepsi temiz olmalı. Davranış değiştiyse ilgili belge (`docs/`) ve `CHANGELOG.md` güncellenir.

## Kod kuralları

- `lib/domain` Flutter, veri tabanı veya simülasyon içe aktarmaz.
- İçeride SI birimleri; dönüşüm yalnızca gösterimde.
- Bilinmeyen değer `null`; sayı uydurulmaz.
- Her ölçüm ve türevi kaynağını (`DataSource`) taşır.
- Arayüz metni `tools/gen_l10n.py` içine eklenir (TR + EN), ardından `python tools/gen_l10n.py && flutter gen-l10n`.
- Risk bilgisi yalnızca renkle verilmez: renk + simge + metin.
- Yeni paket: sürümün varlığını ve uyumunu doğrula, gerekçesini `docs/TECHNICAL_DECISIONS.md` içine yaz.
- Yeni izin: yalnızca gerekliyse, kullanım anında istenir, README'nin gizlilik bölümüne yazılır.

## Test

- Yeni algoritma → birim testi.
- Yeni ekran → en az bir widget testi.
- Hata düzeltme → hatayı yeniden üreten test.

## Güvenlik ve gizlilik

API anahtarı, parola veya kişisel veri depoya girmez. Kamera görüntüsü ve konum verisi üçüncü taraf sunuculara gönderilmez.

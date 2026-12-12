# AGENTS.md — Yapay zekâ ajanları ve yeni geliştiriciler için çalışma kuralları

Bu depoda çalışmaya başlamadan önce sırasıyla şunları okuyun:

1. [docs/PROJECT_STATE.md](docs/PROJECT_STATE.md) — neredeyiz, ne doğrulandı
2. [docs/NEXT_STEPS.md](docs/NEXT_STEPS.md) — sıradaki iş
3. [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — katmanlar ve veri akışı
4. [docs/KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md) — bilinen sınırlamalar

## Değişmez kurallar

- **Araştırma prototipi.** Sertifikalı güvenlik sistemi değildir. Fren, gaz veya direksiyona müdahale eden kod yazılmaz. UNECE R151/R159 uygunluğu, gerçek sensör performansı veya tamamlanmış donanım entegrasyonu doğrulanmadan iddia edilmez.
- **Gerçek ve sentetik veri ayrıdır.** Her ölçüm `DataSource` taşır; arayüzde SENTETİK/GERÇEK etiketi gösterilir. Gerçek ve sentetik ölçümler aynı takipte birleştirilmez.
- **"Veri yok" ≠ "hedef yok".** Sensör çalışıp hedef görmüyorsa boş ölçümlü çerçeve yollar; hiç çerçeve gelmemesi arızadır.
- **Bilinmeyen değer `null` olur**, rastgele veya varsayılan sayı uydurulmaz. Başarı oranı, doğruluk gibi ölçütler yalnızca gerçek referans verisinden hesaplanır.
- **İçeride SI birimleri** (m, s, m/s, radyan). Dönüşüm yalnızca gösterimde yapılır.
- **Risk motoru simülasyonun gerçek durumuna (ground truth) erişmez.** Yalnızca sensör çerçevelerinden türetilen takipleri kullanır.
- **Gizlilik:** kamera görüntüsü ve konum cihazdan çıkmaz, görüntü varsayılan olarak kaydedilmez. İzinler kullanım anında istenir; gereksiz izin eklenmez.
- **Sır yok:** API anahtarı, parola, kişisel veri depoya girmez.
- **Git:** geçmiş silinmez, force push yapılmaz. Uzak depoya gönderme kullanıcı onayıyla yapılır. Çalışma `develop` veya `feature/*`, `fix/*` dallarında yürür.
- **Dürüst raporlama:** çalıştırılmayan test veya derleme "başarılı" yazılmaz.

## Koordinat sistemi

- Araç çerçevesi: orijin arka aks ortası (zeminde), **+X ileri, +Y sol**, açılar radyan ve saat yönünün tersine.
- Dünya çerçevesi: araç orijinde +X yönüne bakarak başlar; şerit genişliği 3,5 m, sol şerit Y = +3,5.
- Radar radyal hızı: uzaklaşan hedef pozitif.

## Her değişiklikte

```bash
dart format lib test tools
flutter analyze            # "No issues found!" olmalı
flutter test               # hepsi geçmeli
dart run tools/run_scenarios.dart   # algılama/risk kodu değiştiyse: beklentisi olan senaryolar "true"
```

Sonra `docs/PROJECT_STATE.md`, gerekiyorsa `docs/TEST_RESULTS.md`, `docs/KNOWN_ISSUES.md`, `docs/NEXT_STEPS.md` ve `CHANGELOG.md` güncellenir.

## Sık düşülen tuzaklar

- Dil metinleri `tools/gen_l10n.py` içindedir; ARB dosyaları elle düzenlenmez. Arayüzde sabit metin kullanılmaz.
- `lib/domain` Flutter'a, veri tabanına veya simülasyona bağımlı olamaz.
- Yeni paket eklemeden önce sürümün pub.dev'de var olduğunu ve Flutter 3.32 ile uyumunu doğrulayın; sürümü sabitleyin, `pubspec.lock` depoda kalır.
- Windows'ta proje D:, pub önbelleği C: sürücüsünde olduğunda Kotlin artımlı derleme bozulur; `android/gradle.properties` içindeki `kotlin.incremental=false` bu yüzden vardır.
- Hazır profil ölçüleri ÖRNEK değerlerdir; belirli bir marka/modele ait doğrulanmış veri gibi sunulmaz.

# G-TECH — Akıllı Kör Nokta Algılama, Sensör Simülasyonu ve Dinamik Risk Analiz Sistemi

G-TECH DENEYAP Teknoloji Takımı'nın, farklı araç türlerinin kör noktalarındaki nesneleri algılayan, risk seviyesini hesaplayan ve sürücüyü uyaran sisteminin **mobil prototipi** (`gtech_mobile`).

> **Önemli:** Bu uygulama eğitim ve araştırma prototipidir. Sertifikalı bir otomotiv güvenlik sistemi değildir, gerçek trafikte güvenlik amacıyla kullanılmamalıdır. Fren, gaz veya direksiyona müdahale etmez. UNECE R151/R159 gibi düzenlemelere uygunluk iddiası yoktur.

## Ne yapar?

- Tek bir ortak çekirdek, **dinamik araç profilleriyle** otomobilden treylerli araca kadar farklı araçlara uyarlanır (10 hazır örnek profil + kullanıcı profilleri).
- Radar, LiDAR, ultrasonik, kamera, IMU, GPS ve tekerlek hızı sensörleri **yazılımla simüle edilir**; harici donanım veya internet gerekmez.
- Dört çalışma modu: tam simülasyon, telefon sensörleri (gerçek IMU ve GPS), hibrit, kayıt oynatma. Gerçek ve sentetik veri her zaman ayrı etiketlenir.
- İsteğe bağlı **kamera ile cihaz üstü nesne algılama** (yaya, bisiklet, motosiklet, otomobil, kamyon, otobüs). Görüntü kaydedilmez ve cihazdan çıkmaz; kamera mesafesi yalnızca tahmindir.
- Sensör füzyonu → nesne takibi → risk analizi → uyarı zinciri gerçek zamanlı çalışır; sonuç 2B radar ekranında gösterilir.
- Füzyon, takip ve risk hesabının ara değerlerini gösteren **analiz ekranları**.
- 20 hazır senaryo, elle sürüş ve sürükle-bırak sahne düzenleme içeren simülasyon laboratuvarı.
- **Oturum kaydı ve yeniden oynatma:** kaydedilen sensör verisi algılama hattına yeniden verilir; uyarılar, oturumlar ve sensör çerçeveleri CSV / JSON olarak dışa aktarılır.
- **Test ve doğrulama merkezi:** senaryolar uygulama içinden koşulur; ölçütler yalnızca simülasyonun referans verisinden hesaplanır ve SENTETİK etiketiyle gösterilir. İstatistik ve sistem sağlığı ekranları.
- **Sensör yerleşim düzenleyicisi ve kalibrasyon merkezi:** sensörler araç çizimi üzerinde düzenlenir; telefonun montajı ve kameranın konumu ölçülür / girilir. Ölçülmeyen değer "kalibre edilmedi" kalır.
- **Montaj rehberi:** araç profiline göre örnek sensör yerleşimi ve genel montaj yönergeleri.
- **Harici donanım (yalnızca yazılım):** DENEYAP / ESP32 için satır protokolü ve sahte düğüm. Gerçek donanım bağlantısı yoktur.
- Görsel, sesli, titreşimli ve konuşmalı uyarılar; uyarı geçmişi yerel SQLite veri tabanında saklanır.
- Türkçe / İngilizce arayüz, açık / koyu tema.

Kullanım: [docs/USER_GUIDE.md](docs/USER_GUIDE.md). Güncel durum ve yapılmamış işler için: [docs/PROJECT_STATE.md](docs/PROJECT_STATE.md), [docs/KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md).

## Gereksinimler

| Araç | Sürüm (doğrulanan) |
|---|---|
| Flutter | 3.32.1 (stable) |
| Dart | 3.8.1 |
| Android SDK | compileSdk 36, minSdk 24 (Android 7.0) |
| NDK | 27.0.12077973 |
| JDK | 17 veya 21 |

## Çalıştırma

```bash
flutter pub get
flutter run                 # bağlı cihaz veya emülatörde
flutter build apk --debug   # build/app/outputs/flutter-apk/app-debug.apk
```

## Geliştirme komutları

```bash
dart format lib test tools          # biçimlendirme
flutter analyze                     # statik analiz
flutter test                        # birim + widget testleri
dart run tools/run_scenarios.dart   # 20 senaryoyu arayüzsüz koşar, ölçüm tablosu basar
python tools/gen_l10n.py && flutter gen-l10n   # dil metinlerini yeniden üretir
python tools/gen_sounds.py          # uyarı seslerini yeniden üretir
```

## Klasör yapısı

```
lib/
  core/            Matematik ve geometri (Vec2, Pose2, çokgen işlemleri, RNG)
  domain/          Modeller, arayüzler, algoritmalar (saf Dart, Flutter'a bağımsız)
  infrastructure/  Simülasyon, sensör yönetimi, veri tabanı, uyarı çıkışları
  app/             Tema, yönlendirme, Riverpod sağlayıcıları, oturum denetleyicisi
  presentation/    Ekranlar ve bileşenler
  l10n/            ARB dil dosyaları (tools/gen_l10n.py üretir)
test/              Birim ve widget testleri
tools/             Geliştirme betikleri
docs/              Proje belgeleri (kalıcı proje hafızası)
```

Mimari ayrıntıları: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). Katkı kuralları: [CONTRIBUTING.md](CONTRIBUTING.md). Yapay zekâ ajanları için çalışma kuralları: [AGENTS.md](AGENTS.md).

## Gizlilik

Uygulama hesap, bulut veya sunucu kullanmaz ve internete bağlanmaz.

| İzin | Ne zaman | Neden |
|---|---|---|
| Titreşim | Her zaman (kullanıcıya sorulmaz) | Yüksek ve kritik risk uyarıları |
| Konum | Yalnızca "Telefon sensörleri" veya "Hibrit" modunda oturum başlatılırken | GPS hızı; veri cihazdan çıkmaz, reddedilirse uygulama GPS'siz çalışır |

| Kamera | Yalnızca kullanıcı "Kamerayla nesne algıla"yı açıp oturumu başlattığında | Cihaz üstü nesne algılama; görüntü kaydedilmez, gönderilmez, ses alınmaz |

Hata ayıklama (debug) derlemesi, Flutter geliştirme araçları için INTERNET izni içerir; sürüm derlemesinde bu izin yoktur.

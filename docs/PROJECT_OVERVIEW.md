# Proje Özeti

**Proje:** G-TECH — Akıllı Kör Nokta Algılama, Sensör Simülasyonu ve Dinamik Risk Analiz Sistemi
**Ekip:** G-TECH DENEYAP Teknoloji Takımı
**Uygulama:** `gtech_mobile` (Flutter, Android)

## Amaç

Otomobil, motosiklet, minibüs, panelvan, kamyonet, kamyon, otobüs, çekici, treylerli araç ve iş makinesi gibi farklı araçların kör noktalarındaki nesneleri algılayan, çarpışma riskini hesaplayan ve sürücüyü uyaran bir sistemin yazılımını, donanım hazır olmadan önce telefonda çalışır hâle getirmek.

## Temel ilkeler

| İlke | Anlamı |
|---|---|
| Önce mobil | İlk hedef çalışan bir Android uygulamasıdır. |
| Önce simülasyon | Bütün sensörler yazılımla üretilebilir; donanım beklenmez. |
| Çevrimdışı | İnternet, hesap veya sunucu gerekmez. |
| Tek çekirdek | Araç başına ayrı uygulama yok; fark araç profilinden gelir. |
| Donanımdan bağımsız | Bütün veri kaynakları aynı `SensorProvider` sözleşmesini uygular. |
| Yapılandırmayla yönetim | Geometri, sensör yerleşimi, risk bölgeleri ve eşikler veridir, kod değil. |
| Test edilebilir | Algılama zinciri saf Dart'tır ve arayüzsüz koşturulabilir. |

## Çalışma modları

1. **Tam simülasyon** — bütün veriler sentetik (şu an çalışan mod).
2. **Telefon sensörleri** — IMU, GPS, kamera (Aşama 07–08).
3. **Hibrit** — gerçek telefon sensörleri + sanal sensörler, ayrı etiketlenir.
4. **Kayıt oynatma** — kaydedilmiş oturumun yeniden oynatılması (Aşama 10).

## Kapsam dışı

- Araç kontrolüne (fren, gaz, direksiyon) müdahale.
- Sertifikasyon veya düzenlemeye uygunluk iddiası.
- Bulut hizmetleri, kullanıcı hesapları.

## Sınırlamalar

Tek bir telefon kamerası bütün kör noktaları göremez. Monoküler görüntüden mesafe yalnızca tahmin edilir. Simülasyon sonuçları gerçek dünya performansını temsil etmez. Risk eşikleri deneyseldir.

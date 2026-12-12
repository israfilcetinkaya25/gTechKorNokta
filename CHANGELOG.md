# Değişiklik Günlüğü

## [0.1.0] — 12.12.2026 — İlk çevrimdışı MVP

### Eklendi

- Flutter projesi (`gtech_mobile`, Android), katmanlı mimari.
- Çekirdek: 2B geometri, tohumlu rastgele sayı üreteci, istatistik yardımcıları.
- Modeller: araç profili ve geometrisi, sensör yapılandırması, ölçümler, takipler, risk, senaryo.
- Parametrik risk bölgesi ve sensör yerleşimi üretimi; 10 hazır örnek araç profili.
- Simülasyon motoru (sabit adım, belirlenimci), sanal radar / LiDAR / ultrasonik / kamera / IMU / GPS / tekerlek hızı.
- 20 hazır senaryo, arıza enjeksiyonu (bağlantı kopması, engelleme, gürültü).
- Sensör sağlığı izleme, araç hareket kestirimi, sensör füzyonu, nesne takibi, risk motoru, uyarı yöneticisi.
- Arayüzsüz senaryo koşucusu ve ölçüm tablosu (`tools/run_scenarios.dart`).
- SQLite veri tabanı (şema v2), sürümlü göçler, saklama süresi.
- Ekranlar: açılış, ilk kurulum, ana panel, canlı radar, simülasyon laboratuvarı, araç profilleri ve düzenleyici, sensör merkezi, uyarı geçmişi, ayarlar, hakkında.
- Görsel, sesli, titreşimli ve konuşmalı uyarılar.
- Türkçe / İngilizce dil, açık / koyu tema, telefon / tablet düzeni.
- Proje belgeleri, CI iş akışı, GitHub şablonları.

### Doğrulandı

- 145 birim ve widget testi, statik analiz, 19 senaryo beklentisi, hata ayıklama APK'sı, emülatörde elle deneme.

### Doğrulanmadı

- Fiziksel cihaz, gerçek ses / titreşim / konuşma çıkışı, sürüm APK'sı, CI koşusu.

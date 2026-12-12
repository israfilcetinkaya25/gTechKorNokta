# Test Sonuçları

**Tarih:** 12.12.2026 · **Dal:** `develop` · **Ortam:** Windows 11, Flutter 3.32.1, Dart 3.8.1

## Özet

| Denetim | Komut | Sonuç |
|---|---|---|
| Statik analiz | `flutter analyze` | Sorun yok |
| Birim + widget testleri | `flutter test` | 239 / 239 geçti |
| Senaryo koşusu | `dart run tools/run_scenarios.dart` | Beklentisi olan 19 senaryonun 19'u geçti |
| Hata ayıklama APK'sı | `flutter build apk --debug` | Derlendi |
| Sürüm APK'sı | `flutter build apk --release` | Derlendi (88,2 MB, hata ayıklama anahtarıyla imzalı); emülatörde (Pixel 6a AVD) kuruldu, açıldı ve tam simülasyon oturumu başlatıldı (14 / 14 sensör etkin); kamera / model yolu sürüm derlemesinde denenmedi |
| Emülatör denemesi | Pixel 6a AVD, elle | Açılış, ilk kurulum, panel, radar, simülasyon, profil ekranları çalıştı |

**Aşama 10 testleri** (`test/app/replay_test.dart`): oynatma sağlayıcısının zamanlaması ve etiketleri, aynı kaydın iki kez oynatılmasında aynı risk çıktısı, oynatmada uyarıların geçmişe yazılmaması, CSV / JSON biçimi, Raporlar ekranı.

**Aşama 11 testleri** (`test/app/test_center_test.dart`): istatistik özeti (yinelenen koşu, null ölçüt, gerçek/sentetik ayrımı), test merkezi denetleyicisi (koşu, etkin profil, hata, durdurma), yalıtkan ile satır içi koşunun eşitliği, test sonucu CSV / JSON biçimi, olay günlüğü, üç ekranın uçtan uca akışı.

**Aşama 12 testleri** (`test/app/sensor_layout_test.dart`, `test/app/calibration_test.dart`): sensör şablonları, konum sınırlama, yerleşim doğrulama kodları, bölge kapsaması (sensörsüz 0, her yönü gören sensörle 1, treyler bölgeleri), düzenleyici akışı (kopyala, ekle, sürükle, kaydet, sil, sıfırla; geçersiz yerleşim kaydedilmez); durağan / ileri yön hesabı ve başarısızlık nedenleri, araç ivmesi işaretleri, kalibrasyon modelinin gidiş-dönüşü, jiroskop sapmasının dönüş hızından çıkarılması, kamera yapılandırması, ölçüm denetleyicisi, kalibrasyon ekranı.

**Aşama 13 testleri** (`test/app/mounting_guide_test.dart`): bakış yönü dilimleri, on hazır profilin her biri için önerilerin tutarlılığı (uzaklıklar, gövde dışı taşma, her kör nokta bölgesini gören en az bir sensör), önerinin elle düzenlenmiş yerleşimden bağımsızlığı, rehber ekranı.

**Aşama 14 testleri** (`test/app/hardware_protocol_test.dart`, 13 test): sağlama toplamı, el sıkışma ve çerçeve kodlama / çözme (boş çerçeve korunur), bozuk / eksik / yanlış sürümlü / yanlış türde / eksik alanlı satırların nedeniyle reddi, el sıkışmasız çerçeve, saat kayması, sıra dışı / yinelenen / kayıp çerçeve sayımı, bilinmeyen sensör, tür uyuşmazlığı, geçersiz zaman, yeniden el sıkışma; sahte düğüm üzerinden hatasız hatta simülasyonla birebir aynı çerçeveler, hatalı hatta ret ve kayıp sayaçları; ayar kalıcılığı; donanım ekranı (uyarı, SAHTE DONANIM etiketi, sayaçlar, ret nedenleri). **Gerçek donanım verisi içermez.**

**Uygulama içi koşu (emülatör, 12.12.2026):** 20 senaryodan 19'u geçti, 1'i beklentisiz (özel senaryo şablonu); toplam doğru / yanlış / kaçan = 3694 / 178 / 355, kesinlik 0,95, duyarlılık 0,91. Bu değerler **sentetiktir**.

**Yapılmayanlar:** fiziksel cihaz denemesi, ses / titreşim / konuşma çıkışının duyularak doğrulanması, sürüm APK'sı, CI koşusu.

## Senaryo tablosu — SENTETİK

Aşağıdaki değerler **simülasyon ölçümleridir**; sanal sensör modellerine karşı hesaplanmıştır ve gerçek dünya başarımını göstermez.

Sütunlar: TP / FP / FN = doğru / yanlış / kaçan takip örneği, P = kesinlik, R = duyarlılık, MAE = konum hatası (m), vMAE = hız hatası (m/s), tUyarı = ilk tehlike uyarısı (s), tRef = gerçek duruma göre tehlikenin başlangıcı (s), Kimlik = takip kimliği değişimi.

| Senaryo | Sonuç | En yüksek seviye | TP | FP | FN | P | R | MAE | vMAE | tUyarı | tRef | Kimlik |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| right_motorcycle | Geçti | sağ: orta | 130 | 0 | 4 | 1,00 | 0,97 | 0,12 | 0,45 | 3,54 | 3,42 | 0 |
| left_car | Geçti | sol: yüksek | 156 | 0 | 6 | 1,00 | 0,96 | 0,14 | 0,62 | 4,20 | 4,32 | 0 |
| truck_cyclist | Geçti | sağ: orta | 195 | 0 | 5 | 1,00 | 0,97 | 0,04 | 0,04 | 0,36 | 0,06 | 0 |
| bus_right_turn | Geçti | sağ: kritik, sol: kritik | 165 | 11 | 6 | 0,94 | 0,96 | 0,05 | 0,36 | 0,24 | 0,06 | 3 |
| reverse_maneuver | Geçti | arka: kritik, sağ: yüksek, sol: orta | 146 | 0 | 4 | 1,00 | 0,97 | 0,04 | 0,22 | 2,22 | 2,28 | 0 |
| parking_obstacle | Geçti | arka: yüksek | 95 | 0 | 4 | 1,00 | 0,96 | 0,04 | 0,12 | 4,08 | 2,34 | 7 |
| lane_change | Geçti | sağ: yüksek | 180 | 0 | 4 | 1,00 | 0,98 | 0,05 | 0,09 | 0,30 | 0,06 | 0 |
| narrow_passage | Geçti | sağ / ön / sol: orta | 421 | 78 | 51 | 0,84 | 0,89 | 0,23 | 1,28 | 1,26 | 0,06 | 17 |
| multiple_objects | Geçti | sağ: orta, sol: orta | 579 | 0 | 24 | 1,00 | 0,96 | 0,09 | 0,40 | 3,48 | 3,60 | 0 |
| static_false_risk | Geçti | (uyarı yok — beklenen) | 303 | 0 | 13 | 1,00 | 0,96 | 0,10 | 0,40 | – | – | 1 |
| sensor_disconnect | Geçti (arıza bildirildi) | sağ: orta | 61 | 0 | 73 | 1,00 | 0,46 | 0,09 | 0,27 | 3,54 | 3,42 | 0 |
| radar_noise | Geçti | sol: yüksek | 156 | 0 | 6 | 1,00 | 0,96 | 0,36 | 0,84 | 3,78 | 4,32 | 0 |
| low_light | Geçti | sağ: orta | 130 | 0 | 4 | 1,00 | 0,97 | 0,17 | 0,49 | 3,42 | 3,42 | 0 |
| rain_fog | Geçti | sol: yüksek | 156 | 0 | 6 | 1,00 | 0,96 | 0,19 | 0,65 | 4,20 | 4,32 | 0 |
| camera_blocked | Geçti (arıza bildirildi) | sağ: orta | 130 | 0 | 4 | 1,00 | 0,97 | 0,21 | 0,54 | 2,94 | 3,42 | 0 |
| gps_outage | Geçti | sol: yüksek | 156 | 0 | 6 | 1,00 | 0,96 | 0,14 | 0,63 | 4,26 | 4,32 | 0 |
| high_relative_speed | Geçti | sol: yüksek | 55 | 16 | 5 | 0,77 | 0,92 | 0,24 | 0,35 | 1,80 | 1,98 | 0 |
| profile_change | Geçti | sağ: orta | 195 | 0 | 5 | 1,00 | 0,97 | 0,02 | 0,11 | 0,36 | 0,06 | 0 |
| tractor_trailer | Geçti | sağ: kritik | 121 | 0 | 113 | 1,00 | 0,52 | 0,10 | 0,37 | 0,24 | 0,06 | 1 |
| custom_template | Beklenti tanımlı değil | sol: orta, sağ: orta | 164 | 73 | 12 | 0,69 | 0,93 | 0,18 | 0,88 | 0,36 | 0,06 | 1 |

## Kamera ve nesne algılama — elle doğrulama (emülatör)

Otomatik testler kamerayı ve modeli sahte kaynakla sınar (geometri, model çıktısı çözümleme, YUV→RGB dönüşümü, izin reddi, modlar). Gerçek model ayrıca emülatörde elle denendi:

| Denetim | Sonuç |
|---|---|
| Kamera izni | Oturum başlatılınca soruldu (uygulama açılışında değil) |
| Önizleme ve kare akışı (emülatörün yapay kamerası) | Çalıştı; sahnede araç/yaya olmadığı için algılama listesi boştu |
| Çıkarım hızı (x86 emülatör, hata ayıklama derlemesi) | ≈ 0,8 kare/s, kare başına ≈ 1,0–1,4 s. **Gerçek cihaz hızı değildir.** |
| Model + çözümleme, gerçek bir sokak fotoğrafıyla (geçici sınama girişi; depoda yok) | Otobüs %76, yayalar %77 / %69 / %52; kutular fotoğraftaki konumlarla uyumlu |
| Görüntü dönüşü (0°, 90°, 180°, 270° sensör yönü benzetimi) | Dört açıda da aynı nesneler ve kutular |
| Emülatörün "sanal sahne" kamerası | Bu makinede kare üretmedi; kullanılamadı |

Bu tek fotoğraflık bir çalışırlık denetimidir. Algılama doğruluğu, yanlış alarm ve kaçırma oranı **ölçülmemiştir**.

## Sonuçların yorumu

- **static_false_risk:** yol kenarındaki sabit nesneler için hiç tehlike uyarısı üretilmedi; yanlış alarm denetimi geçti.
- **parking_obstacle:** uyarı, gerçek duruma göre yaklaşık 1,7 s geç geldi. Otomobil varsayılan yerleşiminde tam arkayı gören radar yok; engel ancak arka ultrasoniklerin menziline (≤ 4,5 m) girince algılanıyor.
- **narrow_passage, custom_template, high_relative_speed:** yanlış takip sayısı yüksek. Uzun nesneler ve yön bilgisi olmayan ultrasonik ölçümler parçalı takip üretiyor (bkz. `KNOWN_ISSUES.md`).
- **tractor_trailer, sensor_disconnect:** duyarlılık düşük. İlkinde treyler hedefi büyük ölçüde örtüyor; ikincisinde sensör senaryo gereği devre dışı kalıyor ve sistem arızayı bildiriyor.
- "Geçti" yalnızca senaryonun beklentisinin (uyarı verildi / verilmedi, doğru taraf, arıza bildirimi) karşılandığını gösterir; algılama kalitesi için sayısal sütunlara bakılmalıdır.

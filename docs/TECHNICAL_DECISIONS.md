# Teknik Kararlar

Her karar: ne seçildi, neden, hangi seçenek bırakıldı.

| # | Karar | Gerekçe | Bırakılan seçenek |
|---|---|---|---|
| 1 | Durum yönetimi: `flutter_riverpod` 3.3.2, `Notifier` API | Kod üretimi gerektirmez, testte sağlayıcı değiştirmek kolay | Bloc, Provider |
| 2 | Veri tabanı: `sqflite` 2.4.2; testlerde `sqflite_common_ffi` | Kod üretimi ve ek derleme adımı yok; Windows'ta `flutter test` altında çalışıyor | Drift (build_runner gerektirir) |
| 3 | Kayıtlar JSON sütununda, süzülen alanlar ayrı sütunda | Model değişince şema göçü gerekmez; sorgulanan alanlar indeksli | Tam ilişkisel şema |
| 4 | Modeller elle yazılmış değişmez sınıflar (`toJson` / `fromJson`) | Bağımlılık ve üretilen kod yok | freezed, json_serializable |
| 5 | Kendi rastgele sayı üreteci (xorshift32, sensör başına akış) | `dart:math` `Random` sürümler arasında aynı diziyi garanti etmez; tekrar üretilebilirlik şart | `Random(seed)` |
| 6 | Sensör kaynakları çekme (pull) modeliyle: `poll(sessionTime)` | Simülasyon, oynatma ve gerçek sensör aynı döngüde, belirlenimci sırayla işlenir | Stream tabanlı itme modeli |
| 7 | Takip: odometri çerçevesinde sabit hızlı Kalman filtresi, açgözlü Mahalanobis eşleştirme | Telefon işlemcisinde hafif; birkaç on hedef için yeterli | JPDA, MHT |
| 8 | Ultrasonik ölçüm yalnızca mesafe günceller; açısı bilinmeyen takip ayrıca işaretlenir | Tek ultrasonik sensör yön vermez; yön uydurmak hayalet hedef üretiyordu | Sensör ekseninde nokta varsaymak |
| 9 | TTC yalnızca tahmini gövde kesişimi olduğunda hesaplanır | Yan şeritte paralel giden araç için sahte TTC üretmemek | Mesafe / yaklaşma hızı oranı |
| 10 | Hız anlamlılık sınaması (eksen başına 2σ) | Gürültülü yanal hız, sahte çarpışma rotası üretiyordu | Ham hız kestirimini kullanmak |
| 11 | Dil metinleri tek Python betiğinde, ARB üretilir | TR ve EN yan yana durur, yer tutucu uyumu denetlenir | ARB dosyalarını elle düzenlemek |
| 12 | Uyarı sesleri betikle sentezlenir (`tools/gen_sounds.py`) | Telif sorunu yok, depo küçük kalır | Hazır ses dosyaları |
| 13 | Yönlendirme: `go_router` 17, `StatefulShellRoute` | Sekme durumu korunur, alt sayfalar derin bağlantılı | Navigator 1.0 |
| 14 | minSdk 24, compileSdk 36, NDK 27 | `flutter_tts` ve diğer eklentilerin gereksinimi | Flutter varsayılanları (derleme başarısız) |
| 15 | `kotlin.incremental=false` | Proje D:, pub önbelleği C: sürücüsündeyken Kotlin artımlı önbellek kapanamıyor ve derleme düşüyor | Projeyi C:'ye taşımak |
| 16 | Veri tabanı açılamazsa bellek içi depolarla devam | Uygulama çökmek yerine kayıt tutmadan çalışır; hata ayarlar ekranında görünür | Açılışta hata ekranı |

| 17 | Telefon sensörleri: `sensors_plus` 7.1.1, `geolocator` 14.0.2 | Flutter 3.32 ile çözüldü ve derlendi; konum iznini `geolocator` kendisi istiyor | `permission_handler` (gereksiz bağımlılık, kaldırıldı) |
| 18 | Sapma hızı = jiroskop · düşey birim vektör | Telefonun montaj açısından bağımsız; kalibrasyon gerektirmez | Cihazın z eksenini düşey varsaymak |
| 19 | Hibrit modda gerçek sensörler sanal aracın hareket kestirimine karıştırılmaz | Masada duran telefon, hareket eden sanal araçla çelişir ve sahte takip hızı üretirdi; testle doğrulanır | Gerçek hareketi simülasyona sürmek |
| 20 | Telefon modunda profilin sanal sensörleri kullanılmaz | Araçta olmayan sensörü varmış gibi göstermemek | Sanal sensörleri "gerçek" modda açık bırakmak |

| 21 | Kamera: `camera` 0.11.0 | Flutter 3.32 ile çözülen en yeni sürüm (0.11.4 ve sonrası Flutter ≥ 3.35 ister) | Flutter'ı yükseltmek (kurulu aracı gereksiz yere değiştirmemek için yapılmadı) |
| 22 | Nesne algılama: `tflite_flutter` 0.12.1 + EfficientDet-Lite0 (COCO, 320×320, uint8, algılama son işlemi modelin içinde) | Saf Dart'tan çağrılır, model 4,4 MB, lisansı Apache-2.0; emülatörde çalıştığı doğrulandı | MediaPipe Tasks (resmî Flutter eklentisi yok); `google_mlkit_object_detection` (Flutter ≥ 3.44 ister, hazır modeli araç/yaya ayırmaz) |
| 23 | Çıkarım ayrı yalıtkanda (`IsolateInterpreter`), aynı anda tek kare, kare hızı sınırlı | Arayüz ve algılama döngüsü bloke olmaz; yavaş cihazda kareler atlanır, kuyruk birikmez | Ana yalıtkanda çıkarım |
| 24 | Kamera mesafesi: kutu yüksekliği + sınıfın tipik boyu (iğne deliği modeli), her zaman "tahmin" | Montaj açısı kalibrasyonu gerektirmez; kesilmiş kutuda tahmin verilmez | Zemin düzlemi yöntemi (kalibre edilmiş eğim ve yükseklik ister — Aşama 12 sonrası değerlendirilecek) |
| 25 | Kamera varsayılan kapalı; yalnızca telefon/hibrit modunda, oturum çalışırken açık | Gizlilik ve pil; izin kullanım anında istenir | Uygulama açılışında kamerayı başlatmak |
| 26 | Eklentilerin eklediği kullanılmayan izinler manifestten kaldırılır (ses kaydı, depolama, telefon durumu) | Uygulama yalnızca ihtiyaç duyduğu izinleri ister | Eklenti varsayılanlarını bırakmak |
| 27 | Oynatma, kaydedilmiş **sensör çerçevelerini** hatta yeniden verir (kaydedilmiş sonuçları değil) | Hattın tamamı yeniden çalışır; algoritma değişince aynı kayıt yeni sonuç verir; tekrarlanabilirlik testle doğrulanır | Yalnızca takip/risk çıktısını kaydedip göstermek |
| 28 | Oynatmada çerçeve, zaman damgası + sensör gecikmesi anında teslim edilir | Canlı koşudaki teslim zamanıyla aynıdır; aynı kayıt aynı risk çıktısını verir | Zaman damgası anında teslim (takip zamanlaması kayardı) |
| 29 | Oturum kaydı profilin anlık kopyasını ve sinyal/vites değişikliklerini taşır | Profil sonradan düzenlense veya silinse de kayıt aynı geometriyle oynatılır; risk motoru niyet bilgisini kayıttan alır | Yalnızca profil kimliğini saklamak |
| 30 | Oynatma bir ayar değil, oturum durumudur; oynatılan uyarılar geçmişe yazılmaz, yeni oturum kaydı açılmaz | Uygulama yeniden açıldığında oynatmada kalmaz; geçmiş ve istatistik yinelenen kayıtlarla kirlenmez | Oynatmayı kalıcı çalışma modu yapmak |
| 31 | Dışa aktarma: dosya uygulamanın geçici klasörüne yazılır, `share_plus` 12.0.2 ile sistem paylaşım sayfası açılır | Depolama izni gerekmez; nereye gideceğine kullanıcı karar verir; Flutter 3.32 ile çözüldü ve derlendi | Doğrudan İndirilenler klasörüne yazmak (izin / sürüm farkları) |
| 32 | CSV: UTF-8 (BOM'lu), nokta ondalık ayırıcı, SI birimleri, bilinmeyen değer boş hücre | Tablo programlarında Türkçe karakter bozulmaz; "bilinmiyor" ile 0 karışmaz | Yerel biçim (virgül ondalık) |
| 33 | Test merkezi senaryoları ayrı yalıtkanda (`Isolate.run`) koşar; koşucu bir sağlayıcı arkasındadır | Arayüz donmaz; testlerde aynı koşucu satır içi çalıştırılır; yalıtkan ile satır içi koşunun aynı ölçümleri verdiği testle doğrulanır | Ana yalıtkanda koşmak |
| 34 | Uygulama içi testler ayarlardaki güncel risk eşikleriyle koşulur | Eşik değişikliğinin etkisi senaryolarla görülebilir; komut satırı koşucusu (`tools/run_scenarios.dart`) varsayılan eşiklerle kalır ve CI ölçütüdür | Her zaman varsayılan eşikler |
| 35 | İstatistik özeti her senaryo + araç çifti için yalnızca en yeni koşuyu sayar; kesinlik/duyarlılık toplam sayımlardan, hata ve gecikme senaryo ortalamalarından hesaplanır | Aynı senaryoyu yeniden koşmak toplamları şişirmez; ölçülmeyen değer ortalamaya 0 olarak girmez | Bütün koşuları toplamak |
| 36 | Gerçek veri için doğruluk ölçütü hesaplanmaz; yalnızca kayıt sayımı gösterilir | Doğrulanmış referans (gerçek durum) verisi yok; uydurma başarı oranı göstermemek | Sentetik sonuçları gerçek veri için de göstermek |
| 37 | Olay günlüğü dile bağlı olmayan kısa teknik iletiler tutar (`anahtar=değer`); yalnızca durum geçişleri yazılır | Tanılama içindir; arıza süren her döngüde satır yazılmaz | Yerelleştirilmiş günlük metni |
| 38 | Sensör yerleşimi yalnızca kullanıcı profilinde düzenlenir; elle düzenleme `autoSensors` işaretini kapatır | Hazır örnek profiller değişmez kalır; ölçü değişikliği elle yapılmış yerleşimi ezmez | Hazır profili yerinde düzenlemek |
| 39 | Bölge kapsaması yalnızca geometrik hesaplanır (konum, yön, görüş açısı, menzil; 0,25 m ızgara) | Hızlı ve belirlenimci; gövde örtmesi ve algılama başarımı için senaryo testi kullanılır. Arayüzde sınırı yazılıdır | Işın izleme ile örtme hesabı |
| 40 | Montaj kalibrasyonu cihaz eksenlerinde iki birim vektör saklar: "yukarı" (dururken) ve "ileri" (düz hızlanmada) | Açı sözleşmesi belirsizliği yoktur; araç ivmesi iki iç çarpımla bulunur. Dururken ileri yön ölçülemediği için ayrı adımdır | Euler açıları (sapma dururken ölçülemez) |
| 41 | Kalibrasyon ölçümü koşulları sağlamazsa (az örnek, hareket, yer çekimi aralık dışı, zayıf ivme) sonuç kaydedilmez | Hatalı kalibrasyon, kalibrasyonsuzluktan kötüdür; neden kullanıcıya bildirilir | En iyi tahmini yine de kaydetmek |
| 42 | Yeniden durağan kalibrasyon eski ileri yönü siler | Telefon tutucuda oynamış olabilir; eski yön yeni eğimle tutarlı olmayabilir | İleri yönü korumak |
| 43 | Kullanıcının girdiği kamera konumu "tahmini" sayılır; girilmediyse varsayım kullanılır ve VARSAYIM etiketiyle gösterilir | Bir ölçüm yordamıyla doğrulanmamıştır | "Kalibre" olarak işaretlemek |
| 44 | Boyuna / yanal ivme yalnızca gösterilir; hareket kestirimine girmez | `EgoEstimator` sapma hızı ve GPS hızını kullanır; kalibrasyon yordamı araçta doğrulanmadan kestirime bağlanmaz | İvmeyi hız kestiriminde kullanmak |
| 45 | Montaj rehberi önerileri otomatik yerleşimden (`VehicleDefaults.sensors`) türetilir | Tek doğruluk kaynağı: rehber, simülasyon ve senaryo testleri aynı yerleşimi kullanır; profil ölçüsü değişince öneri de değişir | Ayrı, elle yazılmış montaj tabloları |
| 46 | Rehber ürün, marka veya araç modeli adı vermez; her ekranda ÖRNEK etiketi ve uyarı vardır | Doğrulanmamış montaj talimatı gibi sunmamak | Belirli ürünler için ölçü vermek |
| 47 | Harici donanım protokolü metin satırı + JSON + XOR sağlama toplamıdır (`$GT1,<tür>,<JSON>*HH`) | Seri monitörde okunur, ESP32'de kolay üretilir, ölçüm JSON'u mevcut veri sözleşmesiyle aynıdır | İkili çerçeve + CRC (daha verimli; gerçek donanım ihtiyacı görülünce değerlendirilir) |
| 48 | Taşıma katmanı (`HardwareTransport`) yalnızca satır taşır; çözme alan katmanındadır | Protokol BLE / Wi-Fi / USB'den bağımsız test edilir; yeni taşıma yalnızca satır okumayı uygular | Her taşıma için ayrı çözücü |
| 49 | Sensör konumu karttan gelmez; araç profilindeki yerleşim kullanılır | Tek doğruluk kaynağı; kart yazılımı araç geometrisini bilmek zorunda kalmaz | El sıkışmada konum bildirmek |
| 50 | Düğüm veri kaynağını bildiremez; alıcı taşımaya göre yazar (sahte düğüm → `simulated`) | Sahte verinin gerçek donanım verisi gibi görünmesi engellenir | Satırda `source` alanı |
| 51 | El sıkışmasız çerçeve, bilinmeyen tür / durum ve sıra dışı satır reddedilir; varsayılana çevrilmez | "Bilinmeyen değer uydurulmaz" kuralı; hatalı veri sessizce hatta girmez | Hoşgörülü çözme |
| 52 | Sahte düğüm simülasyon sağlayıcısını sarar (ayrı veri üretmez) | Protokol uçtan uca, hatasız hatta simülasyonla birebir aynı çerçeveleri vermelidir — testle doğrulanır | Rastgele örnek veri üreten ayrı kaynak |

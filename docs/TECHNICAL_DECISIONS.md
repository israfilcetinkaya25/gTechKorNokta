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

## Sonraki aşamalar için adaylar (henüz doğrulanmadı)

- Nesne algılama: `tflite_flutter` + EfficientDet-Lite0 veya MediaPipe Tasks. Paket sürümü ve Flutter 3.32 uyumu Aşama 08'de doğrulanacak.

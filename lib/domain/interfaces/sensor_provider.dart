import '../models/enums.dart';
import '../models/measurements.dart';
import '../models/sensor.dart';

/// Bütün veri kaynaklarının (telefon, simülasyon, kayıt oynatma, harici
/// donanım) uyguladığı ortak sözleşme.
///
/// Kaynaklar verilerini [SensorFrame] olarak üretir; üst katmanlar verinin
/// fiziksel mi sanal mı olduğunu yalnızca [DataSource] alanından bilir ve
/// aynı işlem hattını kullanır. Böylece gerçek sensör eklendiğinde uygulama
/// yeniden yazılmaz.
abstract interface class SensorProvider {
  /// Kaynağın kimliği (birden fazla harici kaynak olabilir).
  String get id;

  DataSource get source;

  /// Bu kaynağın sunduğu sensörlerin yapılandırmaları.
  List<SensorConfiguration> get sensors;

  bool get isRunning;

  /// Çalışma anında donanım yeterliliklerini sorgular. Bulunmayan sensörler
  /// `available: false` olarak bildirilir; yerlerine sahte veri üretilmez.
  Future<List<SensorCapability>> capabilities();

  Future<void> start();

  Future<void> stop();

  /// [sessionTime] anına kadar hazır olan çerçeveleri verir ve kuyruğu
  /// boşaltır. Hiç çerçeve dönmemesi "veri yok" demektir; "hedef yok"
  /// durumu boş ölçüm listeli bir çerçeveyle bildirilir.
  List<SensorFrame> poll(double sessionTime);

  /// Kaynağın kendi bildirdiği hata (bağlantı koptu vb.); yoksa null.
  String? get lastError;
}

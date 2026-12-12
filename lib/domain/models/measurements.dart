import 'enums.dart';

/// Ortak sensör veri sözleşmesi (şema sürümü 1).
///
/// Fiziksel, sanal, kayıttan oynatılan ve harici bütün sensörler ölçümlerini
/// bu sınıflarla iletir. Birimler SI'dır: metre, m/s, radyan, saniye.
/// Bilinmeyen alanlar null bırakılır; hiçbir zaman uydurma değerle
/// doldurulmaz. Kutupsal ölçümler sensör çerçevesindedir (sensör ekseni 0
/// radyan, saat yönünün tersi pozitif).
sealed class SensorMeasurement {
  const SensorMeasurement({this.valid = true, this.error});

  /// Ölçüm kullanılabilir mi. Geçersiz ölçümler füzyona alınmaz.
  final bool valid;
  final String? error;

  String get kind;

  Map<String, dynamic> toJson();

  static SensorMeasurement fromJson(Map<String, dynamic> j) {
    double? d(String k) => (j[k] as num?)?.toDouble();
    final valid = j['valid'] as bool? ?? true;
    final error = j['error'] as String?;
    switch (j['kind']) {
      case 'radar':
        return RadarDetection(
          range: d('range')!,
          azimuth: d('azimuth')!,
          radialVelocity: d('radialVelocity'),
          rangeStd: d('rangeStd') ?? 0.3,
          azimuthStd: d('azimuthStd') ?? 0.02,
          velocityStd: d('velocityStd'),
          valid: valid,
          error: error,
        );
      case 'lidar':
        return LidarDetection(
          angleMin: d('angleMin')!,
          angleStep: d('angleStep')!,
          ranges: (j['ranges'] as List<dynamic>)
              .map((e) => (e as num?)?.toDouble())
              .toList(growable: false),
          rangeStd: d('rangeStd') ?? 0.03,
          valid: valid,
          error: error,
        );
      case 'ultrasonic':
        return UltrasonicMeasurement(
          range: d('range'),
          rangeStd: d('rangeStd') ?? 0.02,
          valid: valid,
          error: error,
        );
      case 'camera':
        final b = j['bbox'] as List<dynamic>?;
        return CameraDetection(
          objectClass: enumByName(
            ObjectClass.values,
            j['objectClass'],
            ObjectClass.unknown,
          ),
          confidence: d('confidence') ?? 0,
          rawLabel: j['rawLabel'] as String?,
          bbox: b == null
              ? null
              : NormalizedBox(
                  (b[0] as num).toDouble(),
                  (b[1] as num).toDouble(),
                  (b[2] as num).toDouble(),
                  (b[3] as num).toDouble(),
                ),
          azimuth: d('azimuth'),
          azimuthStd: d('azimuthStd'),
          estimatedRange: d('estimatedRange'),
          valid: valid,
          error: error,
        );
      case 'imu':
        return ImuMeasurement(
          accelX: d('accelX'),
          accelY: d('accelY'),
          accelZ: d('accelZ'),
          gyroX: d('gyroX'),
          gyroY: d('gyroY'),
          gyroZ: d('gyroZ'),
          yawRate: d('yawRate'),
          valid: valid,
          error: error,
        );
      case 'gps':
        return GpsMeasurement(
          latitude: d('latitude'),
          longitude: d('longitude'),
          localX: d('localX'),
          localY: d('localY'),
          accuracy: d('accuracy'),
          speed: d('speed'),
          heading: d('heading'),
          valid: valid,
          error: error,
        );
      case 'scalar':
        return ScalarMeasurement(
          value: d('value'),
          unit: j['unit'] as String? ?? '',
          std: d('std'),
          valid: valid,
          error: error,
        );
      default:
        throw FormatException('Bilinmeyen ölçüm türü: ${j['kind']}');
    }
  }
}

/// Radar hedefi: mesafe, açı ve (varsa) bağıl radyal hız.
class RadarDetection extends SensorMeasurement {
  const RadarDetection({
    required this.range,
    required this.azimuth,
    this.radialVelocity,
    this.rangeStd = 0.3,
    this.azimuthStd = 0.02,
    this.velocityStd,
    super.valid,
    super.error,
  });

  final double range;
  final double azimuth;

  /// Bağıl radyal hız (m/s); uzaklaşan hedef pozitif. Ölçülmediyse null.
  final double? radialVelocity;
  final double rangeStd;
  final double azimuthStd;
  final double? velocityStd;

  @override
  String get kind => 'radar';

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind,
    'range': range,
    'azimuth': azimuth,
    'radialVelocity': radialVelocity,
    'rangeStd': rangeStd,
    'azimuthStd': azimuthStd,
    'velocityStd': velocityStd,
    'valid': valid,
    if (error != null) 'error': error,
  };
}

/// Tek LiDAR taraması. `ranges[i]`, `angleMin + i * angleStep` açısındaki
/// ışının mesafesidir; dönüş alınamayan ışınlar null'dır.
class LidarDetection extends SensorMeasurement {
  const LidarDetection({
    required this.angleMin,
    required this.angleStep,
    required this.ranges,
    this.rangeStd = 0.03,
    super.valid,
    super.error,
  });

  final double angleMin;
  final double angleStep;
  final List<double?> ranges;
  final double rangeStd;

  @override
  String get kind => 'lidar';

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind,
    'angleMin': angleMin,
    'angleStep': angleStep,
    'ranges': ranges,
    'rangeStd': rangeStd,
    'valid': valid,
    if (error != null) 'error': error,
  };
}

/// Ultrasonik/ToF yakın mesafe ölçümü. Yankı yoksa [range] null'dır; bu
/// "ölçüm alındı, menzilde engel yok" anlamına gelir.
class UltrasonicMeasurement extends SensorMeasurement {
  const UltrasonicMeasurement({
    required this.range,
    this.rangeStd = 0.02,
    super.valid,
    super.error,
  });

  final double? range;
  final double rangeStd;

  @override
  String get kind => 'ultrasonic';

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind,
    'range': range,
    'rangeStd': rangeStd,
    'valid': valid,
    if (error != null) 'error': error,
  };
}

/// Görüntü üzerinde 0–1 aralığına ölçeklenmiş sınırlayıcı kutu.
class NormalizedBox {
  const NormalizedBox(this.left, this.top, this.right, this.bottom);

  final double left;
  final double top;
  final double right;
  final double bottom;

  double get width => right - left;
  double get height => bottom - top;
  double get centerX => (left + right) / 2;
  double get centerY => (top + bottom) / 2;

  /// İki kutunun kesişim/birleşim oranı (IoU).
  double iou(NormalizedBox o) {
    final l = left > o.left ? left : o.left;
    final t = top > o.top ? top : o.top;
    final r = right < o.right ? right : o.right;
    final b = bottom < o.bottom ? bottom : o.bottom;
    if (r <= l || b <= t) return 0;
    final inter = (r - l) * (b - t);
    final union = width * height + o.width * o.height - inter;
    return union <= 0 ? 0 : inter / union;
  }

  List<double> toJson() => [left, top, right, bottom];
}

/// Kamera nesne algılaması. Kamera sınıf ve yön bilgisi verir; mesafe
/// ölçmez. [estimatedRange] yalnızca monoküler tahmindir ve hiçbir yerde
/// ölçüm olarak sunulmaz.
class CameraDetection extends SensorMeasurement {
  const CameraDetection({
    required this.objectClass,
    required this.confidence,
    this.rawLabel,
    this.bbox,
    this.azimuth,
    this.azimuthStd,
    this.estimatedRange,
    super.valid,
    super.error,
  });

  final ObjectClass objectClass;
  final double confidence;

  /// Modelin ürettiği özgün etiket.
  final String? rawLabel;
  final NormalizedBox? bbox;

  /// Sensör eksenine göre yön (radyan); kamera kalibrasyonu yoksa null.
  final double? azimuth;
  final double? azimuthStd;

  /// Monoküler mesafe TAHMİNİ (m). Ölçüm değildir.
  final double? estimatedRange;

  @override
  String get kind => 'camera';

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind,
    'objectClass': objectClass.name,
    'confidence': confidence,
    'rawLabel': rawLabel,
    'bbox': bbox?.toJson(),
    'azimuth': azimuth,
    'azimuthStd': azimuthStd,
    'estimatedRange': estimatedRange,
    'valid': valid,
    if (error != null) 'error': error,
  };
}

/// Ataletsel ölçüm. Eksenler cihaz/sensör çerçevesindedir. [yawRate] araç
/// düşey ekseni etrafındaki dönüş hızıdır (kalibrasyon sonrası).
class ImuMeasurement extends SensorMeasurement {
  const ImuMeasurement({
    this.accelX,
    this.accelY,
    this.accelZ,
    this.gyroX,
    this.gyroY,
    this.gyroZ,
    this.yawRate,
    super.valid,
    super.error,
  });

  final double? accelX;
  final double? accelY;
  final double? accelZ;
  final double? gyroX;
  final double? gyroY;
  final double? gyroZ;
  final double? yawRate;

  @override
  String get kind => 'imu';

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind,
    'accelX': accelX,
    'accelY': accelY,
    'accelZ': accelZ,
    'gyroX': gyroX,
    'gyroY': gyroY,
    'gyroZ': gyroZ,
    'yawRate': yawRate,
    'valid': valid,
    if (error != null) 'error': error,
  };
}

/// Konum ölçümü. Simülasyonda yerel düzlem koordinatı ([localX], [localY]),
/// fiziksel GNSS'te enlem/boylam doludur.
class GpsMeasurement extends SensorMeasurement {
  const GpsMeasurement({
    this.latitude,
    this.longitude,
    this.localX,
    this.localY,
    this.accuracy,
    this.speed,
    this.heading,
    super.valid,
    super.error,
  });

  final double? latitude;
  final double? longitude;
  final double? localX;
  final double? localY;

  /// Yatay konum belirsizliği (m).
  final double? accuracy;

  /// Yer hızı (m/s).
  final double? speed;

  /// Hareket yönü (radyan).
  final double? heading;

  @override
  String get kind => 'gps';

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind,
    'latitude': latitude,
    'longitude': longitude,
    'localX': localX,
    'localY': localY,
    'accuracy': accuracy,
    'speed': speed,
    'heading': heading,
    'valid': valid,
    if (error != null) 'error': error,
  };
}

/// Tek değerli ölçüm (tekerlek hızı, direksiyon açısı, mafsal açısı, ışık,
/// sıcaklık vb.). [unit] SI birimini açıkça belirtir.
class ScalarMeasurement extends SensorMeasurement {
  const ScalarMeasurement({
    required this.value,
    required this.unit,
    this.std,
    super.valid,
    super.error,
  });

  final double? value;
  final String unit;
  final double? std;

  @override
  String get kind => 'scalar';

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind,
    'value': value,
    'unit': unit,
    'std': std,
    'valid': valid,
    if (error != null) 'error': error,
  };
}

/// Bir sensörün tek ölçüm anına ait veri paketi.
///
/// Boş [measurements] listesi "sensör çalıştı, hedef görmedi" demektir.
/// Hiç çerçeve gelmemesi ise veri yokluğudur ve sensör sağlık izleyicisi
/// tarafından ayrıca algılanır; ikisi aynı durum sayılmaz.
class SensorFrame {
  const SensorFrame({
    required this.sensorId,
    required this.sensorType,
    required this.source,
    required this.timestamp,
    required this.seq,
    required this.measurements,
    this.status = FrameStatus.ok,
    this.originalSource,
  });

  factory SensorFrame.fromJson(Map<String, dynamic> j) => SensorFrame(
    sensorId: j['sensorId'] as String,
    sensorType: enumByName(
      SensorType.values,
      j['sensorType'],
      SensorType.radar,
    ),
    source: enumByName(DataSource.values, j['source'], DataSource.simulated),
    timestamp: (j['timestamp'] as num).toDouble(),
    seq: (j['seq'] as num).toInt(),
    status: enumByName(FrameStatus.values, j['status'], FrameStatus.ok),
    originalSource: j['originalSource'] == null
        ? null
        : enumByName(
            DataSource.values,
            j['originalSource'],
            DataSource.simulated,
          ),
    measurements: (j['measurements'] as List<dynamic>)
        .map((e) => SensorMeasurement.fromJson(e as Map<String, dynamic>))
        .toList(growable: false),
  );

  static const int schemaVersion = 1;

  final String sensorId;
  final SensorType sensorType;
  final DataSource source;

  /// Ölçümün alındığı an (oturum başlangıcından itibaren saniye). Gecikmeli
  /// sensörlerde sisteme ulaşma anından küçüktür.
  final double timestamp;

  /// Sensör başına artan sıra numarası; kayıp çerçeveler bununla bulunur.
  final int seq;
  final List<SensorMeasurement> measurements;
  final FrameStatus status;

  /// Kayıt oynatmada verinin özgün kaynağı.
  final DataSource? originalSource;

  /// Fiziksel dünyadan gelmeyen veri mi.
  bool get isSynthetic => (originalSource ?? source).isSynthetic;

  SensorFrame asReplay() => SensorFrame(
    sensorId: sensorId,
    sensorType: sensorType,
    source: DataSource.replay,
    timestamp: timestamp,
    seq: seq,
    measurements: measurements,
    status: status,
    originalSource: originalSource ?? source,
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'sensorId': sensorId,
    'sensorType': sensorType.name,
    'source': source.name,
    if (originalSource != null) 'originalSource': originalSource!.name,
    'timestamp': timestamp,
    'seq': seq,
    'status': status.name,
    'units': 'SI',
    'frame': 'sensor',
    'measurements': measurements.map((m) => m.toJson()).toList(),
  };
}

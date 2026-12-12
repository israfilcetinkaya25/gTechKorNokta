import '../../core/geometry/polygon.dart';
import '../../core/math/vec2.dart';
import 'enums.dart';

/// Sensörün araç üzerindeki montaj pozu (araç çerçevesinde; metre, radyan).
class SensorPose {
  const SensorPose({
    required this.x,
    required this.y,
    this.z = 0.6,
    this.yaw = 0,
    this.pitch = 0,
  });

  factory SensorPose.fromJson(Map<String, dynamic> json) => SensorPose(
    x: (json['x'] as num).toDouble(),
    y: (json['y'] as num).toDouble(),
    z: (json['z'] as num?)?.toDouble() ?? 0.6,
    yaw: (json['yaw'] as num?)?.toDouble() ?? 0,
    pitch: (json['pitch'] as num?)?.toDouble() ?? 0,
  );

  final double x;
  final double y;
  final double z;

  /// Sensör ekseninin araç +X eksenine göre açısı (saat yönünün tersi +).
  final double yaw;
  final double pitch;

  Vec2 get position => Vec2(x, y);

  /// Sensör çerçevesindeki kutupsal ölçümü araç çerçevesine taşır.
  Vec2 polarToVehicle(double range, double azimuth) =>
      position + Vec2.polar(range, yaw + azimuth);

  SensorPose copyWith({
    double? x,
    double? y,
    double? z,
    double? yaw,
    double? pitch,
  }) => SensorPose(
    x: x ?? this.x,
    y: y ?? this.y,
    z: z ?? this.z,
    yaw: yaw ?? this.yaw,
    pitch: pitch ?? this.pitch,
  );

  Map<String, dynamic> toJson() => {
    'x': x,
    'y': y,
    'z': z,
    'yaw': yaw,
    'pitch': pitch,
  };
}

/// Tek bir sensörün yapılandırması. Fiziksel, sanal ve harici sensörler aynı
/// yapıyı kullanır.
class SensorConfiguration {
  const SensorConfiguration({
    required this.id,
    required this.name,
    required this.type,
    required this.pose,
    this.source = DataSource.simulated,
    this.enabled = true,
    this.fov = 0,
    this.minRange = 0,
    this.maxRange = 0,
    this.rateHz = 10,
    this.latency = 0,
    this.rangeNoiseStd = 0,
    this.angleNoiseStd = 0,
    this.velocityNoiseStd = 0,
    this.missProbability = 0,
    this.falseAlarmRate = 0,
    this.beamCount = 0,
    this.calibration = CalibrationStatus.notCalibrated,
  });

  factory SensorConfiguration.fromJson(Map<String, dynamic> json) {
    double d(String k) => (json[k] as num?)?.toDouble() ?? 0;
    return SensorConfiguration(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      type: enumByName(SensorType.values, json['type'], SensorType.radar),
      source: enumByName(
        DataSource.values,
        json['source'],
        DataSource.simulated,
      ),
      pose: SensorPose.fromJson(json['pose'] as Map<String, dynamic>),
      enabled: json['enabled'] as bool? ?? true,
      fov: d('fov'),
      minRange: d('minRange'),
      maxRange: d('maxRange'),
      rateHz: (json['rateHz'] as num?)?.toDouble() ?? 10,
      latency: d('latency'),
      rangeNoiseStd: d('rangeNoiseStd'),
      angleNoiseStd: d('angleNoiseStd'),
      velocityNoiseStd: d('velocityNoiseStd'),
      missProbability: d('missProbability'),
      falseAlarmRate: d('falseAlarmRate'),
      beamCount: (json['beamCount'] as num?)?.toInt() ?? 0,
      calibration: enumByName(
        CalibrationStatus.values,
        json['calibration'],
        CalibrationStatus.notCalibrated,
      ),
    );
  }

  final String id;
  final String name;
  final SensorType type;
  final DataSource source;
  final SensorPose pose;
  final bool enabled;

  /// Yatay görüş açısı (radyan).
  final double fov;
  final double minRange;
  final double maxRange;

  /// Ölçüm sıklığı (Hz).
  final double rateHz;

  /// Ölçümün alınması ile sisteme ulaşması arasındaki gecikme (s).
  final double latency;

  /// Mesafe ölçüm gürültüsü (1 sigma, m). GPS için konum gürültüsüdür.
  final double rangeNoiseStd;

  /// Açı ölçüm gürültüsü (1 sigma, radyan). IMU için açısal hız gürültüsü
  /// (rad/s) olarak kullanılır.
  final double angleNoiseStd;

  /// Hız ölçüm gürültüsü (1 sigma, m/s). IMU için ivme gürültüsü (m/s²).
  final double velocityNoiseStd;

  /// Var olan bir hedefin tek ölçümde kaçırılma olasılığı (0–1).
  final double missProbability;

  /// Tarama başına beklenen yanlış hedef sayısı.
  final double falseAlarmRate;

  /// LiDAR ışın sayısı.
  final int beamCount;
  final CalibrationStatus calibration;

  /// İki ölçüm arasındaki nominal süre (s).
  double get period => rateHz > 0 ? 1 / rateHz : double.infinity;

  /// Çevredeki nesneleri algılayan (kapsama alanı olan) bir sensör mü.
  bool get isPerception =>
      type == SensorType.radar ||
      type == SensorType.lidar ||
      type == SensorType.ultrasonic ||
      type == SensorType.tof ||
      type == SensorType.camera;

  /// Kapsama alanı çokgeni (araç çerçevesinde). Kapsaması olmayan sensörler
  /// için boş liste döner.
  List<Vec2> coveragePolygon({int segments = 16}) {
    if (!isPerception || fov <= 0 || maxRange <= 0) return const [];
    return Geometry.sector(
      pose.position,
      pose.yaw,
      fov,
      minRange,
      maxRange,
      segments: segments,
    );
  }

  /// Araç çerçevesindeki nokta bu sensörün kapsama alanında mı.
  bool covers(Vec2 pointVehicle) {
    if (!isPerception || fov <= 0 || maxRange <= 0) return false;
    final rel = pointVehicle - pose.position;
    final r = rel.length;
    if (r < minRange || r > maxRange) return false;
    return angleDiff(rel.angle, pose.yaw).abs() <= fov / 2;
  }

  SensorConfiguration copyWith({
    String? id,
    String? name,
    SensorType? type,
    DataSource? source,
    SensorPose? pose,
    bool? enabled,
    double? fov,
    double? minRange,
    double? maxRange,
    double? rateHz,
    double? latency,
    double? rangeNoiseStd,
    double? angleNoiseStd,
    double? velocityNoiseStd,
    double? missProbability,
    double? falseAlarmRate,
    int? beamCount,
    CalibrationStatus? calibration,
  }) => SensorConfiguration(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    source: source ?? this.source,
    pose: pose ?? this.pose,
    enabled: enabled ?? this.enabled,
    fov: fov ?? this.fov,
    minRange: minRange ?? this.minRange,
    maxRange: maxRange ?? this.maxRange,
    rateHz: rateHz ?? this.rateHz,
    latency: latency ?? this.latency,
    rangeNoiseStd: rangeNoiseStd ?? this.rangeNoiseStd,
    angleNoiseStd: angleNoiseStd ?? this.angleNoiseStd,
    velocityNoiseStd: velocityNoiseStd ?? this.velocityNoiseStd,
    missProbability: missProbability ?? this.missProbability,
    falseAlarmRate: falseAlarmRate ?? this.falseAlarmRate,
    beamCount: beamCount ?? this.beamCount,
    calibration: calibration ?? this.calibration,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'source': source.name,
    'pose': pose.toJson(),
    'enabled': enabled,
    'fov': fov,
    'minRange': minRange,
    'maxRange': maxRange,
    'rateHz': rateHz,
    'latency': latency,
    'rangeNoiseStd': rangeNoiseStd,
    'angleNoiseStd': angleNoiseStd,
    'velocityNoiseStd': velocityNoiseStd,
    'missProbability': missProbability,
    'falseAlarmRate': falseAlarmRate,
    'beamCount': beamCount,
    'calibration': calibration.name,
  };
}

/// Bir veri kaynağının sunabildiği sensör yeteneği (çalışma anında
/// sorgulanır).
class SensorCapability {
  const SensorCapability({
    required this.type,
    required this.available,
    this.detail = '',
  });

  final SensorType type;
  final bool available;

  /// Kullanılamıyorsa nedeni (izin yok, donanım yok vb.).
  final String detail;
}

/// Bir sensörün çalışma anındaki sağlık durumu.
class SensorStatus {
  const SensorStatus({
    required this.sensorId,
    required this.type,
    required this.source,
    required this.state,
    this.lastFrameTime,
    this.framesReceived = 0,
    this.framesExpected = 0,
    this.frameStatus = FrameStatus.ok,
    this.message = '',
  });

  final String sensorId;
  final SensorType type;
  final DataSource source;
  final SensorConnectionState state;

  /// Son verinin alındığı zaman (oturum saniyesi); hiç veri gelmediyse null.
  final double? lastFrameTime;
  final int framesReceived;

  /// Nominal sıklığa göre beklenen çerçeve sayısı (kayıp oranı için).
  final int framesExpected;
  final FrameStatus frameStatus;
  final String message;

  bool get isHealthy =>
      state == SensorConnectionState.active && frameStatus == FrameStatus.ok;

  /// Veri kayıp oranı (0–1); beklenen çerçeve yoksa null.
  double? get lossRatio {
    if (framesExpected <= 0) return null;
    final r = 1 - framesReceived / framesExpected;
    return r < 0 ? 0 : (r > 1 ? 1 : r);
  }
}

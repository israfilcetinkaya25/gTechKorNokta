import 'dart:math' as math;

import '../../core/geometry/polygon.dart';
import '../../core/geometry/pose2.dart';
import '../../core/math/vec2.dart';
import 'enums.dart';
import 'sensor.dart';

/// Treyler (yarı römork) geometrisi. Treyler çerçevesinin orijini kingpin
/// (mafsal) noktasıdır; +X treylerin ön tarafını gösterir.
class TrailerGeometry {
  const TrailerGeometry({
    required this.length,
    required this.width,
    required this.hitchX,
    required this.kingpinToAxle,
    required this.frontOverhang,
  });

  factory TrailerGeometry.fromJson(Map<String, dynamic> json) =>
      TrailerGeometry(
        length: (json['length'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        hitchX: (json['hitchX'] as num).toDouble(),
        kingpinToAxle: (json['kingpinToAxle'] as num).toDouble(),
        frontOverhang: (json['frontOverhang'] as num).toDouble(),
      );

  /// Treylerin toplam uzunluğu (m).
  final double length;
  final double width;

  /// Mafsal noktasının çekici arka aksına göre X konumu (m, ileri pozitif).
  final double hitchX;

  /// Kingpin ile treyler aks grubu merkezi arasındaki mesafe (m).
  final double kingpinToAxle;

  /// Treyler gövdesinin kingpin önünde kalan kısmı (m).
  final double frontOverhang;

  /// Treyler gövdesi (treyler çerçevesinde).
  List<Vec2> get bodyPolygon => Geometry.rect(
    -(length - frontOverhang),
    frontOverhang,
    -width / 2,
    width / 2,
  );

  Map<String, dynamic> toJson() => {
    'length': length,
    'width': width,
    'hitchX': hitchX,
    'kingpinToAxle': kingpinToAxle,
    'frontOverhang': frontOverhang,
  };
}

/// Araç geometrisi. Araç koordinat sistemi: orijin arka aks merkezinin zemin
/// izdüşümü, +X ileri, +Y sol, +Z yukarı. Bütün uzunluklar metredir.
class VehicleGeometry {
  const VehicleGeometry({
    required this.length,
    required this.width,
    required this.height,
    required this.wheelbase,
    required this.frontOverhang,
    required this.rearOverhang,
    required this.minTurnRadius,
    this.trailer,
  });

  factory VehicleGeometry.fromJson(Map<String, dynamic> json) =>
      VehicleGeometry(
        length: (json['length'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        wheelbase: (json['wheelbase'] as num).toDouble(),
        frontOverhang: (json['frontOverhang'] as num).toDouble(),
        rearOverhang: (json['rearOverhang'] as num).toDouble(),
        minTurnRadius: (json['minTurnRadius'] as num).toDouble(),
        trailer: json['trailer'] == null
            ? null
            : TrailerGeometry.fromJson(json['trailer'] as Map<String, dynamic>),
      );

  final double length;
  final double width;
  final double height;
  final double wheelbase;
  final double frontOverhang;
  final double rearOverhang;

  /// Minimum dönüş yarıçapı (m, arka aks merkezine göre).
  final double minTurnRadius;
  final TrailerGeometry? trailer;

  double get frontX => wheelbase + frontOverhang;
  double get rearX => -rearOverhang;
  double get halfWidth => width / 2;

  /// Bisiklet modeline göre en büyük direksiyon (ön teker) açısı (radyan).
  double get maxSteerAngle => math.atan(wheelbase / minTurnRadius);

  /// Araç gövdesinin üstten görünümü (araç çerçevesinde).
  List<Vec2> get bodyPolygon =>
      Geometry.rect(rearX, frontX, -halfWidth, halfWidth);

  /// Treyler gövdesi araç çerçevesinde. [articulation] çekici ile treyler
  /// yönelimleri arasındaki fark (çekici − treyler, radyan).
  List<Vec2>? trailerPolygon(double articulation) {
    final t = trailer;
    if (t == null) return null;
    return Geometry.transform(t.bodyPolygon, Pose2(t.hitchX, 0, -articulation));
  }

  /// Tutarsız ölçüleri bildirir; boş liste geçerli demektir. Dönen değerler
  /// arayüzde yerelleştirilen hata kodlarıdır.
  List<String> validate() {
    final errors = <String>[];
    if (length <= 0 || width <= 0 || height <= 0) {
      errors.add('dimensionsMustBePositive');
    }
    if (wheelbase <= 0) errors.add('wheelbaseMustBePositive');
    if (frontOverhang < 0 || rearOverhang < 0) {
      errors.add('overhangMustNotBeNegative');
    }
    if ((wheelbase + frontOverhang + rearOverhang - length).abs() > 0.02) {
      errors.add('lengthMismatch');
    }
    if (minTurnRadius < wheelbase) errors.add('turnRadiusTooSmall');
    final t = trailer;
    if (t != null) {
      if (t.length <= 0 || t.width <= 0 || t.kingpinToAxle <= 0) {
        errors.add('trailerDimensionsInvalid');
      }
      if (t.frontOverhang < 0 || t.frontOverhang >= t.length) {
        errors.add('trailerDimensionsInvalid');
      }
    }
    return errors;
  }

  VehicleGeometry copyWith({
    double? length,
    double? width,
    double? height,
    double? wheelbase,
    double? frontOverhang,
    double? rearOverhang,
    double? minTurnRadius,
    TrailerGeometry? trailer,
    bool clearTrailer = false,
  }) => VehicleGeometry(
    length: length ?? this.length,
    width: width ?? this.width,
    height: height ?? this.height,
    wheelbase: wheelbase ?? this.wheelbase,
    frontOverhang: frontOverhang ?? this.frontOverhang,
    rearOverhang: rearOverhang ?? this.rearOverhang,
    minTurnRadius: minTurnRadius ?? this.minTurnRadius,
    trailer: clearTrailer ? null : (trailer ?? this.trailer),
  );

  Map<String, dynamic> toJson() => {
    'length': length,
    'width': width,
    'height': height,
    'wheelbase': wheelbase,
    'frontOverhang': frontOverhang,
    'rearOverhang': rearOverhang,
    'minTurnRadius': minTurnRadius,
    if (trailer != null) 'trailer': trailer!.toJson(),
  };
}

/// Araç çerçevesinde tanımlı, düzenlenebilir çokgen risk bölgesi.
class RiskZone {
  const RiskZone({
    required this.id,
    required this.kind,
    required this.side,
    required this.polygon,
    this.enabled = true,
    this.attachedToTrailer = false,
  });

  factory RiskZone.fromJson(Map<String, dynamic> json) => RiskZone(
    id: json['id'] as String,
    kind: enumByName(ZoneKind.values, json['kind'], ZoneKind.warning),
    side: enumByName(ZoneSide.values, json['side'], ZoneSide.left),
    polygon: (json['polygon'] as List<dynamic>)
        .map(Vec2.fromJson)
        .toList(growable: false),
    enabled: json['enabled'] as bool? ?? true,
    attachedToTrailer: json['attachedToTrailer'] as bool? ?? false,
  );

  final String id;
  final ZoneKind kind;
  final ZoneSide side;
  final List<Vec2> polygon;
  final bool enabled;

  /// Bölge treylerle birlikte dönüyor mu (çokgen treyler çerçevesindedir).
  final bool attachedToTrailer;

  RiskZone copyWith({List<Vec2>? polygon, bool? enabled}) => RiskZone(
    id: id,
    kind: kind,
    side: side,
    polygon: polygon ?? this.polygon,
    enabled: enabled ?? this.enabled,
    attachedToTrailer: attachedToTrailer,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'side': side.name,
    'polygon': polygon.map((p) => p.toJson()).toList(),
    'enabled': enabled,
    'attachedToTrailer': attachedToTrailer,
  };
}

/// Bir aracın bütün yapılandırması: geometri, sensör yerleşimi ve risk
/// bölgeleri. Uygulamanın araca özgü tek veri kaynağıdır.
class VehicleProfile {
  const VehicleProfile({
    required this.id,
    required this.name,
    required this.type,
    required this.geometry,
    required this.sensors,
    required this.zones,
    this.brand = '',
    this.model = '',
    this.dataQuality = DataQuality.sample,
    this.builtIn = false,
    this.autoZones = true,
    this.autoSensors = true,
  });

  factory VehicleProfile.fromJson(Map<String, dynamic> json) => VehicleProfile(
    id: json['id'] as String,
    name: json['name'] as String,
    brand: json['brand'] as String? ?? '',
    model: json['model'] as String? ?? '',
    type: enumByName(VehicleType.values, json['type'], VehicleType.custom),
    geometry: VehicleGeometry.fromJson(
      json['geometry'] as Map<String, dynamic>,
    ),
    sensors: (json['sensors'] as List<dynamic>? ?? const [])
        .map((e) => SensorConfiguration.fromJson(e as Map<String, dynamic>))
        .toList(growable: false),
    zones: (json['zones'] as List<dynamic>? ?? const [])
        .map((e) => RiskZone.fromJson(e as Map<String, dynamic>))
        .toList(growable: false),
    dataQuality: enumByName(
      DataQuality.values,
      json['dataQuality'],
      DataQuality.sample,
    ),
    builtIn: json['builtIn'] as bool? ?? false,
    autoZones: json['autoZones'] as bool? ?? false,
    autoSensors: json['autoSensors'] as bool? ?? false,
  );

  static const int schemaVersion = 1;

  final String id;
  final String name;
  final String brand;
  final String model;
  final VehicleType type;
  final VehicleGeometry geometry;
  final List<SensorConfiguration> sensors;
  final List<RiskZone> zones;
  final DataQuality dataQuality;

  /// Uygulamayla gelen hazır profil mi (silinemez, kopyalanabilir).
  final bool builtIn;

  /// Risk bölgeleri geometriden otomatik mi türetiliyor. Kullanıcı bir
  /// bölgeyi elle düzenlediğinde false olur ve ölçü değişiklikleri bölgeleri
  /// yeniden üretmez.
  final bool autoZones;

  /// Sensör yerleşimi geometriden otomatik mi türetiliyor.
  final bool autoSensors;

  VehicleProfile copyWith({
    String? id,
    String? name,
    String? brand,
    String? model,
    VehicleType? type,
    VehicleGeometry? geometry,
    List<SensorConfiguration>? sensors,
    List<RiskZone>? zones,
    DataQuality? dataQuality,
    bool? builtIn,
    bool? autoZones,
    bool? autoSensors,
  }) => VehicleProfile(
    id: id ?? this.id,
    name: name ?? this.name,
    brand: brand ?? this.brand,
    model: model ?? this.model,
    type: type ?? this.type,
    geometry: geometry ?? this.geometry,
    sensors: sensors ?? this.sensors,
    zones: zones ?? this.zones,
    dataQuality: dataQuality ?? this.dataQuality,
    builtIn: builtIn ?? this.builtIn,
    autoZones: autoZones ?? this.autoZones,
    autoSensors: autoSensors ?? this.autoSensors,
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'id': id,
    'name': name,
    'brand': brand,
    'model': model,
    'type': type.name,
    'geometry': geometry.toJson(),
    'sensors': sensors.map((s) => s.toJson()).toList(),
    'zones': zones.map((z) => z.toJson()).toList(),
    'dataQuality': dataQuality.name,
    'builtIn': builtIn,
    'autoZones': autoZones,
    'autoSensors': autoSensors,
  };
}

/// Aracın anlık hareket durumu. Simülasyonda gerçek durum (ground truth) ve
/// sensörlerden kestirilen durum aynı sınıfı kullanır; [isEstimate] hangisi
/// olduğunu belirtir.
class VehicleState {
  const VehicleState({
    required this.timestamp,
    required this.pose,
    this.speed = 0,
    this.acceleration = 0,
    this.yawRate = 0,
    this.steerAngle = 0,
    this.articulation = 0,
    this.indicator = TurnIndicator.none,
    this.gear = Gear.forward,
    this.isEstimate = false,
    this.confidence = 1,
  });

  /// Oturum başlangıcından itibaren saniye.
  final double timestamp;

  /// Dünya (simülasyon) veya odometri çerçevesindeki poz.
  final Pose2 pose;

  /// Boyuna hız (m/s); geri giderken negatiftir.
  final double speed;
  final double acceleration;
  final double yawRate;
  final double steerAngle;

  /// Çekici − treyler yönelim farkı (radyan). Treyler yoksa 0.
  final double articulation;
  final TurnIndicator indicator;
  final Gear gear;
  final bool isEstimate;

  /// Kestirimin güveni (0–1). Hız veya dönüş kaynağı eksikse düşer.
  final double confidence;

  /// Hız vektörü, pozun bulunduğu üst çerçevede.
  Vec2 get velocity => Vec2.polar(speed, pose.theta);

  ManeuverState get maneuver {
    if (speed < -0.15 || (gear == Gear.reverse && speed.abs() <= 0.15)) {
      return ManeuverState.reversing;
    }
    if (speed.abs() <= 0.15) return ManeuverState.stationary;
    if (yawRate > 0.08) return ManeuverState.turningLeft;
    if (yawRate < -0.08) return ManeuverState.turningRight;
    if (indicator == TurnIndicator.left) return ManeuverState.laneChangeLeft;
    if (indicator == TurnIndicator.right) return ManeuverState.laneChangeRight;
    return ManeuverState.straight;
  }

  VehicleState copyWith({
    double? timestamp,
    Pose2? pose,
    double? speed,
    double? acceleration,
    double? yawRate,
    double? steerAngle,
    double? articulation,
    TurnIndicator? indicator,
    Gear? gear,
    bool? isEstimate,
    double? confidence,
  }) => VehicleState(
    timestamp: timestamp ?? this.timestamp,
    pose: pose ?? this.pose,
    speed: speed ?? this.speed,
    acceleration: acceleration ?? this.acceleration,
    yawRate: yawRate ?? this.yawRate,
    steerAngle: steerAngle ?? this.steerAngle,
    articulation: articulation ?? this.articulation,
    indicator: indicator ?? this.indicator,
    gear: gear ?? this.gear,
    isEstimate: isEstimate ?? this.isEstimate,
    confidence: confidence ?? this.confidence,
  );
}

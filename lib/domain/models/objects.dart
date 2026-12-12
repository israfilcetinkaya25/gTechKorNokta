import '../../core/geometry/polygon.dart';
import '../../core/geometry/pose2.dart';
import '../../core/math/vec2.dart';
import 'enums.dart';

/// Nesne sınıfına göre tipik boyutlar (m). Risk hesabında, boyutu
/// ölçülemeyen hedeflerin kapladığı alanı yaklaşık olarak temsil etmek için
/// kullanılır. Değerler temsilîdir.
class ClassDimensions {
  const ClassDimensions(this.length, this.width, this.height);

  final double length;
  final double width;
  final double height;

  /// Hedefi çevreleyen dairenin yarıçapı için temkinli yaklaşım.
  double get footprintRadius => (length < width ? length : width) / 2 + 0.2;

  static ClassDimensions of(ObjectClass c) => switch (c) {
    ObjectClass.pedestrian => const ClassDimensions(0.5, 0.6, 1.7),
    ObjectClass.bicycle => const ClassDimensions(1.8, 0.6, 1.6),
    ObjectClass.motorcycle => const ClassDimensions(2.1, 0.8, 1.5),
    ObjectClass.car => const ClassDimensions(4.5, 1.8, 1.5),
    ObjectClass.truck => const ClassDimensions(9.0, 2.5, 3.5),
    ObjectClass.bus => const ClassDimensions(12.0, 2.55, 3.2),
    ObjectClass.animal => const ClassDimensions(1.0, 0.5, 0.8),
    ObjectClass.staticObstacle => const ClassDimensions(1.0, 1.0, 1.0),
    ObjectClass.barrier => const ClassDimensions(4.0, 0.4, 0.9),
    ObjectClass.wall => const ClassDimensions(8.0, 0.3, 2.5),
    ObjectClass.trafficCone => const ClassDimensions(0.4, 0.4, 0.7),
    ObjectClass.unknown => const ClassDimensions(1.2, 1.2, 1.5),
  };
}

/// Tek sensör ölçümünden türetilmiş, araç çerçevesine taşınmış algılama.
/// Füzyon ve takip katmanının girdisidir.
class DetectedObject {
  const DetectedObject({
    required this.sensorId,
    required this.sensorType,
    required this.timestamp,
    required this.synthetic,
    this.position,
    this.positionStdAlong = 0.5,
    this.positionStdAcross = 0.5,
    this.lineOfSight,
    this.radialVelocity,
    this.radialVelocityStd,
    this.azimuthVehicle,
    this.azimuthStd,
    this.objectClass,
    this.classConfidence,
    this.rangeIsEstimate = false,
    this.extent,
  });

  final String sensorId;
  final SensorType sensorType;
  final double timestamp;

  /// Sentetik (simülasyon) veriden mi üretildi.
  final bool synthetic;

  /// Araç çerçevesinde konum. Yalnızca yön veren algılamalarda null'dır.
  final Vec2? position;

  /// Görüş hattı boyunca ve ona dik konum belirsizliği (1 sigma, m).
  final double positionStdAlong;
  final double positionStdAcross;

  /// Sensörden hedefe birim vektör (araç çerçevesinde).
  final Vec2? lineOfSight;
  final double? radialVelocity;
  final double? radialVelocityStd;

  /// Hedefin araç orijinine göre yönü (yalnızca yön veren sensörler).
  final double? azimuthVehicle;
  final double? azimuthStd;
  final ObjectClass? objectClass;
  final double? classConfidence;

  /// Mesafe bir ölçüm değil tahmin mi (monoküler kamera).
  final bool rangeIsEstimate;

  /// Ölçülebildiyse hedefin görünen genişliği (m).
  final double? extent;
}

/// Zaman içinde izlenen hedef. Konum ve hız araç çerçevesindedir.
class TrackedObject {
  const TrackedObject({
    required this.trackId,
    required this.position,
    required this.velocity,
    required this.relativeVelocity,
    required this.positionStd,
    required this.objectClass,
    required this.classConfidence,
    required this.confidence,
    required this.age,
    required this.timeSinceUpdate,
    required this.hits,
    required this.confirmed,
    required this.coasting,
    required this.synthetic,
    required this.sensorIds,
    this.rangeIsEstimate = false,
    this.velocityStd = Vec2.zero,
    this.bearingAmbiguous = false,
  });

  final int trackId;

  /// Araç çerçevesinde konum (m).
  final Vec2 position;

  /// Hedefin yere göre hızı, araç çerçevesi eksenlerinde (m/s).
  final Vec2 velocity;

  /// Hedefin araca göre bağıl hızı, araç çerçevesi eksenlerinde (m/s).
  final Vec2 relativeVelocity;

  /// Konum belirsizliği (1 sigma, m).
  final double positionStd;

  /// Hız kestiriminin araç X ve Y eksenlerindeki belirsizliği (1 sigma,
  /// m/s).
  final Vec2 velocityStd;
  final ObjectClass objectClass;
  final double classConfidence;

  /// Takip güveni (0–1).
  final double confidence;

  /// Takibin başlamasından bu yana geçen süre (s).
  final double age;

  /// Son gerçek ölçümden bu yana geçen süre (s).
  final double timeSinceUpdate;
  final int hits;
  final bool confirmed;

  /// Konum şu an ölçüme değil yalnızca harekete dayalı tahmine mi dayanıyor.
  final bool coasting;
  final bool synthetic;

  /// Bu takibe katkı veren sensörler.
  final Set<String> sensorIds;
  final bool rangeIsEstimate;

  /// Hedefin yönü bilinmiyor mu. Yalnızca mesafe veren sensörlerle
  /// (ultrasonik/ToF) izlenen hedefler sensör ekseni üzerinde gösterilir;
  /// gerçek konum, koni içindeki yay üzerinde herhangi bir yerde olabilir.
  final bool bearingAmbiguous;

  double get range => position.length;
  double get speed => velocity.length;
  ClassDimensions get dimensions => ClassDimensions.of(objectClass);
}

/// Simülasyon nesnesi için yol noktası.
class Waypoint {
  const Waypoint(this.position, {this.speed});

  factory Waypoint.fromJson(Map<String, dynamic> j) => Waypoint(
    Vec2.fromJson(j['position']),
    speed: (j['speed'] as num?)?.toDouble(),
  );

  final Vec2 position;

  /// Bu noktaya giderken hedeflenen hız (m/s); null ise mevcut hedef korunur.
  final double? speed;

  Map<String, dynamic> toJson() => {
    'position': position.toJson(),
    'speed': speed,
  };
}

/// Simülasyondaki bir nesnenin GERÇEK durumu (ground truth). Sensör
/// modelleri bu veriden gürültülü ölçüm üretir; risk motoru bu sınıfa
/// doğrudan erişmez.
class SimulationObject {
  const SimulationObject({
    required this.id,
    required this.objectClass,
    required this.pose,
    required this.length,
    required this.width,
    this.speed = 0,
    this.acceleration = 0,
    this.targetSpeed,
    this.motion = SimMotionType.stationary,
    this.waypoints = const [],
    this.waypointIndex = 0,
    this.activeFrom = 0,
    this.activeUntil,
  });

  /// Sınıfın tipik boyutlarıyla nesne oluşturur.
  factory SimulationObject.ofClass({
    required String id,
    required ObjectClass objectClass,
    required Pose2 pose,
    double speed = 0,
    double acceleration = 0,
    double? targetSpeed,
    SimMotionType? motion,
    List<Waypoint> waypoints = const [],
    double? length,
    double? width,
    double activeFrom = 0,
    double? activeUntil,
  }) {
    final d = ClassDimensions.of(objectClass);
    return SimulationObject(
      id: id,
      objectClass: objectClass,
      pose: pose,
      length: length ?? d.length,
      width: width ?? d.width,
      speed: speed,
      acceleration: acceleration,
      targetSpeed: targetSpeed,
      motion:
          motion ??
          (waypoints.isNotEmpty
              ? SimMotionType.waypoints
              : (speed != 0 || acceleration != 0
                    ? SimMotionType.constantVelocity
                    : SimMotionType.stationary)),
      waypoints: waypoints,
      activeFrom: activeFrom,
      activeUntil: activeUntil,
    );
  }

  factory SimulationObject.fromJson(Map<String, dynamic> j) => SimulationObject(
    id: j['id'] as String,
    objectClass: enumByName(
      ObjectClass.values,
      j['objectClass'],
      ObjectClass.unknown,
    ),
    pose: Pose2.fromJson(j['pose'] as Map<String, dynamic>),
    length: (j['length'] as num).toDouble(),
    width: (j['width'] as num).toDouble(),
    speed: (j['speed'] as num?)?.toDouble() ?? 0,
    acceleration: (j['acceleration'] as num?)?.toDouble() ?? 0,
    targetSpeed: (j['targetSpeed'] as num?)?.toDouble(),
    motion: enumByName(
      SimMotionType.values,
      j['motion'],
      SimMotionType.stationary,
    ),
    waypoints: (j['waypoints'] as List<dynamic>? ?? const [])
        .map((e) => Waypoint.fromJson(e as Map<String, dynamic>))
        .toList(growable: false),
    activeFrom: (j['activeFrom'] as num?)?.toDouble() ?? 0,
    activeUntil: (j['activeUntil'] as num?)?.toDouble(),
  );

  final String id;
  final ObjectClass objectClass;

  /// Dünya çerçevesinde merkez pozu.
  final Pose2 pose;
  final double length;
  final double width;

  /// Yönelim doğrultusundaki hız (m/s).
  final double speed;
  final double acceleration;

  /// İvmelenmenin duracağı hız; null ise ivme sürer (hız 0'ın altına inmez).
  final double? targetSpeed;
  final SimMotionType motion;
  final List<Waypoint> waypoints;
  final int waypointIndex;

  /// Nesnenin sahnede bulunduğu zaman aralığı (senaryo saniyesi).
  final double activeFrom;
  final double? activeUntil;

  bool isActiveAt(double t) =>
      t >= activeFrom && (activeUntil == null || t <= activeUntil!);

  bool get isStatic => motion == SimMotionType.stationary;

  Vec2 get velocity => Vec2.polar(speed, pose.theta);

  List<Vec2> get polygon =>
      Geometry.orientedBox(pose.position, pose.theta, length, width);

  SimulationObject copyWith({
    Pose2? pose,
    double? speed,
    double? acceleration,
    int? waypointIndex,
    ObjectClass? objectClass,
    double? length,
    double? width,
    SimMotionType? motion,
    List<Waypoint>? waypoints,
    double? targetSpeed,
  }) => SimulationObject(
    id: id,
    objectClass: objectClass ?? this.objectClass,
    pose: pose ?? this.pose,
    length: length ?? this.length,
    width: width ?? this.width,
    speed: speed ?? this.speed,
    acceleration: acceleration ?? this.acceleration,
    targetSpeed: targetSpeed ?? this.targetSpeed,
    motion: motion ?? this.motion,
    waypoints: waypoints ?? this.waypoints,
    waypointIndex: waypointIndex ?? this.waypointIndex,
    activeFrom: activeFrom,
    activeUntil: activeUntil,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'objectClass': objectClass.name,
    'pose': pose.toJson(),
    'length': length,
    'width': width,
    'speed': speed,
    'acceleration': acceleration,
    'targetSpeed': targetSpeed,
    'motion': motion.name,
    'waypoints': waypoints.map((w) => w.toJson()).toList(),
    'activeFrom': activeFrom,
    'activeUntil': activeUntil,
  };
}

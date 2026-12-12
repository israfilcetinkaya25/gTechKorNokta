/// Ortak sayım türleri. JSON'da `name` değeri saklanır; bu yüzden mevcut
/// değerlerin adları değiştirilmemeli, yeni değerler sona eklenmelidir.
library;

enum VehicleType {
  car,
  motorcycle,
  minibus,
  panelVan,
  pickup,
  truck,
  bus,
  tractor,
  tractorTrailer,
  constructionMachine,
  custom,
}

enum SensorType {
  camera,
  radar,
  lidar,
  ultrasonic,
  tof,
  imu,
  gps,
  magnetometer,
  wheelSpeed,
  steeringAngle,
  articulationAngle,
  ambientLight,
  rain,
  temperature,
  humidity,
  vibration,
  power,
}

/// Verinin nereden geldiği. Gerçek ve sentetik veriler hiçbir aşamada
/// birbirine karıştırılmaz; bu alan bütün ölçüm ve hedeflerde korunur.
enum DataSource {
  /// Telefonun fiziksel sensörü.
  phone,

  /// Yazılımın ürettiği sentetik veri.
  simulated,

  /// Önceden kaydedilmiş verinin yeniden oynatılması.
  replay,

  /// Harici donanım (DENEYAP Kart vb.).
  external;

  /// Sentetik (fiziksel dünyadan gelmeyen) veri mi. Kayıt oynatma, kaydın
  /// özgün kaynağını ayrıca taşır; kendi başına sentetik sayılır.
  bool get isSynthetic => this == simulated || this == replay;
}

enum OperatingMode { fullSimulation, phoneSensors, hybrid, replay }

enum ObjectClass {
  unknown,
  pedestrian,
  bicycle,
  motorcycle,
  car,
  truck,
  bus,
  animal,
  staticObstacle,
  barrier,
  wall,
  trafficCone,
}

enum RiskLevel {
  none,
  low,
  medium,
  high,
  critical,

  /// Değerlendirme için yeterli veri yok.
  insufficientData,

  /// İlgili bölgeyi izleyen sensör arızalı veya bağlantısı kesik.
  sensorFault;

  /// Uyarı önceliği. Sensör arızası ve veri yetersizliği, güvenli olduğu
  /// varsayılamayacağı için orta riskle aynı düzeyde önceliklendirilir.
  int get priority => switch (this) {
    RiskLevel.none => 0,
    RiskLevel.low => 1,
    RiskLevel.insufficientData => 2,
    RiskLevel.medium => 3,
    RiskLevel.sensorFault => 3,
    RiskLevel.high => 4,
    RiskLevel.critical => 5,
  };

  bool get isHazard => this == medium || this == high || this == critical;
}

enum ZoneKind { blindSpot, warning, maneuver }

enum ZoneSide { left, right, front, rear }

enum TurnIndicator { none, left, right }

enum Gear { forward, reverse }

enum ManeuverState {
  stationary,
  straight,
  turningLeft,
  turningRight,
  laneChangeLeft,
  laneChangeRight,
  reversing,
}

enum SensorConnectionState { disabled, connecting, active, stale, fault }

enum CalibrationStatus { notCalibrated, estimated, calibrated }

/// Araç profilindeki ölçülerin güvenilirlik sınıfı.
enum DataQuality {
  /// Örnek/temsili değerler; gerçek bir araca ait olduğu doğrulanmamıştır.
  sample,

  /// Kullanıcının ölçerek girdiği değerler.
  userMeasured,

  /// Üretici belgesi gibi bir kaynaktan doğrulanmış değerler.
  verified,
}

enum FrameStatus { ok, degraded, blocked }

enum SimMotionType { stationary, constantVelocity, waypoints }

enum RoadLayoutType { none, straightRoad, intersection, parkingLot }

enum FaultKind { disconnect, blocked, noiseBoost }

enum AlertChannelType { visual, sound, vibration, speech, log }

T enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  if (name is String) {
    for (final v in values) {
      if (v.name == name) return v;
    }
  }
  return fallback;
}

import 'dart:math' as math;

import '../../core/geometry/polygon.dart';
import '../../core/geometry/pose2.dart';
import '../../core/math/vec2.dart';
import '../models/enums.dart';
import '../models/measurements.dart';
import '../models/objects.dart';
import '../models/sensor.dart';
import '../models/vehicle.dart';
import 'ego_estimator.dart';
import 'tracking_engine.dart';

/// Füzyon katmanının arayüze sunduğu, araç çerçevesine taşınmış ham algılama
/// (radar noktası, LiDAR kümesi vb.). Çizim ve analiz içindir.
class RawDetectionPoint {
  const RawDetectionPoint({
    required this.sensorId,
    required this.sensorType,
    required this.position,
    required this.timestamp,
    required this.synthetic,
  });

  final String sensorId;
  final SensorType sensorType;
  final Vec2 position;
  final double timestamp;
  final bool synthetic;
}

/// Füzyon istatistikleri (analiz ekranı için).
class FusionStats {
  int framesProcessed = 0;
  int framesDroppedStale = 0;
  int framesDroppedUnknownSensor = 0;
  int detections = 0;
  int outliersRejected = 0;
  int selfDetectionsRejected = 0;
  final Map<String, int> detectionsBySensor = {};

  void reset() {
    framesProcessed = 0;
    framesDroppedStale = 0;
    framesDroppedUnknownSensor = 0;
    detections = 0;
    outliersRejected = 0;
    selfDetectionsRejected = 0;
    detectionsBySensor.clear();
  }

  FusionSnapshot snapshot() => FusionSnapshot(
    framesProcessed: framesProcessed,
    framesDroppedStale: framesDroppedStale,
    framesDroppedUnknownSensor: framesDroppedUnknownSensor,
    detections: detections,
    outliersRejected: outliersRejected,
    selfDetectionsRejected: selfDetectionsRejected,
    detectionsBySensor: Map.unmodifiable(detectionsBySensor),
  );
}

/// Füzyon sayaçlarının bir andaki değişmez kopyası (oturum başından beri).
class FusionSnapshot {
  const FusionSnapshot({
    this.framesProcessed = 0,
    this.framesDroppedStale = 0,
    this.framesDroppedUnknownSensor = 0,
    this.detections = 0,
    this.outliersRejected = 0,
    this.selfDetectionsRejected = 0,
    this.detectionsBySensor = const {},
  });

  final int framesProcessed;

  /// Çok eski zaman damgası nedeniyle atılan çerçeveler.
  final int framesDroppedStale;

  /// Tanımsız sensörden geldiği için atılan çerçeveler.
  final int framesDroppedUnknownSensor;

  /// Takip motoruna verilen algılama sayısı.
  final int detections;

  /// Geçersiz veya aykırı olduğu için atılan ölçümler.
  final int outliersRejected;

  /// Aracın kendi gövdesine (veya römorkuna) ait olduğu için atılanlar.
  final int selfDetectionsRejected;
  final Map<String, int> detectionsBySensor;
}

/// Sensör füzyon motoru.
///
/// Farklı sensörlerin çerçevelerini zaman sırasına koyar, her ölçümü ölçüm
/// anındaki araç pozuyla ortak (odometri) çerçeveye taşır, belirsizliğiyle
/// birlikte takip motoruna verir. Her sensör yalnızca gerçekten ölçtüğü
/// büyüklüğe katkı verir: radar konum ve radyal hız, LiDAR/ultrasonik konum,
/// kamera sınıf ve yön. Kaynak (gerçek/sentetik) ayrımı korunur.
class SensorFusionEngine {
  SensorFusionEngine({
    required this.estimator,
    required this.tracker,
    this.maxFrameAge = 0.6,
  });

  final EgoEstimator estimator;
  final ObjectTrackingEngine tracker;

  /// Bu yaştan eski çerçeveler kullanılmaz (s).
  final double maxFrameAge;

  /// Hedefin boyutu bilinmediği için konum ölçümlerine eklenen belirsizlik
  /// (m). Farklı sensörler aynı nesnenin farklı yüzey noktalarını ölçer; bu
  /// pay, o ölçümlerin tek takipte birleşmesini sağlar.
  static const double extentStd = 0.4;

  /// Ultrasonik/ToF sensörlerin kullanıldığı en yüksek araç hızı (m/s,
  /// yaklaşık 15 km/h). Bu sensörler düşük hızlı manevra içindir; yüksek
  /// hızda yan şeritteki araçları eksen üzerinde hayalet hedef olarak
  /// gösterirler.
  static const double maxRangeOnlySpeed = 4.2;

  final Map<String, SensorConfiguration> _sensors = {};
  final FusionStats stats = FusionStats();
  final List<RawDetectionPoint> _recentPoints = [];

  /// Son işlenen döngüde üretilen ham algılamalar (araç çerçevesi).
  List<RawDetectionPoint> get recentPoints => List.unmodifiable(_recentPoints);

  VehicleGeometry? _geometry;

  void configure(
    Iterable<SensorConfiguration> sensors, {
    VehicleGeometry? geometry,
  }) {
    _geometry = geometry;
    _sensors
      ..clear()
      ..addEntries(sensors.map((s) => MapEntry(s.id, s)));
  }

  /// Nokta aracın kendi gövdesine veya treylerine mi ait. Sensörlerin kendi
  /// aracını (özellikle dönüşte treyleri) hedef olarak görmesi engellenir.
  bool _isSelf(Vec2 pointVehicle, double articulation) {
    final g = _geometry;
    if (g == null) return false;
    if (pointVehicle.x > g.rearX + 0.1 &&
        pointVehicle.x < g.frontX - 0.1 &&
        pointVehicle.y.abs() < g.halfWidth - 0.1) {
      return true;
    }
    final t = g.trailer;
    if (t == null) return false;
    final local = Pose2(t.hitchX, 0, -articulation).toLocal(pointVehicle);
    return Geometry.distancePointPolygon(t.bodyPolygon, local) < 0.35;
  }

  void reset() {
    stats.reset();
    _recentPoints.clear();
    tracker.reset();
    estimator.reset();
  }

  /// Bir döngüde gelen çerçeveleri işler.
  void process(double now, List<SensorFrame> frames) {
    _recentPoints.clear();
    if (frames.isEmpty) {
      tracker.prune(now);
      return;
    }
    final sorted = List.of(frames)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Önce araç hareketi: algılama ölçümlerinin ölçüm anındaki araç pozuna
    // ihtiyacı vardır.
    for (final f in sorted) {
      if (_isEgoSensor(f.sensorType)) estimator.addFrame(f);
    }

    for (final f in sorted) {
      if (_isEgoSensor(f.sensorType)) continue;
      stats.framesProcessed++;
      if (now - f.timestamp > maxFrameAge) {
        stats.framesDroppedStale++;
        continue;
      }
      if (f.status == FrameStatus.blocked) continue;
      final cfg = _sensors[f.sensorId];
      if (cfg == null) {
        stats.framesDroppedUnknownSensor++;
        continue;
      }
      _processPerceptionFrame(f, cfg);
    }
    tracker.prune(now);
  }

  static bool _isEgoSensor(SensorType t) =>
      t == SensorType.imu ||
      t == SensorType.gps ||
      t == SensorType.wheelSpeed ||
      t == SensorType.steeringAngle ||
      t == SensorType.articulationAngle ||
      t == SensorType.magnetometer;

  void _processPerceptionFrame(SensorFrame f, SensorConfiguration cfg) {
    final egoPose = estimator.poseAt(f.timestamp);
    final sensorVel = estimator.pointVelocity(cfg.pose.position, egoPose);
    final sensorPosOdom = egoPose.toParent(cfg.pose.position);
    final sensorYawOdom = egoPose.theta + cfg.pose.yaw;
    final positional = <TrackerDetection>[];
    final bearings = <BearingDetection>[];
    final egoState = estimator.stateAt(f.timestamp);
    final articulation = egoState.articulation;
    final egoSpeed = egoState.speed;
    var rangeOnlyCount = 0;

    void addPoint(
      double range,
      double azimuth,
      double stdAlong,
      double stdAcross, {
      double? radialVelocity,
      double? radialVelocityStd,
      bool rangeIsEstimate = false,
      ObjectClass? objectClass,
      double? classConfidence,
    }) {
      if (!range.isFinite || !azimuth.isFinite || range < 0) {
        stats.outliersRejected++;
        return;
      }
      // Sensörün tanımlı menzilinin belirgin dışındaki ölçümler aykırıdır.
      if (cfg.maxRange > 0 && range > cfg.maxRange * 1.2) {
        stats.outliersRejected++;
        return;
      }
      if (_isSelf(cfg.pose.polarToVehicle(range, azimuth), articulation)) {
        stats.selfDetectionsRejected++;
        return;
      }
      final losAngle = sensorYawOdom + azimuth;
      final los = Vec2.polar(1, losAngle);
      positional.add(
        TrackerDetection.fromPolarNoise(
          sensorId: cfg.id,
          sensorType: cfg.type,
          position: sensorPosOdom + los * range,
          losAngle: losAngle,
          stdAlong: math.sqrt(stdAlong * stdAlong + extentStd * extentStd),
          stdAcross: math.sqrt(stdAcross * stdAcross + extentStd * extentStd),
          lineOfSight: los,
          radialVelocity: radialVelocity,
          radialVelocityStd: radialVelocityStd,
          sensorVelocity: sensorVel,
          rangeIsEstimate: rangeIsEstimate,
          objectClass: objectClass,
          classConfidence: classConfidence,
        ),
      );
      _recentPoints.add(
        RawDetectionPoint(
          sensorId: cfg.id,
          sensorType: cfg.type,
          position: cfg.pose.polarToVehicle(range, azimuth),
          timestamp: f.timestamp,
          synthetic: f.isSynthetic,
        ),
      );
    }

    for (final m in f.measurements) {
      if (!m.valid) continue;
      switch (m) {
        case RadarDetection():
          addPoint(
            m.range,
            m.azimuth,
            m.rangeStd,
            math.max(0.05, m.range * m.azimuthStd),
            radialVelocity: m.radialVelocity,
            radialVelocityStd: m.velocityStd,
          );
        case LidarDetection():
          for (final c in clusterLidar(m)) {
            addPoint(
              c.range,
              c.azimuth,
              m.rangeStd + 0.05,
              math.max(0.1, c.range * m.angleStep),
            );
          }
        case UltrasonicMeasurement(:final range?):
          // Ultrasonik sensör yalnızca mesafe verir; yanal konum koni
          // genişliği kadar belirsizdir. Bu yüzden konum ölçümü olarak
          // değil, mesafe ölçümü olarak işlenir.
          if (cfg.maxRange > 0 && range > cfg.maxRange * 1.2) {
            stats.outliersRejected++;
            break;
          }
          if (_isSelf(cfg.pose.polarToVehicle(range, 0), articulation)) {
            stats.selfDetectionsRejected++;
            break;
          }
          if (egoSpeed.abs() > maxRangeOnlySpeed) break;
          rangeOnlyCount++;
          tracker.updateRangeOnly(
            f.timestamp,
            sensorId: cfg.id,
            sensorType: cfg.type,
            sensorPosition: sensorPosOdom,
            axisAngle: sensorYawOdom,
            fov: cfg.fov,
            range: range,
            rangeStd: m.rangeStd + 0.05,
            synthetic: f.isSynthetic,
          );
          _recentPoints.add(
            RawDetectionPoint(
              sensorId: cfg.id,
              sensorType: cfg.type,
              position: cfg.pose.polarToVehicle(range, 0),
              timestamp: f.timestamp,
              synthetic: f.isSynthetic,
            ),
          );
        case CameraDetection(:final azimuth?):
          final est = m.estimatedRange;
          if (est != null) {
            // Monoküler mesafe TAHMİNİ: büyük belirsizlikle ve işaretlenerek
            // kullanılır.
            addPoint(
              est,
              azimuth,
              math.max(1.0, 0.35 * est),
              math.max(0.3, est * (m.azimuthStd ?? 0.05)),
              rangeIsEstimate: true,
              objectClass: m.objectClass,
              classConfidence: m.confidence,
            );
          } else {
            bearings.add(
              BearingDetection(
                sensorId: cfg.id,
                sensorPosition: sensorPosOdom,
                bearing: sensorYawOdom + azimuth,
                bearingStd: m.azimuthStd ?? 0.03,
                objectClass: m.objectClass,
                confidence: m.confidence,
                maxRange: cfg.maxRange > 0 ? cfg.maxRange : 50,
              ),
            );
          }
        default:
          break;
      }
    }

    final count = positional.length + bearings.length + rangeOnlyCount;
    stats.detections += count;
    stats.detectionsBySensor[cfg.id] =
        (stats.detectionsBySensor[cfg.id] ?? 0) + count;

    final hasPositional =
        cfg.type == SensorType.radar ||
        cfg.type == SensorType.lidar ||
        positional.isNotEmpty;
    if (hasPositional) {
      tracker.update(f.timestamp, positional, synthetic: f.isSynthetic);
    }
    if (bearings.isNotEmpty) {
      tracker.classify(f.timestamp, bearings, synthetic: f.isSynthetic);
    }
  }

  /// Takipleri [now] anında araç çerçevesinde verir.
  List<TrackedObject> tracksAt(
    double now,
    VehicleState ego, {
    bool includeTentative = false,
  }) => tracker.export(
    now: now,
    egoPose: ego.pose,
    egoVelocity: ego.velocity,
    egoYawRate: ego.yawRate,
    includeTentative: includeTentative,
  );
}

/// LiDAR taramasındaki bir nokta kümesi (sensör çerçevesinde).
class LidarCluster {
  const LidarCluster({
    required this.range,
    required this.azimuth,
    required this.extent,
    required this.pointCount,
  });

  /// Kümenin sensöre en yakın noktasının mesafesi ve açısı.
  final double range;
  final double azimuth;

  /// Kümenin uç noktaları arasındaki mesafe (m).
  final double extent;
  final int pointCount;
}

/// Ardışık ışınları mesafe sürekliliğine göre kümeler. En az iki noktalı
/// kümeler hedef kabul edilir; tek noktalı dönüşler gürültü sayılır.
List<LidarCluster> clusterLidar(LidarDetection scan, {int minPoints = 2}) {
  final clusters = <LidarCluster>[];
  var start = -1;
  var last = -1;
  var gap = 0;

  void close() {
    if (start < 0) return;
    var count = 0;
    var bestR = double.infinity;
    var bestI = start;
    for (var i = start; i <= last; i++) {
      final r = scan.ranges[i];
      if (r == null) continue;
      count++;
      if (r < bestR) {
        bestR = r;
        bestI = i;
      }
    }
    if (count >= minPoints) {
      final a0 = scan.angleMin + start * scan.angleStep;
      final a1 = scan.angleMin + last * scan.angleStep;
      final p0 = Vec2.polar(scan.ranges[start]!, a0);
      final p1 = Vec2.polar(scan.ranges[last]!, a1);
      clusters.add(
        LidarCluster(
          range: bestR,
          azimuth: scan.angleMin + bestI * scan.angleStep,
          extent: p0.distanceTo(p1),
          pointCount: count,
        ),
      );
    }
    start = -1;
    last = -1;
    gap = 0;
  }

  for (var i = 0; i < scan.ranges.length; i++) {
    final r = scan.ranges[i];
    if (r == null) {
      if (start >= 0 && ++gap > 1) close();
      continue;
    }
    if (start < 0) {
      start = i;
      last = i;
      gap = 0;
      continue;
    }
    final prev = scan.ranges[last]!;
    final threshold = math.max(0.5, 0.12 * math.min(r, prev));
    if ((r - prev).abs() > threshold) {
      close();
      start = i;
    }
    last = i;
    gap = 0;
  }
  close();
  return clusters;
}

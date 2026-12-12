import 'dart:math' as math;

import '../../core/geometry/polygon.dart';
import '../../core/geometry/pose2.dart';
import '../../core/math/deterministic_rng.dart';
import '../../core/math/vec2.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/measurements.dart';
import '../../domain/models/objects.dart';
import '../../domain/models/scenario.dart';
import '../../domain/models/sensor.dart';
import '../../domain/models/vehicle.dart';

/// Sanal sensörlerin gördüğü simülasyon dünyasının anlık görüntüsü
/// (ground truth). Yalnızca sensör modelleri ve test/doğrulama katmanı
/// tarafından kullanılır.
class SimWorldView {
  const SimWorldView({
    required this.time,
    required this.ego,
    required this.geometry,
    required this.objects,
    required this.environment,
  });

  final double time;
  final VehicleState ego;
  final VehicleGeometry geometry;

  /// O anda sahnede bulunan nesneler.
  final List<SimulationObject> objects;
  final Environment environment;

  /// Treyler gövdesi (dünya çerçevesinde); treyler yoksa null.
  List<Vec2>? get trailerPolygonWorld {
    final local = geometry.trailerPolygon(ego.articulation);
    return local == null ? null : Geometry.transform(local, ego.pose);
  }

  List<Vec2> get egoPolygonWorld =>
      Geometry.transform(geometry.bodyPolygon, ego.pose);
}

/// Sanal sensör modelleri. Her model, gerçek durumdan (ground truth)
/// gürültülü, gecikmeli ve eksik olabilen ölçümler üretir.
///
/// Ortam koşullarının (yağmur, sis, ışık) etkileri temsilîdir; gerçek bir
/// sensörün fiziksel performansını modellediği iddia edilmez.
abstract final class VirtualSensorModels {
  static Pose2 _sensorWorldPose(SensorConfiguration cfg, VehicleState ego) =>
      ego.pose.compose(Pose2(cfg.pose.x, cfg.pose.y, cfg.pose.yaw));

  static Vec2 _sensorWorldVelocity(SensorConfiguration cfg, VehicleState ego) {
    final r = cfg.pose.position.rotated(ego.pose.theta);
    return ego.velocity + r.perpendicular * ego.yawRate;
  }

  /// [from] noktasından [to] noktasına görüş hattı başka bir nesne veya
  /// treyler tarafından kapatılıyor mu.
  static bool _occluded(
    Vec2 from,
    Vec2 to,
    SimWorldView world,
    String targetId,
  ) {
    final delta = to - from;
    final dist = delta.length;
    if (dist < 1e-6) return false;
    final dir = delta / dist;
    for (final o in world.objects) {
      if (o.id == targetId) continue;
      final t = Geometry.rayPolygon(from, dir, o.polygon);
      if (t != null && t < dist - 0.05) return true;
    }
    final trailer = world.trailerPolygonWorld;
    if (trailer != null) {
      final t = Geometry.rayPolygon(from, dir, trailer);
      if (t != null && t > 0.05 && t < dist - 0.05) return true;
    }
    return false;
  }

  static List<SensorMeasurement> sample(
    SensorConfiguration cfg,
    SimWorldView world,
    DeterministicRng rng, {
    double noiseFactor = 1.0,
  }) {
    switch (cfg.type) {
      case SensorType.radar:
        return _radar(cfg, world, rng, noiseFactor);
      case SensorType.lidar:
        return [_lidar(cfg, world, rng, noiseFactor)];
      case SensorType.ultrasonic:
      case SensorType.tof:
        return [_ultrasonic(cfg, world, rng, noiseFactor)];
      case SensorType.camera:
        return _camera(cfg, world, rng, noiseFactor);
      case SensorType.imu:
        return [_imu(cfg, world, rng, noiseFactor)];
      case SensorType.gps:
        return [_gps(cfg, world, rng, noiseFactor)];
      case SensorType.wheelSpeed:
        final v = world.ego.speed;
        final std =
            cfg.velocityNoiseStd * noiseFactor * (0.2 + math.min(1, v.abs()));
        return [
          ScalarMeasurement(
            value: v.abs() < 1e-4 ? 0 : v + rng.nextGaussian(std),
            unit: 'm/s',
            std: std,
          ),
        ];
      case SensorType.steeringAngle:
        final std = cfg.angleNoiseStd * noiseFactor;
        return [
          ScalarMeasurement(
            value: world.ego.steerAngle + rng.nextGaussian(std),
            unit: 'rad',
            std: std,
          ),
        ];
      case SensorType.articulationAngle:
        final std = cfg.angleNoiseStd * noiseFactor;
        return [
          ScalarMeasurement(
            value: world.ego.articulation + rng.nextGaussian(std),
            unit: 'rad',
            std: std,
          ),
        ];
      case SensorType.ambientLight:
        // Temsilî dönüşüm: tam gün ışığı ~10 000 lx kabul edilir.
        return [
          ScalarMeasurement(value: world.environment.light * 10000, unit: 'lx'),
        ];
      case SensorType.rain:
        return [ScalarMeasurement(value: world.environment.rain, unit: '0-1')];
      case SensorType.magnetometer:
        final std = math.max(cfg.angleNoiseStd, 0.02) * noiseFactor;
        return [
          ScalarMeasurement(
            value: normalizeAngle(world.ego.pose.theta + rng.nextGaussian(std)),
            unit: 'rad',
            std: std,
          ),
        ];
      case SensorType.temperature:
      case SensorType.humidity:
      case SensorType.vibration:
      case SensorType.power:
        // Bu sensörler için simülasyon modeli tanımlı değil; uydurma değer
        // üretmek yerine geçersiz ölçüm bildirilir.
        return const [
          ScalarMeasurement(
            value: null,
            unit: '',
            valid: false,
            error: 'simulationModelNotAvailable',
          ),
        ];
    }
  }

  static List<SensorMeasurement> _radar(
    SensorConfiguration cfg,
    SimWorldView world,
    DeterministicRng rng,
    double nf,
  ) {
    final pose = _sensorWorldPose(cfg, world.ego);
    final origin = pose.position;
    final sensorVel = _sensorWorldVelocity(cfg, world.ego);
    final env = world.environment;
    final out = <SensorMeasurement>[];
    final rangeStd = cfg.rangeNoiseStd * nf;
    final azStd = cfg.angleNoiseStd * nf;
    final velStd = cfg.velocityNoiseStd * nf;

    for (final o in world.objects) {
      final poly = o.polygon;
      final inside = Geometry.containsPoint(poly, origin);
      final target = inside
          ? origin
          : Geometry.closestPointOnBoundary(poly, origin);
      final rel = target - origin;
      final range = rel.length;
      if (range < cfg.minRange || range > cfg.maxRange) continue;
      // Hedefin yönü: en yakın nokta sensörle çakışıyorsa merkez kullanılır.
      final bearing = range < 1e-6
          ? (o.pose.position - origin).angle
          : rel.angle;
      final az = angleDiff(bearing, pose.theta);
      if (az.abs() > cfg.fov / 2) continue;
      if (_occluded(origin, target, world, o.id)) continue;

      // Algılama olasılığı: menzil sonuna doğru ve yağmurda azalır.
      var pd = 1 - cfg.missProbability;
      final frac = range / cfg.maxRange;
      if (frac > 0.8) pd *= 1 - (frac - 0.8) * 2.0;
      pd *= 1 - 0.15 * env.rain;
      if (!rng.nextBool(clampDouble(pd, 0, 1))) continue;

      final los = Vec2.polar(1, bearing);
      final radial = (o.velocity - sensorVel).dot(los);
      out.add(
        RadarDetection(
          range: math.max(0, range + rng.nextGaussian(rangeStd)),
          azimuth: az + rng.nextGaussian(azStd),
          radialVelocity: radial + rng.nextGaussian(velStd),
          rangeStd: math.max(rangeStd, 0.05),
          azimuthStd: math.max(azStd, 0.005),
          velocityStd: math.max(velStd, 0.05),
        ),
      );
    }

    // Yanlış hedefler (parazit yansımalar).
    final falseRate = cfg.falseAlarmRate * nf * (1 + env.rain);
    if (falseRate > 0 && rng.nextBool(clampDouble(falseRate, 0, 1))) {
      out.add(
        RadarDetection(
          range: rng.nextRange(math.max(cfg.minRange, 1), cfg.maxRange),
          azimuth: rng.nextRange(-cfg.fov / 2, cfg.fov / 2),
          radialVelocity: rng.nextRange(-10, 10),
          rangeStd: math.max(rangeStd, 0.05),
          azimuthStd: math.max(azStd, 0.005),
          velocityStd: math.max(velStd, 0.05),
        ),
      );
    }
    return out;
  }

  static LidarDetection _lidar(
    SensorConfiguration cfg,
    SimWorldView world,
    DeterministicRng rng,
    double nf,
  ) {
    final pose = _sensorWorldPose(cfg, world.ego);
    final origin = pose.position;
    final beams = math.max(2, cfg.beamCount);
    final step = cfg.fov / (beams - 1);
    final env = world.environment;
    // Sis ve yağmur etkin menzili kısaltır (temsilî).
    final maxRange = cfg.maxRange * (1 - 0.5 * env.fog) * (1 - 0.15 * env.rain);
    final polygons = [
      for (final o in world.objects) o.polygon,
      if (world.trailerPolygonWorld != null) world.trailerPolygonWorld!,
    ];
    final rangeStd = cfg.rangeNoiseStd * nf;
    final ranges = List<double?>.filled(beams, null);
    for (var i = 0; i < beams; i++) {
      final dir = Vec2.polar(1, pose.theta - cfg.fov / 2 + i * step);
      double? best;
      for (final poly in polygons) {
        final t = Geometry.rayPolygon(origin, dir, poly);
        if (t != null && (best == null || t < best)) best = t;
      }
      if (best == null || best < cfg.minRange || best > maxRange) continue;
      if (rng.nextBool(cfg.missProbability)) continue;
      ranges[i] = math.max(cfg.minRange, best + rng.nextGaussian(rangeStd));
    }
    return LidarDetection(
      angleMin: -cfg.fov / 2,
      angleStep: step,
      ranges: ranges,
      rangeStd: math.max(rangeStd, 0.01),
    );
  }

  static UltrasonicMeasurement _ultrasonic(
    SensorConfiguration cfg,
    SimWorldView world,
    DeterministicRng rng,
    double nf,
  ) {
    final pose = _sensorWorldPose(cfg, world.ego);
    final origin = pose.position;
    const rays = 9;
    double? best;
    for (var i = 0; i < rays; i++) {
      final dir = Vec2.polar(
        1,
        pose.theta - cfg.fov / 2 + cfg.fov * i / (rays - 1),
      );
      for (final o in world.objects) {
        final t = Geometry.rayPolygon(origin, dir, o.polygon);
        if (t != null && (best == null || t < best)) best = t;
      }
    }
    final std = math.max(cfg.rangeNoiseStd * nf, 0.005);
    // Yansıma hatası: yankı kaybolur veya yanlış mesafeden döner.
    if (rng.nextBool(cfg.missProbability)) {
      return UltrasonicMeasurement(range: null, rangeStd: std);
    }
    if (rng.nextBool(clampDouble(cfg.falseAlarmRate * nf, 0, 1))) {
      return UltrasonicMeasurement(
        range: rng.nextRange(cfg.minRange, cfg.maxRange),
        rangeStd: std,
      );
    }
    if (best == null || best > cfg.maxRange) {
      return UltrasonicMeasurement(range: null, rangeStd: std);
    }
    // Kör bölgenin altındaki engeller en küçük ölçüm sınırında doyar.
    final r = best < cfg.minRange
        ? cfg.minRange
        : math.max(cfg.minRange, best + rng.nextGaussian(std));
    return UltrasonicMeasurement(range: r, rangeStd: std);
  }

  /// Genel amaçlı nesne algılama modellerinin tanıdığı sınıflar. Duvar,
  /// bariyer ve koni gibi nesneler kamera modeli tarafından sınıflandırılmaz.
  static bool _cameraDetectable(ObjectClass c) =>
      c == ObjectClass.pedestrian ||
      c == ObjectClass.bicycle ||
      c == ObjectClass.motorcycle ||
      c == ObjectClass.car ||
      c == ObjectClass.truck ||
      c == ObjectClass.bus ||
      c == ObjectClass.animal;

  static ObjectClass _confuse(ObjectClass c) => switch (c) {
    ObjectClass.bicycle => ObjectClass.motorcycle,
    ObjectClass.motorcycle => ObjectClass.bicycle,
    ObjectClass.car => ObjectClass.truck,
    ObjectClass.truck => ObjectClass.bus,
    ObjectClass.bus => ObjectClass.truck,
    _ => c,
  };

  static List<SensorMeasurement> _camera(
    SensorConfiguration cfg,
    SimWorldView world,
    DeterministicRng rng,
    double nf,
  ) {
    final pose = _sensorWorldPose(cfg, world.ego);
    final origin = pose.position;
    final env = world.environment;
    final visibility =
        (0.3 + 0.7 * clampDouble(env.light, 0, 1)) *
        (1 - 0.6 * env.fog) *
        (1 - 0.25 * env.rain);
    final azStd = math.max(cfg.angleNoiseStd * nf, 0.003);
    final out = <SensorMeasurement>[];
    for (final o in world.objects) {
      if (!_cameraDetectable(o.objectClass)) continue;
      final rel = o.pose.position - origin;
      final range = rel.length;
      if (range < cfg.minRange || range > cfg.maxRange) continue;
      final az = angleDiff(rel.angle, pose.theta);
      if (az.abs() > cfg.fov / 2) continue;
      if (_occluded(origin, o.pose.position, world, o.id)) continue;
      if (rng.nextBool(cfg.missProbability)) continue;
      final frac = range / cfg.maxRange;
      final conf = clampDouble(
        0.92 * visibility * (1 - 0.5 * frac * frac) + rng.nextGaussian(0.04),
        0,
        0.99,
      );
      if (conf < 0.3) continue;
      final confused = rng.nextBool(
        clampDouble(0.04 * (2 - visibility) * nf, 0, 0.5),
      );
      out.add(
        CameraDetection(
          objectClass: confused ? _confuse(o.objectClass) : o.objectClass,
          confidence: conf,
          azimuth: az + rng.nextGaussian(azStd),
          azimuthStd: azStd,
        ),
      );
    }
    return out;
  }

  static ImuMeasurement _imu(
    SensorConfiguration cfg,
    SimWorldView world,
    DeterministicRng rng,
    double nf,
  ) {
    final ego = world.ego;
    final aStd = cfg.velocityNoiseStd * nf;
    final gStd = cfg.angleNoiseStd * nf;
    final yawRate = ego.yawRate + rng.nextGaussian(gStd);
    return ImuMeasurement(
      accelX: ego.acceleration + rng.nextGaussian(aStd),
      accelY: ego.speed * ego.yawRate + rng.nextGaussian(aStd),
      accelZ: 9.80665 + rng.nextGaussian(aStd),
      gyroZ: yawRate,
      yawRate: yawRate,
    );
  }

  static GpsMeasurement _gps(
    SensorConfiguration cfg,
    SimWorldView world,
    DeterministicRng rng,
    double nf,
  ) {
    final ego = world.ego;
    final posStd = cfg.rangeNoiseStd * nf;
    final velStd = cfg.velocityNoiseStd * nf;
    final p = ego.pose.toParent(cfg.pose.position);
    final speed = math.max(0.0, ego.speed.abs() + rng.nextGaussian(velStd));
    return GpsMeasurement(
      localX: p.x + rng.nextGaussian(posStd),
      localY: p.y + rng.nextGaussian(posStd),
      accuracy: posStd,
      speed: speed,
      // Araç dururken GNSS hareket yönü tanımsızdır.
      heading: ego.speed.abs() < 0.5
          ? null
          : normalizeAngle(
              (ego.speed < 0 ? ego.pose.theta + math.pi : ego.pose.theta) +
                  rng.nextGaussian(0.02),
            ),
    );
  }
}

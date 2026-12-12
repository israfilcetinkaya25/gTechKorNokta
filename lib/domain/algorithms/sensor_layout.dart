import 'dart:math' as math;

import '../../core/geometry/polygon.dart';
import '../../core/geometry/pose2.dart';
import '../../core/math/vec2.dart';
import '../models/enums.dart';
import '../models/sensor.dart';
import '../models/vehicle.dart';

/// Bir risk bölgesinin sensörlerce geometrik kapsanma oranı.
class ZoneCoverage {
  const ZoneCoverage({
    required this.zone,
    required this.samples,
    required this.covered,
  });

  final RiskZone zone;

  /// Bölge içinde denetlenen nokta sayısı.
  final int samples;

  /// En az bir etkin algılama sensörünün görüş alanına giren nokta sayısı.
  final int covered;

  /// Kapsanma oranı (0–1); bölgede örnek nokta yoksa null.
  double? get ratio => samples == 0 ? null : covered / samples;
}

/// Sensör yerleşimiyle ilgili saf hesaplar: yeni sensör şablonu, doğrulama
/// ve bölge kapsaması.
abstract final class SensorLayout {
  /// Yerleşim düzenleyicisinde eklenebilen sensör türleri.
  static const List<SensorType> addableTypes = [
    SensorType.radar,
    SensorType.ultrasonic,
    SensorType.lidar,
    SensorType.camera,
  ];

  /// Sensörün gövde dışına taşabileceği en büyük uzaklık (m); ayna veya
  /// braket üzerindeki montaj için pay.
  static const double mountMargin = 0.5;

  /// Yeni sensör için başlangıç değerleri. Gürültü ve kaçırma değerleri
  /// sanal sensör modelinin ÖRNEK değerleridir; belirli bir ürüne ait
  /// değildir.
  static SensorConfiguration template(
    SensorType type, {
    required String id,
    required String name,
    required double x,
    required double y,
    double yaw = 0,
  }) => switch (type) {
    SensorType.ultrasonic => SensorConfiguration(
      id: id,
      name: name,
      type: type,
      pose: SensorPose(x: x, y: y, z: 0.5, yaw: yaw),
      fov: 60 * math.pi / 180,
      minRange: 0.2,
      maxRange: 4.5,
      rateHz: 10,
      latency: 0.03,
      rangeNoiseStd: 0.02,
      missProbability: 0.02,
      falseAlarmRate: 0.01,
    ),
    SensorType.lidar => SensorConfiguration(
      id: id,
      name: name,
      type: type,
      pose: SensorPose(x: x, y: y, z: 1.2, yaw: yaw),
      fov: math.pi,
      minRange: 0.15,
      maxRange: 25,
      rateHz: 10,
      latency: 0.05,
      rangeNoiseStd: 0.03,
      missProbability: 0.01,
      beamCount: 121,
    ),
    SensorType.camera => SensorConfiguration(
      id: id,
      name: name,
      type: type,
      pose: SensorPose(x: x, y: y, z: 1.0, yaw: yaw),
      fov: math.pi / 2,
      minRange: 0.5,
      maxRange: 40,
      rateHz: 10,
      latency: 0.08,
      angleNoiseStd: 0.01,
      missProbability: 0.05,
    ),
    _ => SensorConfiguration(
      id: id,
      name: name,
      type: SensorType.radar,
      pose: SensorPose(x: x, y: y, z: 0.6, yaw: yaw),
      fov: 150 * math.pi / 180,
      minRange: 0.3,
      maxRange: 60,
      rateHz: 15,
      latency: 0.05,
      rangeNoiseStd: 0.15,
      angleNoiseStd: 0.0175,
      velocityNoiseStd: 0.15,
      missProbability: 0.05,
      falseAlarmRate: 0.02,
    ),
  };

  /// Türün arayüzde izin verilen en büyük menzili (m).
  static double maxRangeLimit(SensorType type) => switch (type) {
    SensorType.ultrasonic => 8,
    SensorType.tof => 8,
    SensorType.lidar => 100,
    SensorType.camera => 100,
    _ => 150,
  };

  /// Konumu, aracın gövdesi (+ montaj payı) içinde kalacak şekilde sınırlar.
  static Vec2 clampToVehicle(Vec2 p, VehicleGeometry g) => Vec2(
    p.x.clamp(g.rearX - mountMargin, g.frontX + mountMargin).toDouble(),
    p.y.clamp(-g.halfWidth - mountMargin, g.halfWidth + mountMargin).toDouble(),
  );

  /// Yerleşimdeki tutarsızlıklar; boş liste geçerli demektir. Dönen
  /// değerler arayüzde yerelleştirilen hata kodlarıdır
  /// (`kod:sensörKimliği`).
  static List<String> validate(
    List<SensorConfiguration> sensors,
    VehicleGeometry g,
  ) {
    final errors = <String>[];
    final ids = <String>{};
    for (final s in sensors) {
      if (!ids.add(s.id)) errors.add('duplicateId:${s.id}');
      if (s.name.trim().isEmpty) errors.add('emptyName:${s.id}');
      if (!s.isPerception) continue;
      final p = s.pose;
      final values = [p.x, p.y, p.z, p.yaw, s.fov, s.minRange, s.maxRange];
      if (values.any((v) => !v.isFinite)) {
        errors.add('invalidNumber:${s.id}');
        continue;
      }
      final inside = clampToVehicle(p.position, g);
      if ((inside - p.position).length > 1e-6) {
        errors.add('outsideVehicle:${s.id}');
      }
      if (p.z < 0 || p.z > math.max(g.height, 0) + mountMargin) {
        errors.add('heightOutOfRange:${s.id}');
      }
      if (s.fov <= 0 || s.fov > 2 * math.pi + 1e-9) {
        errors.add('fovOutOfRange:${s.id}');
      }
      if (s.maxRange <= 0 || s.minRange < 0 || s.minRange >= s.maxRange) {
        errors.add('rangeOutOfRange:${s.id}');
      }
      if (s.rateHz <= 0) errors.add('rateOutOfRange:${s.id}');
    }
    return errors;
  }

  /// Etkin her risk bölgesinin, etkin algılama sensörlerinin görüş alanına
  /// giren oranı.
  ///
  /// Hesap yalnızca GEOMETRİKTİR: sensörün konumu, yönü, görüş açısı ve
  /// menzili kullanılır. Aracın kendi gövdesinin veya treylerin görüşü
  /// kapatması, sensörün düşey açısı ve gerçek algılama başarımı hesaba
  /// katılmaz. Treylere bağlı bölgeler treyler düz konumdayken
  /// değerlendirilir.
  static List<ZoneCoverage> zoneCoverage(
    VehicleProfile profile, {
    double step = 0.25,
  }) {
    final sensors = [
      for (final s in profile.sensors)
        if (s.enabled && s.isPerception) s,
    ];
    final out = <ZoneCoverage>[];
    for (final zone in profile.zones) {
      if (!zone.enabled || zone.polygon.length < 3) continue;
      final trailer = profile.geometry.trailer;
      // Treyler bölgeleri treyler çerçevesindedir; araç çerçevesine taşınır.
      final polygon = zone.attachedToTrailer && trailer != null
          ? Geometry.transform(zone.polygon, Pose2(trailer.hitchX, 0, 0))
          : zone.polygon;
      var xMin = double.infinity, xMax = double.negativeInfinity;
      var yMin = double.infinity, yMax = double.negativeInfinity;
      for (final p in polygon) {
        xMin = math.min(xMin, p.x);
        xMax = math.max(xMax, p.x);
        yMin = math.min(yMin, p.y);
        yMax = math.max(yMax, p.y);
      }
      var samples = 0;
      var covered = 0;
      for (var x = xMin + step / 2; x < xMax; x += step) {
        for (var y = yMin + step / 2; y < yMax; y += step) {
          final p = Vec2(x, y);
          if (!Geometry.containsPoint(polygon, p)) continue;
          samples++;
          if (sensors.any((s) => s.covers(p))) covered++;
        }
      }
      out.add(ZoneCoverage(zone: zone, samples: samples, covered: covered));
    }
    return out;
  }
}

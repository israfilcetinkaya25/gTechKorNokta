import '../../core/math/vec2.dart';
import '../models/enums.dart';
import '../models/sensor.dart';
import '../models/vehicle.dart';
import 'sensor_layout.dart';
import 'vehicle_defaults.dart';

/// Sekiz yönlü kaba bakış yönü (araç çerçevesinde).
enum FacingDirection {
  forward,
  forwardLeft,
  left,
  rearLeft,
  rear,
  rearRight,
  right,
  forwardRight,
}

/// Tek bir sensör için montaj önerisi.
///
/// Değerler, araç profilinin ölçülerinden türetilen ÖRNEK yerleşimdir;
/// belirli bir araç veya ürün için doğrulanmış montaj talimatı değildir.
class MountingRecommendation {
  const MountingRecommendation({
    required this.sensor,
    required this.fromRearEnd,
    required this.fromFrontEnd,
    required this.fromCenterline,
    required this.outsideBody,
    required this.facing,
    required this.zones,
  });

  /// Önerilen sensör yapılandırması (konum, yön, görüş açısı, menzil).
  final SensorConfiguration sensor;

  /// Aracın arka ucundan ileriye doğru uzaklık (m); negatifse arka ucun
  /// gerisindedir.
  final double fromRearEnd;

  /// Aracın ön ucundan geriye doğru uzaklık (m).
  final double fromFrontEnd;

  /// Orta eksenden uzaklık (m); sol pozitif.
  final double fromCenterline;

  /// Sensörün gövde kenarından dışarı taşması (m); gövde içindeyse 0.
  /// Ayna veya braket üzerine montaj anlamına gelir.
  final double outsideBody;

  final FacingDirection facing;

  /// Bu sensörün tek başına anlamlı ölçüde (≥ %20) kapsadığı bölgeler ve
  /// geometrik kapsama oranları.
  final List<ZoneCoverage> zones;

  /// Arka uca mı ön uca mı daha yakın.
  bool get nearerRear => fromRearEnd <= fromFrontEnd;
}

/// Araç türüne ve ölçülerine göre sensör montaj önerileri.
abstract final class MountingGuide {
  /// Bir bölgenin öneride anılması için gereken en küçük kapsama oranı.
  static const double minZoneRatio = 0.2;

  static FacingDirection facingOf(double yaw) {
    final deg = radToDeg(normalizeAngle(yaw));
    // 45°'lik dilimler, dilim merkezleri 0°, 45°, 90° … üzerindedir.
    final index = ((deg + 360 + 22.5) ~/ 45) % 8;
    return FacingDirection.values[index];
  }

  /// Profilin türü ve ölçüleri için önerilen yerleşim (otomatik yerleşim).
  static List<SensorConfiguration> recommendedSensors(VehicleProfile p) =>
      VehicleDefaults.sensors(p.type, p.geometry);

  /// Önerilen yerleşimdeki her algılama sensörü için montaj bilgisi.
  static List<MountingRecommendation> recommendations(VehicleProfile p) {
    final g = p.geometry;
    final out = <MountingRecommendation>[];
    for (final s in recommendedSensors(p)) {
      if (!s.isPerception) continue;
      final alone = SensorLayout.zoneCoverage(p.copyWith(sensors: [s]));
      final overY = s.pose.y.abs() - g.halfWidth;
      out.add(
        MountingRecommendation(
          sensor: s,
          fromRearEnd: s.pose.x - g.rearX,
          fromFrontEnd: g.frontX - s.pose.x,
          fromCenterline: s.pose.y,
          outsideBody: overY > 1e-6 ? overY : 0,
          facing: facingOf(s.pose.yaw),
          zones: [
            for (final c in alone)
              if ((c.ratio ?? 0) >= minZoneRatio) c,
          ],
        ),
      );
    }
    return out;
  }

  /// Önerilen yerleşimin bütün sensörleriyle bölge kapsaması.
  static List<ZoneCoverage> recommendedCoverage(VehicleProfile p) =>
      SensorLayout.zoneCoverage(p.copyWith(sensors: recommendedSensors(p)));

  /// Önerilen yerleşimde yer alan sensör türleri (tür başına genel
  /// yönergeleri göstermek için), sabit sırada.
  static List<SensorType> sensorTypes(VehicleProfile p) {
    final present = {
      for (final s in recommendedSensors(p))
        if (s.isPerception) s.type,
    };
    return [
      for (final t in SensorLayout.addableTypes)
        if (present.contains(t)) t,
    ];
  }
}

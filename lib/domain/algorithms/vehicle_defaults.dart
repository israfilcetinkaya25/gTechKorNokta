import 'dart:math' as math;

import '../../core/geometry/polygon.dart';
import '../models/enums.dart';
import '../models/sensor.dart';
import '../models/vehicle.dart';

/// Araç geometrisinden varsayılan risk bölgeleri ve sensör yerleşimi türetir.
///
/// Bölgeler sabit çizim değildir: bütün köşeler araç ölçülerinden hesaplanır,
/// bu yüzden ölçüler değişince bölgeler de değişir. Buradaki oranlar
/// TEMSİLÎDİR; gerçek bir aracın görüş alanı ölçülerek doğrulanmamıştır.
abstract final class VehicleDefaults {
  static bool _isLongVehicle(VehicleType t) =>
      t == VehicleType.truck ||
      t == VehicleType.bus ||
      t == VehicleType.tractor ||
      t == VehicleType.tractorTrailer ||
      t == VehicleType.constructionMachine;

  /// Sürücünün yan aynasının yaklaşık X konumu.
  static double mirrorX(VehicleType type, VehicleGeometry g) =>
      _isLongVehicle(type) ? g.frontX - 1.0 : g.wheelbase * 0.75;

  static List<RiskZone> zones(VehicleType type, VehicleGeometry g) {
    final hw = g.halfWidth;
    final long = _isLongVehicle(type);
    final mx = mirrorX(type, g);
    final zones = <RiskZone>[];

    if (type == VehicleType.motorcycle) {
      zones
        ..add(
          RiskZone(
            id: 'bs_left',
            kind: ZoneKind.blindSpot,
            side: ZoneSide.left,
            polygon: Geometry.rect(g.rearX - 6, 0.2, hw, hw + 3.2),
          ),
        )
        ..add(
          RiskZone(
            id: 'bs_right',
            kind: ZoneKind.blindSpot,
            side: ZoneSide.right,
            polygon: Geometry.rect(g.rearX - 6, 0.2, -hw - 3.2, -hw - 0.3),
          ),
        )
        ..add(
          RiskZone(
            id: 'rear',
            kind: ZoneKind.maneuver,
            side: ZoneSide.rear,
            polygon: Geometry.rect(g.rearX - 3, g.rearX, -hw - 0.4, hw + 0.4),
          ),
        );
      return zones;
    }

    final machine = type == VehicleType.constructionMachine;
    final sideDepthLeft = machine ? 3.0 : 3.5;
    final sideDepthRight = long ? 4.0 : 3.5;
    final leftFront = machine ? g.frontX + 1.0 : mx;
    // Uzun araçlarda sağ ön köşe de sürücü tarafından görülemez.
    final rightFront = long ? g.frontX + 2.0 : mx;
    final behind = long ? 6.0 : 5.0;

    zones
      ..add(
        RiskZone(
          id: 'bs_left',
          kind: ZoneKind.blindSpot,
          side: ZoneSide.left,
          polygon: Geometry.rect(
            g.rearX - behind,
            leftFront,
            hw,
            hw + sideDepthLeft,
          ),
        ),
      )
      ..add(
        RiskZone(
          id: 'bs_right',
          kind: ZoneKind.blindSpot,
          side: ZoneSide.right,
          polygon: Geometry.rect(
            g.rearX - behind,
            rightFront,
            -hw - sideDepthRight,
            -hw,
          ),
        ),
      )
      ..add(
        RiskZone(
          id: 'front',
          kind: ZoneKind.maneuver,
          side: ZoneSide.front,
          polygon: Geometry.rect(
            g.frontX,
            g.frontX + (long ? 4.0 : 3.0),
            -hw - (long ? 1.0 : 0.5),
            hw + (long ? 1.0 : 0.5),
          ),
        ),
      )
      ..add(
        RiskZone(
          id: 'rear',
          kind: ZoneKind.maneuver,
          side: ZoneSide.rear,
          polygon: Geometry.rect(
            g.rearX - (long ? 6.0 : 4.0),
            g.rearX,
            -hw - 0.6,
            hw + 0.6,
          ),
        ),
      );

    if (!machine) {
      zones
        ..add(
          RiskZone(
            id: 'warn_left',
            kind: ZoneKind.warning,
            side: ZoneSide.left,
            polygon: Geometry.rect(
              g.rearX - 50,
              g.rearX - behind,
              hw,
              hw + sideDepthLeft,
            ),
          ),
        )
        ..add(
          RiskZone(
            id: 'warn_right',
            kind: ZoneKind.warning,
            side: ZoneSide.right,
            polygon: Geometry.rect(
              g.rearX - 50,
              g.rearX - behind,
              -hw - sideDepthRight,
              -hw,
            ),
          ),
        );
    }

    final t = g.trailer;
    if (t != null) {
      final thw = t.width / 2;
      final tRear = -(t.length - t.frontOverhang);
      zones
        ..add(
          RiskZone(
            id: 'trailer_left',
            kind: ZoneKind.blindSpot,
            side: ZoneSide.left,
            attachedToTrailer: true,
            polygon: Geometry.rect(tRear - 3, t.frontOverhang, thw, thw + 3.5),
          ),
        )
        ..add(
          RiskZone(
            id: 'trailer_right',
            kind: ZoneKind.blindSpot,
            side: ZoneSide.right,
            attachedToTrailer: true,
            polygon: Geometry.rect(
              tRear - 3,
              t.frontOverhang,
              -thw - 4.0,
              -thw,
            ),
          ),
        )
        ..add(
          RiskZone(
            id: 'trailer_rear',
            kind: ZoneKind.maneuver,
            side: ZoneSide.rear,
            attachedToTrailer: true,
            polygon: Geometry.rect(tRear - 6, tRear, -thw - 0.6, thw + 0.6),
          ),
        );
    }
    return zones;
  }

  static SensorConfiguration _radar(
    String id,
    String name,
    double x,
    double y,
    double yawDeg, {
    double fovDeg = 150,
    double maxRange = 60,
  }) => SensorConfiguration(
    id: id,
    name: name,
    type: SensorType.radar,
    pose: SensorPose(x: x, y: y, z: 0.6, yaw: yawDeg * math.pi / 180),
    fov: fovDeg * math.pi / 180,
    minRange: 0.3,
    maxRange: maxRange,
    rateHz: 15,
    latency: 0.05,
    rangeNoiseStd: 0.15,
    angleNoiseStd: 0.0175,
    velocityNoiseStd: 0.15,
    missProbability: 0.05,
    falseAlarmRate: 0.02,
  );

  static SensorConfiguration _ultrasonic(
    String id,
    String name,
    double x,
    double y,
    double yawDeg,
  ) => SensorConfiguration(
    id: id,
    name: name,
    type: SensorType.ultrasonic,
    pose: SensorPose(x: x, y: y, z: 0.5, yaw: yawDeg * math.pi / 180),
    fov: 60 * math.pi / 180,
    minRange: 0.2,
    maxRange: 4.5,
    rateHz: 10,
    latency: 0.03,
    rangeNoiseStd: 0.02,
    missProbability: 0.02,
    falseAlarmRate: 0.01,
  );

  static SensorConfiguration _camera(
    String id,
    String name,
    double x,
    double y,
    double yawDeg, {
    double fovDeg = 90,
    double z = 1.0,
  }) => SensorConfiguration(
    id: id,
    name: name,
    type: SensorType.camera,
    pose: SensorPose(x: x, y: y, z: z, yaw: yawDeg * math.pi / 180),
    fov: fovDeg * math.pi / 180,
    minRange: 0.5,
    maxRange: 40,
    rateHz: 10,
    latency: 0.08,
    angleNoiseStd: 0.01,
    missProbability: 0.05,
  );

  static SensorConfiguration _lidar(
    String id,
    String name,
    double x,
    double y,
    double yawDeg, {
    double fovDeg = 180,
    double maxRange = 25,
    int beams = 121,
  }) => SensorConfiguration(
    id: id,
    name: name,
    type: SensorType.lidar,
    pose: SensorPose(x: x, y: y, z: 1.2, yaw: yawDeg * math.pi / 180),
    fov: fovDeg * math.pi / 180,
    minRange: 0.15,
    maxRange: maxRange,
    rateHz: 10,
    latency: 0.05,
    rangeNoiseStd: 0.03,
    missProbability: 0.01,
    beamCount: beams,
  );

  /// Araç hareketini ölçen (çevreyi algılamayan) sensörler.
  static List<SensorConfiguration> _egoSensors(VehicleGeometry g) => [
    SensorConfiguration(
      id: 'imu',
      name: 'IMU',
      type: SensorType.imu,
      pose: SensorPose(x: g.wheelbase / 2, y: 0, z: 0.5),
      rateHz: 50,
      angleNoiseStd: 0.004,
      velocityNoiseStd: 0.05,
    ),
    SensorConfiguration(
      id: 'gps',
      name: 'GPS',
      type: SensorType.gps,
      pose: SensorPose(x: g.wheelbase / 2, y: 0, z: g.height),
      rateHz: 5,
      latency: 0.1,
      rangeNoiseStd: 1.5,
      velocityNoiseStd: 0.2,
    ),
    const SensorConfiguration(
      id: 'wheel_speed',
      name: 'Tekerlek hızı',
      type: SensorType.wheelSpeed,
      pose: SensorPose(x: 0, y: 0, z: 0.3),
      rateHz: 50,
      velocityNoiseStd: 0.05,
    ),
    SensorConfiguration(
      id: 'steering',
      name: 'Direksiyon açısı',
      type: SensorType.steeringAngle,
      pose: SensorPose(x: g.wheelbase, y: 0, z: 0.8),
      rateHz: 50,
      angleNoiseStd: 0.005,
    ),
    if (g.trailer != null)
      SensorConfiguration(
        id: 'articulation',
        name: 'Mafsal açısı',
        type: SensorType.articulationAngle,
        pose: SensorPose(x: g.trailer!.hitchX, y: 0, z: 1.2),
        rateHz: 20,
        angleNoiseStd: 0.01,
      ),
  ];

  /// Varsayılan sanal sensör yerleşimi. Bütün sensörler simülasyon
  /// kaynağıdır; fiziksel bir sensörün varlığını ifade etmez.
  static List<SensorConfiguration> sensors(
    VehicleType type,
    VehicleGeometry g,
  ) {
    final hw = g.halfWidth;
    final long = _isLongVehicle(type);
    final mx = mirrorX(type, g);
    final hasTrailer = g.trailer != null;
    final list = <SensorConfiguration>[
      if (hasTrailer) ...[
        // Treyler çekicinin arkasını kapattığı için yan radarlar kabin
        // yanlarına, geriye bakacak şekilde yerleştirilir.
        _radar('radar_rl', 'Sol yan radar', mx, hw + 0.1, 150),
        _radar('radar_rr', 'Sağ yan radar', mx, -hw - 0.1, -150),
      ] else ...[
        _radar('radar_rl', 'Arka sol radar', g.rearX + 0.2, hw - 0.05, 105),
        _radar('radar_rr', 'Arka sağ radar', g.rearX + 0.2, -hw + 0.05, -105),
      ],
    ];

    if (type == VehicleType.motorcycle) {
      list.add(
        _camera('cam_rear', 'Arka kamera', g.rearX, 0, 180, fovDeg: 120),
      );
      return [...list, ..._egoSensors(g)];
    }

    list
      ..add(_camera('cam_left', 'Sol yan kamera', mx, hw, 160))
      ..add(_camera('cam_right', 'Sağ yan kamera', mx, -hw, -160))
      ..add(
        _ultrasonic('us_front_l', 'Ön sol ultrasonik', g.frontX, hw * 0.6, 0),
      )
      ..add(
        _ultrasonic('us_front_r', 'Ön sağ ultrasonik', g.frontX, -hw * 0.6, 0),
      );

    // Treyler varken çekicinin arka ultrasonikleri treylerin altında kalır.
    if (!hasTrailer) {
      list
        ..add(
          _ultrasonic(
            'us_rear_l',
            'Arka sol ultrasonik',
            g.rearX,
            hw * 0.6,
            180,
          ),
        )
        ..add(_ultrasonic('us_rear_c', 'Arka orta ultrasonik', g.rearX, 0, 180))
        ..add(
          _ultrasonic(
            'us_rear_r',
            'Arka sağ ultrasonik',
            g.rearX,
            -hw * 0.6,
            180,
          ),
        );
    }

    if (long) {
      list
        ..add(
          _radar(
            'radar_fr',
            'Ön sağ radar',
            g.frontX - 0.3,
            -hw + 0.05,
            -80,
            maxRange: 30,
          ),
        )
        ..add(
          _radar(
            'radar_fl',
            'Ön sol radar',
            g.frontX - 0.3,
            hw - 0.05,
            80,
            maxRange: 30,
          ),
        )
        ..add(
          _lidar(
            'lidar_right',
            'Sağ yan LiDAR',
            hasTrailer ? mx : (g.frontX + g.rearX) / 2,
            -hw - 0.05,
            -90,
          ),
        )
        ..add(
          _camera(
            'cam_front',
            'Ön yakın kamera',
            g.frontX,
            0,
            0,
            fovDeg: 120,
            z: 2.0,
          ),
        );
    }
    return [...list, ..._egoSensors(g)];
  }

  /// Geometriden profil oluşturur (bölgeler ve sensörler otomatik).
  static VehicleProfile profile({
    required String id,
    required String name,
    required VehicleType type,
    required VehicleGeometry geometry,
    String brand = '',
    String model = '',
    bool builtIn = false,
    DataQuality dataQuality = DataQuality.sample,
  }) => VehicleProfile(
    id: id,
    name: name,
    brand: brand,
    model: model,
    type: type,
    geometry: geometry,
    sensors: sensors(type, geometry),
    zones: zones(type, geometry),
    builtIn: builtIn,
    dataQuality: dataQuality,
  );

  /// Geometri veya tür değiştiğinde, otomatik olarak işaretli bölge ve
  /// sensörleri yeniden türetir. Elle düzenlenmiş olanlara dokunmaz.
  static VehicleProfile regenerate(VehicleProfile p) => p.copyWith(
    zones: p.autoZones ? zones(p.type, p.geometry) : p.zones,
    sensors: p.autoSensors ? sensors(p.type, p.geometry) : p.sensors,
  );

  static const String defaultProfileId = 'builtin_car';

  /// Uygulamayla gelen hazır profiller. Bütün ölçüler ÖRNEK değerlerdir;
  /// belirli bir marka/modele ait doğrulanmış veri değildir.
  static List<VehicleProfile> builtInProfiles() {
    VehicleProfile make(
      String id,
      String name,
      VehicleType type,
      VehicleGeometry g,
    ) => profile(id: id, name: name, type: type, geometry: g, builtIn: true);

    const tractorGeometry = VehicleGeometry(
      length: 6.0,
      width: 2.5,
      height: 3.8,
      wheelbase: 3.6,
      frontOverhang: 1.4,
      rearOverhang: 1.0,
      minTurnRadius: 7.5,
    );

    return [
      make(
        defaultProfileId,
        'Örnek Otomobil',
        VehicleType.car,
        const VehicleGeometry(
          length: 4.5,
          width: 1.8,
          height: 1.45,
          wheelbase: 2.7,
          frontOverhang: 0.9,
          rearOverhang: 0.9,
          minTurnRadius: 5.3,
        ),
      ),
      make(
        'builtin_motorcycle',
        'Örnek Motosiklet',
        VehicleType.motorcycle,
        const VehicleGeometry(
          length: 2.1,
          width: 0.8,
          height: 1.2,
          wheelbase: 1.45,
          frontOverhang: 0.3,
          rearOverhang: 0.35,
          minTurnRadius: 2.8,
        ),
      ),
      make(
        'builtin_minibus',
        'Örnek Minibüs',
        VehicleType.minibus,
        const VehicleGeometry(
          length: 6.0,
          width: 2.0,
          height: 2.6,
          wheelbase: 3.7,
          frontOverhang: 1.0,
          rearOverhang: 1.3,
          minTurnRadius: 6.5,
        ),
      ),
      make(
        'builtin_panelvan',
        'Örnek Panelvan',
        VehicleType.panelVan,
        const VehicleGeometry(
          length: 5.4,
          width: 2.0,
          height: 2.5,
          wheelbase: 3.3,
          frontOverhang: 1.0,
          rearOverhang: 1.1,
          minTurnRadius: 6.2,
        ),
      ),
      make(
        'builtin_pickup',
        'Örnek Kamyonet',
        VehicleType.pickup,
        const VehicleGeometry(
          length: 5.3,
          width: 1.85,
          height: 1.8,
          wheelbase: 3.1,
          frontOverhang: 0.95,
          rearOverhang: 1.25,
          minTurnRadius: 6.3,
        ),
      ),
      make(
        'builtin_truck',
        'Örnek Kamyon',
        VehicleType.truck,
        const VehicleGeometry(
          length: 9.0,
          width: 2.5,
          height: 3.6,
          wheelbase: 5.2,
          frontOverhang: 1.4,
          rearOverhang: 2.4,
          minTurnRadius: 9.5,
        ),
      ),
      make(
        'builtin_bus',
        'Örnek Otobüs',
        VehicleType.bus,
        const VehicleGeometry(
          length: 12.0,
          width: 2.55,
          height: 3.2,
          wheelbase: 6.0,
          frontOverhang: 2.7,
          rearOverhang: 3.3,
          minTurnRadius: 11.0,
        ),
      ),
      make(
        'builtin_tractor',
        'Örnek Çekici',
        VehicleType.tractor,
        tractorGeometry,
      ),
      make(
        'builtin_tractor_trailer',
        'Örnek Treylerli Araç',
        VehicleType.tractorTrailer,
        tractorGeometry.copyWith(
          trailer: const TrailerGeometry(
            length: 13.6,
            width: 2.55,
            hitchX: 0.5,
            kingpinToAxle: 7.7,
            frontOverhang: 1.6,
          ),
        ),
      ),
      make(
        'builtin_machine',
        'Örnek İş Makinesi',
        VehicleType.constructionMachine,
        const VehicleGeometry(
          length: 7.5,
          width: 2.6,
          height: 3.3,
          wheelbase: 3.2,
          frontOverhang: 2.6,
          rearOverhang: 1.7,
          minTurnRadius: 6.5,
        ),
      ),
    ];
  }
}

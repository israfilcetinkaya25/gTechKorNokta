import 'dart:math' as math;

import '../../core/geometry/pose2.dart';
import '../../core/math/vec2.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/objects.dart';
import '../../domain/models/scenario.dart';

/// Uygulamayla gelen hazır test senaryoları.
///
/// Sahne düzeni: araç orijinde, +X yönüne bakar; şerit genişliği 3,5 m,
/// aracın şeridi Y = 0, sol şerit Y = +3,5, sağ şerit Y = −3,5.
/// Bütün senaryolar sabit tohumludur ve tekrar çalıştırıldığında aynı sensör
/// girdilerini üretir.
abstract final class ScenarioLibrary {
  static const double _cruise = 13.9; // 50 km/h
  static const double _lane = 3.5;

  static SimulationObject _vehicle(
    String id,
    ObjectClass c,
    double x,
    double y,
    double speed, {
    double heading = 0,
    double activeFrom = 0,
  }) => SimulationObject.ofClass(
    id: id,
    objectClass: c,
    pose: Pose2(x, y, heading),
    speed: speed,
    activeFrom: activeFrom,
  );

  static SimulationObject _static(
    String id,
    ObjectClass c,
    double x,
    double y, {
    double heading = 0,
    double? length,
    double? width,
  }) => SimulationObject.ofClass(
    id: id,
    objectClass: c,
    pose: Pose2(x, y, heading),
    length: length,
    width: width,
  );

  static List<SimulationScenario> all() => [
    rightMotorcycle(),
    leftCar(),
    truckCyclist(),
    busRightTurn(),
    reverseManeuver(),
    parkingObstacle(),
    laneChange(),
    narrowPassage(),
    multipleObjects(),
    staticFalseRisk(),
    sensorDisconnect(),
    radarNoise(),
    lowLight(),
    rainFog(),
    cameraBlocked(),
    gpsOutage(),
    highRelativeSpeed(),
    profileChange(),
    tractorTrailer(),
    customTemplate(),
  ];

  static SimulationScenario? byId(String id) {
    for (final s in all()) {
      if (s.id == id) return s;
    }
    return null;
  }

  static const String defaultScenarioId = 'right_motorcycle';

  /// 1) Sağ kör noktaya motosiklet yaklaşması.
  static SimulationScenario rightMotorcycle() => SimulationScenario(
    id: defaultScenarioId,
    name: 'Sağ kör noktaya motosiklet yaklaşması',
    description:
        'Araç 50 km/h ile düz ilerlerken sağ şeritten bir motosiklet '
        'yaklaşır ve kör noktadan geçer.',
    seed: 1001,
    duration: 14,
    egoInitialSpeed: _cruise,
    egoCommands: const [EgoCommand(time: 0, targetSpeed: _cruise)],
    objects: [_vehicle('moto', ObjectClass.motorcycle, -40, -_lane, 19.4)],
    builtIn: true,
    expectHazard: true,
    expectedSide: ZoneSide.right,
  );

  /// 2) Sol kör noktaya otomobil yaklaşması.
  static SimulationScenario leftCar() => SimulationScenario(
    id: 'left_car',
    name: 'Sol kör noktaya otomobil yaklaşması',
    description:
        'Sol şeritten bir otomobil yaklaşırken sürücü sola sinyal verir.',
    seed: 1002,
    duration: 14,
    egoInitialSpeed: _cruise,
    egoCommands: const [
      EgoCommand(time: 0, targetSpeed: _cruise),
      EgoCommand(time: 5, indicator: TurnIndicator.left),
      EgoCommand(time: 10, indicator: TurnIndicator.none),
    ],
    objects: [_vehicle('car', ObjectClass.car, -35, _lane, 18)],
    builtIn: true,
    expectHazard: true,
    expectedSide: ZoneSide.left,
  );

  /// 3) Kamyonun sağında bisikletli bulunması.
  static SimulationScenario truckCyclist() => SimulationScenario(
    id: 'truck_cyclist',
    name: 'Kamyonun sağında bisikletli',
    description:
        'Kamyon düşük hızda ilerlerken sağ yanında aynı hızda bir '
        'bisikletli bulunur.',
    seed: 1003,
    duration: 12,
    egoInitialSpeed: 5,
    egoCommands: const [EgoCommand(time: 0, targetSpeed: 5)],
    objects: [_vehicle('bike', ObjectClass.bicycle, 3, -2.6, 5)],
    vehicleProfileId: 'builtin_truck',
    builtIn: true,
    expectHazard: true,
    expectedSide: ZoneSide.right,
  );

  /// 4) Otobüsün sağa dönüşü.
  static SimulationScenario busRightTurn() => SimulationScenario(
    id: 'bus_right_turn',
    name: 'Otobüsün sağa dönüşü',
    description:
        'Otobüs sağa dönerken sağ yanından düz ilerleyen bir bisikletli '
        'dönüş alanına girer.',
    seed: 1004,
    duration: 12,
    egoInitialSpeed: 4,
    environment: const Environment(layout: RoadLayoutType.intersection),
    egoCommands: const [
      EgoCommand(time: 0, targetSpeed: 4),
      EgoCommand(time: 2.5, indicator: TurnIndicator.right),
      EgoCommand(time: 4, steerAngle: -0.4),
      EgoCommand(time: 9.5, steerAngle: 0, indicator: TurnIndicator.none),
    ],
    objects: [_vehicle('bike', ObjectClass.bicycle, -4, -2.5, 5)],
    vehicleProfileId: 'builtin_bus',
    builtIn: true,
    expectHazard: true,
    expectedSide: ZoneSide.right,
  );

  /// 5) Aracın geri manevrası.
  static SimulationScenario reverseManeuver() => SimulationScenario(
    id: 'reverse_maneuver',
    name: 'Geri manevra',
    description:
        'Araç geri giderken arkasından bir yaya karşıdan karşıya geçer.',
    seed: 1005,
    duration: 9,
    environment: const Environment(layout: RoadLayoutType.parkingLot),
    egoCommands: const [
      EgoCommand(time: 1, targetSpeed: -1.5, acceleration: 1.0),
      EgoCommand(time: 6.5, targetSpeed: 0, acceleration: 2.5),
    ],
    objects: [
      _vehicle(
        'ped',
        ObjectClass.pedestrian,
        -8,
        -6,
        1.2,
        heading: math.pi / 2,
      ),
    ],
    builtIn: true,
    expectHazard: true,
    expectedSide: ZoneSide.rear,
  );

  /// 6) Park alanında sabit engel.
  static SimulationScenario parkingObstacle() => SimulationScenario(
    id: 'parking_obstacle',
    name: 'Park alanında sabit engel',
    description: 'Araç geri park ederken arkasında sabit bir engel bulunur.',
    seed: 1006,
    duration: 9,
    environment: const Environment(layout: RoadLayoutType.parkingLot),
    egoCommands: const [
      EgoCommand(time: 1, targetSpeed: -1.0, acceleration: 1.0),
      EgoCommand(time: 5.5, targetSpeed: 0, acceleration: 2.0),
    ],
    objects: [_static('obstacle', ObjectClass.staticObstacle, -7.5, 0.2)],
    builtIn: true,
    expectHazard: true,
    expectedSide: ZoneSide.rear,
  );

  /// 7) Şerit değiştirme.
  static SimulationScenario laneChange() => SimulationScenario(
    id: 'lane_change',
    name: 'Şerit değiştirme',
    description:
        'Sağ şeritte aynı hızda bir otomobil varken sürücü sağa sinyal '
        'verip şerit değiştirmeye başlar.',
    seed: 1007,
    duration: 11,
    egoInitialSpeed: _cruise,
    egoCommands: const [
      EgoCommand(time: 0, targetSpeed: _cruise),
      EgoCommand(time: 3, indicator: TurnIndicator.right),
      EgoCommand(time: 5.5, steerAngle: -0.012),
      EgoCommand(time: 6.5, steerAngle: 0.012),
      EgoCommand(time: 7.5, steerAngle: 0, indicator: TurnIndicator.none),
    ],
    objects: [_vehicle('car', ObjectClass.car, -5.5, -_lane, _cruise)],
    builtIn: true,
    expectHazard: true,
    expectedSide: ZoneSide.right,
  );

  /// 8) Dar alandan geçiş.
  static SimulationScenario narrowPassage() => SimulationScenario(
    id: 'narrow_passage',
    name: 'Dar alandan geçiş',
    description: 'Araç iki bariyer arasındaki dar bir geçitten ilerler.',
    seed: 1008,
    duration: 10,
    environment: const Environment(layout: RoadLayoutType.none),
    egoInitialSpeed: 3,
    egoCommands: const [EgoCommand(time: 0, targetSpeed: 3)],
    objects: [
      _static('barrier_l1', ObjectClass.barrier, 12, 1.8),
      _static('barrier_l2', ObjectClass.barrier, 16, 1.8),
      _static('barrier_r1', ObjectClass.barrier, 12, -1.8),
      _static('barrier_r2', ObjectClass.barrier, 16, -1.8),
    ],
    builtIn: true,
    expectHazard: true,
  );

  /// 9) Birden fazla nesnenin yaklaşması.
  static SimulationScenario multipleObjects() => SimulationScenario(
    id: 'multiple_objects',
    name: 'Birden fazla nesnenin yaklaşması',
    description:
        'Sağdan motosiklet, soldan otomobil yaklaşır; kaldırımda duran bir '
        'yaya bulunur.',
    seed: 1009,
    duration: 14,
    egoInitialSpeed: _cruise,
    egoCommands: const [EgoCommand(time: 0, targetSpeed: _cruise)],
    objects: [
      _vehicle('moto', ObjectClass.motorcycle, -45, -_lane, 20),
      _vehicle('car', ObjectClass.car, -30, _lane, 17),
      _vehicle('truck', ObjectClass.truck, -70, _lane, 16),
      _static('ped', ObjectClass.pedestrian, 60, -7.5),
    ],
    builtIn: true,
    expectHazard: true,
  );

  /// 10) Sabit nesnenin yanlış risk oluşturması.
  static SimulationScenario staticFalseRisk() => SimulationScenario(
    id: 'static_false_risk',
    name: 'Sabit nesne yanlış risk denetimi',
    description:
        'Yol kenarında duran sabit nesnelerin yanından geçilir. Tehlike '
        'uyarısı ÜRETİLMEMESİ beklenir.',
    seed: 1010,
    duration: 10,
    egoInitialSpeed: _cruise,
    egoCommands: const [EgoCommand(time: 0, targetSpeed: _cruise)],
    objects: [
      _static('pole1', ObjectClass.staticObstacle, 30, -7.2),
      _static('parked', ObjectClass.car, 55, -7.4),
      _static('pole2', ObjectClass.staticObstacle, 80, -7.2),
      _static('cone', ObjectClass.trafficCone, 100, 7.0),
    ],
    builtIn: true,
    expectHazard: false,
  );

  /// 11) Sensör bağlantısının kesilmesi.
  static SimulationScenario sensorDisconnect() => rightMotorcycle().copyWith(
    id: 'sensor_disconnect',
    name: 'Sensör bağlantısının kesilmesi',
    description:
        'Arka sağ radarın bağlantısı 3–9. saniyeler arasında kesilir. '
        'Sistemin "sensör arızası" bildirmesi beklenir.',
    seed: 1011,
    clearExpectation: true,
    expectSensorFault: true,
    faults: const [
      FaultInjection(
        kind: FaultKind.disconnect,
        sensorId: 'radar_rr',
        start: 3,
        end: 9,
      ),
    ],
  );

  /// 12) Radar ölçüm gürültüsü.
  static SimulationScenario radarNoise() => leftCar().copyWith(
    id: 'radar_noise',
    name: 'Radar ölçüm gürültüsü',
    description:
        'Bütün radarların ölçüm gürültüsü 4 katına çıkarılır; takibin '
        'kararlılığı gözlenir.',
    seed: 1012,
    faults: const [
      FaultInjection(
        kind: FaultKind.noiseBoost,
        sensorType: SensorType.radar,
        start: 0,
        end: 60,
        factor: 4,
      ),
    ],
  );

  /// 13) Düşük ışık koşulu.
  static SimulationScenario lowLight() => rightMotorcycle().copyWith(
    id: 'low_light',
    name: 'Düşük ışık koşulu',
    description:
        'Ortam ışığı düşüktür; kamera sınıflandırma güveni azalır, radar '
        'ölçümleri etkilenmez (temsilî model).',
    seed: 1013,
    environment: const Environment(light: 0.08),
  );

  /// 14) Yağmur ve sis etkisi.
  static SimulationScenario rainFog() => leftCar().copyWith(
    id: 'rain_fog',
    name: 'Yağmur ve sis etkisi',
    description:
        'Yağmur ve sis sensör menzilini ve algılama olasılığını düşürür '
        '(temsilî model, fiziksel doğruluk iddiası yoktur).',
    seed: 1014,
    environment: const Environment(rain: 0.7, fog: 0.6, light: 0.6),
  );

  /// 15) Kamera görüşünün kapanması.
  static SimulationScenario cameraBlocked() => rightMotorcycle().copyWith(
    id: 'camera_blocked',
    name: 'Kamera görüşünün kapanması',
    description: 'Sağ yan kameranın görüşü 2–10. saniyeler arasında kapanır.',
    seed: 1015,
    expectSensorFault: true,
    faults: const [
      FaultInjection(
        kind: FaultKind.blocked,
        sensorId: 'cam_right',
        start: 2,
        end: 10,
      ),
    ],
  );

  /// 16) GPS verisinin kesilmesi.
  static SimulationScenario gpsOutage() => leftCar().copyWith(
    id: 'gps_outage',
    name: 'GPS verisinin kesilmesi',
    description:
        'GPS verisi 2–12. saniyeler arasında kesilir; araç hareketi '
        'tekerlek hızı ve IMU ile kestirilmeye devam eder.',
    seed: 1016,
    faults: const [
      FaultInjection(
        kind: FaultKind.disconnect,
        sensorType: SensorType.gps,
        start: 2,
        end: 12,
      ),
    ],
  );

  /// 17) Yüksek bağıl hız.
  static SimulationScenario highRelativeSpeed() => SimulationScenario(
    id: 'high_relative_speed',
    name: 'Yüksek bağıl hız',
    description:
        'Sol şeritten yaklaşık 70 km/h hız farkıyla bir otomobil yaklaşırken '
        'sürücü sola sinyal verir.',
    seed: 1017,
    duration: 9,
    egoInitialSpeed: _cruise,
    egoCommands: const [
      EgoCommand(time: 0, targetSpeed: _cruise),
      EgoCommand(time: 1, indicator: TurnIndicator.left),
    ],
    objects: [_vehicle('fast_car', ObjectClass.car, -90, _lane, 33)],
    builtIn: true,
    expectHazard: true,
    expectedSide: ZoneSide.left,
  );

  /// 18) Araç profili değişikliği.
  static SimulationScenario profileChange() => truckCyclist().copyWith(
    id: 'profile_change',
    name: 'Araç profili değişikliği',
    description:
        '"Kamyonun sağında bisikletli" sahnesi minibüs profiliyle çalışır. '
        'Risk bölgelerinin araç geometrisine göre değiştiği gözlenir.',
    seed: 1018,
    vehicleProfileId: 'builtin_minibus',
    objects: [_vehicle('bike', ObjectClass.bicycle, 1, -2.4, 5)],
  );

  /// 19) Çekici ve treyler manevrası.
  static SimulationScenario tractorTrailer() => SimulationScenario(
    id: 'tractor_trailer',
    name: 'Çekici ve treyler manevrası',
    description:
        'Treylerli araç sağa dönerken treylerin iç tarafında bir bisikletli '
        'bulunur.',
    seed: 1019,
    duration: 14,
    egoInitialSpeed: 4,
    environment: const Environment(layout: RoadLayoutType.intersection),
    egoCommands: const [
      EgoCommand(time: 0, targetSpeed: 4),
      EgoCommand(time: 2, indicator: TurnIndicator.right),
      EgoCommand(time: 3.5, steerAngle: -0.35),
      EgoCommand(time: 11, steerAngle: 0, indicator: TurnIndicator.none),
    ],
    objects: [_vehicle('bike', ObjectClass.bicycle, -7, -2.9, 4.2)],
    vehicleProfileId: 'builtin_tractor_trailer',
    builtIn: true,
    expectHazard: true,
    expectedSide: ZoneSide.right,
  );

  /// 20) Kullanıcının düzenleyip kendi senaryosuna dönüştürebileceği şablon.
  static SimulationScenario customTemplate() => SimulationScenario(
    id: 'custom_template',
    name: 'Özel senaryo şablonu',
    description:
        'Nesneleri sürükleyip düzenleyerek kendi senaryonuzu oluşturun ve '
        'kaydedin.',
    seed: 2000,
    duration: 30,
    egoInitialSpeed: 0,
    egoCommands: const [EgoCommand(time: 0, targetSpeed: 0)],
    objects: [
      _vehicle('car', ObjectClass.car, -15, _lane, 4),
      _static('ped', ObjectClass.pedestrian, 6, -3),
      SimulationObject.ofClass(
        id: 'bike',
        objectClass: ObjectClass.bicycle,
        pose: const Pose2(-12, -_lane, 0),
        speed: 3,
        waypoints: const [
          Waypoint(Vec2(0, -_lane)),
          Waypoint(Vec2(10, -2.2)),
          Waypoint(Vec2(25, -2.2)),
        ],
      ),
    ],
    builtIn: true,
  );
}

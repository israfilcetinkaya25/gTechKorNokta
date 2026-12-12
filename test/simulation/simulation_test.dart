import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/core/geometry/pose2.dart';
import 'package:gtech_mobile/core/math/vec2.dart';
import 'package:gtech_mobile/domain/algorithms/perception_pipeline.dart';
import 'package:gtech_mobile/domain/algorithms/vehicle_defaults.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/measurements.dart';
import 'package:gtech_mobile/domain/models/objects.dart';
import 'package:gtech_mobile/domain/models/scenario.dart';
import 'package:gtech_mobile/domain/models/vehicle.dart';
import 'package:gtech_mobile/infrastructure/sensors/sensor_manager.dart';
import 'package:gtech_mobile/infrastructure/sensors/simulated_sensor_provider.dart';
import 'package:gtech_mobile/infrastructure/simulation/scenario_library.dart';
import 'package:gtech_mobile/infrastructure/simulation/scenario_runner.dart';
import 'package:gtech_mobile/infrastructure/simulation/simulation_engine.dart';

final profiles = {for (final p in VehicleDefaults.builtInProfiles()) p.id: p};

VehicleProfile profileFor(SimulationScenario s) =>
    profiles[s.vehicleProfileId ?? VehicleDefaults.defaultProfileId]!;

SimulationScenario simple({
  List<EgoCommand> commands = const [],
  List<SimulationObject> objects = const [],
  double initialSpeed = 0,
  List<FaultInjection> faults = const [],
}) => SimulationScenario(
  id: 'test',
  name: 'test',
  seed: 5,
  duration: 20,
  egoCommands: commands,
  objects: objects,
  egoInitialSpeed: initialSpeed,
  faults: faults,
);

void main() {
  final car = profiles[VehicleDefaults.defaultProfileId]!;

  group('SimulationEngine hareket modeli', () {
    test('sabit hızda düz gidiş', () {
      final e = SimulationEngine(
        scenario: simple(
          initialSpeed: 10,
          commands: const [EgoCommand(time: 0, targetSpeed: 10)],
        ),
        profile: car,
      );
      for (var i = 0; i < 100; i++) {
        e.step();
      }
      expect(e.time, closeTo(2, 1e-9));
      expect(e.world.ego.pose.x, closeTo(20, 1e-6));
      expect(e.world.ego.pose.y, closeTo(0, 1e-9));
    });

    test('ivmelenme sınırına uyar', () {
      final e = SimulationEngine(
        scenario: simple(
          commands: const [
            EgoCommand(time: 0, targetSpeed: 10, acceleration: 2),
          ],
        ),
        profile: car,
      );
      for (var i = 0; i < 50; i++) {
        e.step();
      }
      expect(e.world.ego.speed, closeTo(2, 1e-6));
      expect(e.world.ego.acceleration, closeTo(2, 1e-6));
    });

    test('sabit direksiyon açısında bisiklet modeliyle döner', () {
      const steer = 0.2;
      final e = SimulationEngine(
        scenario: simple(
          initialSpeed: 5,
          commands: const [
            EgoCommand(time: 0, targetSpeed: 5, steerAngle: steer),
          ],
        ),
        profile: car,
      );
      for (var i = 0; i < 400; i++) {
        e.step();
      }
      final expected = 5 * math.tan(steer) / car.geometry.wheelbase;
      expect(e.world.ego.yawRate, closeTo(expected, 1e-6));
      expect(e.world.ego.steerAngle, closeTo(steer, 1e-9));
    });

    test('direksiyon açısı aracın en büyük açısıyla sınırlanır', () {
      final e = SimulationEngine(
        scenario: simple(
          initialSpeed: 2,
          commands: const [
            EgoCommand(time: 0, targetSpeed: 2, steerAngle: 1.5),
          ],
        ),
        profile: car,
      );
      for (var i = 0; i < 300; i++) {
        e.step();
      }
      expect(e.world.ego.steerAngle, closeTo(car.geometry.maxSteerAngle, 1e-9));
    });

    test('geri vites negatif hız ve geri vites durumu üretir', () {
      final e = SimulationEngine(
        scenario: simple(
          commands: const [EgoCommand(time: 0, targetSpeed: -1)],
        ),
        profile: car,
      );
      for (var i = 0; i < 100; i++) {
        e.step();
      }
      expect(e.world.ego.speed, closeTo(-1, 1e-6));
      expect(e.gear, Gear.reverse);
      expect(e.world.ego.pose.x, lessThan(0));
    });

    test('treyler dönüşte mafsal açısı kazanır, düzlükte hizalanır', () {
      final tt = profiles['builtin_tractor_trailer']!;
      final e = SimulationEngine(
        scenario: simple(
          initialSpeed: 4,
          commands: const [
            EgoCommand(time: 0, targetSpeed: 4, steerAngle: -0.3),
            EgoCommand(time: 6, steerAngle: 0),
          ],
        ),
        profile: tt,
      );
      for (var i = 0; i < 300; i++) {
        e.step();
      }
      // Sağa dönüş: çekici − treyler yönelim farkı negatif.
      expect(e.world.ego.articulation, lessThan(-0.2));
      for (var i = 0; i < 700; i++) {
        e.step();
      }
      expect(e.world.ego.articulation.abs(), lessThan(0.05));
    });

    test('nesneler yol noktalarını izler', () {
      final e = SimulationEngine(
        scenario: ScenarioLibrary.customTemplate(),
        profile: car,
      );
      for (var i = 0; i < 600; i++) {
        e.step();
      }
      final bike = e.world.objects.firstWhere((o) => o.id == 'bike');
      expect(bike.pose.y, closeTo(-2.2, 0.3));
      expect(bike.pose.x, greaterThan(10));
    });

    test('nesne taşıma ve sıfırlama', () {
      final e = SimulationEngine(
        scenario: ScenarioLibrary.customTemplate(),
        profile: car,
      );
      e.moveObject('ped', const Vec2(1, 2));
      expect(e.allObjects.firstWhere((o) => o.id == 'ped').pose.x, 1);
      e.step();
      e.reset();
      expect(e.time, 0);
      expect(e.allObjects.firstWhere((o) => o.id == 'ped').pose.x, 6);
    });
  });

  group('Sanal sensörler', () {
    test('her sensör kendi sıklığında çerçeve üretir', () {
      final e = SimulationEngine(scenario: simple(), profile: car);
      final counts = <String, int>{};
      for (var i = 0; i < 500; i++) {
        for (final f in e.step()) {
          counts[f.sensorId] = (counts[f.sensorId] ?? 0) + 1;
        }
      }
      // 10 saniye: radar 15 Hz, IMU 50 Hz, GPS 5 Hz.
      expect(counts['radar_rl'], closeTo(150, 2));
      expect(counts['imu'], closeTo(500, 2));
      expect(counts['gps'], closeTo(50, 2));
    });

    test('hedef yokken boş çerçeve gelir (veri yokluğu değildir)', () {
      final e = SimulationEngine(scenario: simple(), profile: car);
      final radarFrames = <SensorFrame>[];
      for (var i = 0; i < 100; i++) {
        radarFrames.addAll(e.step().where((f) => f.sensorId == 'radar_rl'));
      }
      expect(radarFrames, isNotEmpty);
      // Yanlış hedef olasılığı dışında çerçeveler boştur.
      final empty = radarFrames.where((f) => f.measurements.isEmpty).length;
      expect(empty / radarFrames.length, greaterThan(0.9));
    });

    test('gecikmeli sensörün zaman damgası ulaşma anından küçüktür', () {
      final e = SimulationEngine(scenario: simple(), profile: car);
      for (var i = 0; i < 100; i++) {
        for (final f in e.step()) {
          if (f.sensorId == 'gps') {
            expect(e.time - f.timestamp, closeTo(0.1, 0.021));
          }
        }
      }
    });

    test('bağlantısı kesilen sensör çerçeve göndermez', () {
      final e = SimulationEngine(
        scenario: simple(
          faults: const [
            FaultInjection(
              kind: FaultKind.disconnect,
              sensorId: 'radar_rr',
              start: 1,
              end: 2,
            ),
          ],
        ),
        profile: car,
      );
      final times = <double>[];
      for (var i = 0; i < 150; i++) {
        times.addAll(
          e
              .step()
              .where((f) => f.sensorId == 'radar_rr')
              .map((f) => f.timestamp),
        );
      }
      expect(times.where((t) => t >= 1 && t <= 2), isEmpty);
      expect(times.where((t) => t < 1), isNotEmpty);
      expect(times.where((t) => t > 2), isNotEmpty);
    });

    test('radar radyal hızı gerçek değere yakındır', () {
      final e = SimulationEngine(
        scenario: simple(
          initialSpeed: 10,
          commands: const [EgoCommand(time: 0, targetSpeed: 10)],
          objects: [
            SimulationObject.ofClass(
              id: 'car',
              objectClass: ObjectClass.car,
              pose: const Pose2(-30, -3.5, 0),
              speed: 15,
            ),
          ],
        ),
        profile: car,
      );
      final rates = <double>[];
      for (var i = 0; i < 100; i++) {
        for (final f in e.step()) {
          if (f.sensorId != 'radar_rr') continue;
          for (final m in f.measurements.whereType<RadarDetection>()) {
            if (m.range > 15) rates.add(m.radialVelocity!);
          }
        }
      }
      expect(rates, isNotEmpty);
      // Hedef 5 m/s ile yaklaşıyor: radyal hız yaklaşık −5 m/s.
      final mean = rates.reduce((a, b) => a + b) / rates.length;
      expect(mean, closeTo(-5, 0.4));
    });

    test('kamera duvar ve bariyerleri sınıflandırmaz', () {
      final e = SimulationEngine(
        scenario: ScenarioLibrary.narrowPassage(),
        profile: car,
      );
      var cameraDetections = 0;
      while (!e.finished) {
        for (final f in e.step()) {
          if (f.sensorType == SensorType.camera) {
            cameraDetections += f.measurements.length;
          }
        }
      }
      expect(cameraDetections, 0);
    });
  });

  group('Tekrarlanabilirlik', () {
    test('aynı tohum aynı sensör çerçevelerini üretir', () {
      String run(SimulationScenario s) {
        final e = SimulationEngine(scenario: s, profile: car);
        final buffer = StringBuffer();
        for (var i = 0; i < 300; i++) {
          for (final f in e.step()) {
            buffer.write(jsonEncode(f.toJson()));
          }
        }
        return buffer.toString();
      }

      final s = ScenarioLibrary.rightMotorcycle();
      expect(run(s), run(s));
      expect(run(s), isNot(run(s.copyWith(seed: s.seed + 1))));
    });

    test('bir sensörü kapatmak diğer sensörlerin verisini değiştirmez', () {
      String radarLeft(VehicleProfile p) {
        final e = SimulationEngine(
          scenario: ScenarioLibrary.leftCar(),
          profile: p,
        );
        final buffer = StringBuffer();
        for (var i = 0; i < 300; i++) {
          for (final f in e.step()) {
            if (f.sensorId == 'radar_rl') buffer.write(jsonEncode(f.toJson()));
          }
        }
        return buffer.toString();
      }

      final withoutRight = car.copyWith(
        sensors: [
          for (final s in car.sensors)
            s.id == 'radar_rr' ? s.copyWith(enabled: false) : s,
        ],
      );
      expect(radarLeft(car), radarLeft(withoutRight));
    });

    test('senaryo koşusu tekrarlandığında aynı sonucu verir', () {
      final s = ScenarioLibrary.leftCar();
      final a = ScenarioRunner().run(s, car, computeDigest: true);
      final b = ScenarioRunner().run(s, car, computeDigest: true);
      expect(a.frameDigest, b.frameDigest);
      expect(a.truePositives, b.truePositives);
      expect(a.firstHazardTime, b.firstHazardTime);
      expect(a.alerts.length, b.alerts.length);
    });

    test('kare hızından bağımsızdır: farklı sorgu aralıkları aynı veriyi '
        'üretir', () async {
      Future<List<String>> collect(int stepsPerPoll) async {
        final engine = SimulationEngine(
          scenario: ScenarioLibrary.rightMotorcycle(),
          profile: car,
        );
        final manager = SensorManager();
        await manager.setProviders([SimulatedSensorProvider(engine)]);
        await manager.start();
        final out = <String>[];
        for (var step = stepsPerPoll; step <= 200; step += stepsPerPoll) {
          out.addAll(
            manager.poll(step * engine.dt).map((f) => jsonEncode(f.toJson())),
          );
        }
        return out;
      }

      final fine = await collect(1);
      final coarse = await collect(5);
      expect(coarse, fine);
    });
  });

  group('Hazır senaryolar (uçtan uca)', () {
    final runner = ScenarioRunner();
    for (final s in ScenarioLibrary.all()) {
      test('${s.id}: beklenti karşılanır', () {
        final r = runner.run(s, profileFor(s));
        expect(r.passed, isNot(false), reason: r.failureReasons.join(', '));
        expect(r.duration, closeTo(s.duration, 0.05));
        expect(r.frameCount, greaterThan(0));
      });
    }

    test('sabit nesne senaryosunda hiç tehlike uyarısı üretilmez', () {
      final s = ScenarioLibrary.staticFalseRisk();
      final r = runner.run(s, profileFor(s));
      expect(r.maxHazard, RiskLevel.none);
      expect(r.alerts, isEmpty);
      expect(r.falsePositives, 0);
    });

    test('sensör kesintisi "sensör arızası" olarak bildirilir', () {
      final s = ScenarioLibrary.sensorDisconnect();
      final r = runner.run(s, profileFor(s));
      expect(r.sensorFaultSeen, isTrue);
      expect(r.alerts.any((a) => a.level == RiskLevel.sensorFault), isTrue);
    });

    test('GPS kesilse de araç hareketi kestirilir ve risk üretilir', () {
      final s = ScenarioLibrary.gpsOutage();
      final r = runner.run(s, profileFor(s));
      expect(r.maxLevelBySide[ZoneSide.left]?.isHazard, isTrue);
      expect(r.insufficientDataSeen, isFalse);
    });

    test('algılama doğruluğu makul sınırlar içindedir (sentetik veri)', () {
      final s = ScenarioLibrary.rightMotorcycle();
      final r = runner.run(s, profileFor(s));
      expect(r.recall, greaterThan(0.9));
      expect(r.precision, greaterThan(0.9));
      expect(r.positionMae, lessThan(0.5));
      expect(r.alertDelay!.abs(), lessThan(1.0));
    });

    test('aynı sahne farklı araç profiliyle çalışır', () {
      final s = ScenarioLibrary.profileChange();
      final minibus = runner.run(s, profiles['builtin_minibus']!);
      expect(minibus.maxLevelBySide[ZoneSide.right]?.isHazard, isTrue);
      final truck = runner.run(s, profiles['builtin_truck']!);
      expect(truck.profileId, 'builtin_truck');
      expect(truck.frameCount, isNot(minibus.frameCount));
    });
  });

  group('PerceptionPipeline', () {
    test('sensör verisi yokken çökmeden "güvenli değil" durumu bildirir', () {
      final p = PerceptionPipeline()..configure(car);
      final out = p.process(3.0, const []);
      expect(out.tracks, isEmpty);
      expect(out.risk.overall, isNot(RiskLevel.none));
      expect(
        out.sensorStatus.values.every(
          (s) => s.state == SensorConnectionState.fault,
        ),
        isTrue,
      );
    });

    test('tanımsız sensörden gelen çerçeve yok sayılır', () {
      final p = PerceptionPipeline()..configure(car);
      final out = p.process(0.1, const [
        SensorFrame(
          sensorId: 'unknown',
          sensorType: SensorType.radar,
          source: DataSource.external,
          timestamp: 0.05,
          seq: 0,
          measurements: [RadarDetection(range: 5, azimuth: 0)],
        ),
      ]);
      expect(out.tracks, isEmpty);
      expect(p.fusion.stats.framesDroppedUnknownSensor, 1);
    });

    test('geçersiz ve aykırı ölçümler füzyona alınmaz', () {
      final p = PerceptionPipeline()..configure(car);
      p.process(0.1, const [
        SensorFrame(
          sensorId: 'radar_rl',
          sensorType: SensorType.radar,
          source: DataSource.simulated,
          timestamp: 0.05,
          seq: 0,
          measurements: [
            RadarDetection(range: double.nan, azimuth: 0),
            RadarDetection(range: 500, azimuth: 0),
            RadarDetection(range: 5, azimuth: 0, valid: false),
          ],
        ),
      ]);
      expect(p.tracker.trackCount, 0);
      expect(p.fusion.stats.outliersRejected, 2);
    });
  });
}

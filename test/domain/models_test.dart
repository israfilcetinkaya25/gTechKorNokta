import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/core/math/vec2.dart';
import 'package:gtech_mobile/domain/algorithms/vehicle_defaults.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/measurements.dart';
import 'package:gtech_mobile/domain/models/scenario.dart';
import 'package:gtech_mobile/domain/models/vehicle.dart';
import 'package:gtech_mobile/infrastructure/simulation/scenario_library.dart';

void main() {
  group('Araç profilleri', () {
    final profiles = VehicleDefaults.builtInProfiles();

    test(
      'en az on araç türü için hazır profil vardır ve ölçüler tutarlıdır',
      () {
        expect(profiles.length, greaterThanOrEqualTo(10));
        expect(profiles.map((p) => p.type).toSet().length, profiles.length);
        for (final p in profiles) {
          expect(p.geometry.validate(), isEmpty, reason: p.id);
          expect(p.dataQuality, DataQuality.sample, reason: p.id);
          expect(p.zones, isNotEmpty, reason: p.id);
          expect(p.sensors.map((s) => s.id).toSet().length, p.sensors.length);
        }
      },
    );

    test('profil JSON gidiş-dönüşünde korunur', () {
      for (final p in profiles) {
        final json = jsonDecode(jsonEncode(p.toJson())) as Map<String, dynamic>;
        final back = VehicleProfile.fromJson(json);
        expect(jsonEncode(back.toJson()), jsonEncode(p.toJson()), reason: p.id);
      }
    });

    test('risk bölgeleri araç geometrisine göre değişir', () {
      final car = profiles.firstWhere((p) => p.type == VehicleType.car);
      final bus = profiles.firstWhere((p) => p.type == VehicleType.bus);
      List<Vec2> zone(VehicleProfile p) =>
          p.zones.firstWhere((z) => z.id == 'bs_right').polygon;
      double minX(List<Vec2> poly) =>
          poly.map((v) => v.x).reduce((a, b) => a < b ? a : b);
      double maxX(List<Vec2> poly) =>
          poly.map((v) => v.x).reduce((a, b) => a > b ? a : b);
      expect(
        maxX(zone(bus)) - minX(zone(bus)),
        greaterThan(maxX(zone(car)) - minX(zone(car))),
      );
    });

    test('ölçü değişince otomatik bölgeler yeniden türetilir', () {
      final car = profiles.first;
      final wider = VehicleDefaults.regenerate(
        car.copyWith(geometry: car.geometry.copyWith(width: 2.4)),
      );
      final before = car.zones.firstWhere((z) => z.id == 'bs_left').polygon;
      final after = wider.zones.firstWhere((z) => z.id == 'bs_left').polygon;
      expect(after.first.y, greaterThan(before.first.y));
    });

    test('elle düzenlenmiş bölgeler yeniden türetilmez', () {
      final car = profiles.first.copyWith(autoZones: false);
      final changed = VehicleDefaults.regenerate(
        car.copyWith(geometry: car.geometry.copyWith(width: 2.4)),
      );
      expect(
        jsonEncode(changed.zones.map((z) => z.toJson()).toList()),
        jsonEncode(car.zones.map((z) => z.toJson()).toList()),
      );
    });

    test('tutarsız geometri hata kodu üretir', () {
      const bad = VehicleGeometry(
        length: 4,
        width: 1.8,
        height: 1.5,
        wheelbase: 2.7,
        frontOverhang: 0.9,
        rearOverhang: 0.9,
        minTurnRadius: 2,
      );
      expect(
        bad.validate(),
        containsAll(['lengthMismatch', 'turnRadiusTooSmall']),
      );
    });

    test('treyler çokgeni mafsal açısıyla döner', () {
      final tt = profiles.firstWhere((p) => p.geometry.trailer != null);
      final straight = tt.geometry.trailerPolygon(0)!;
      final bent = tt.geometry.trailerPolygon(0.5)!;
      final maxY0 = straight
          .map((v) => v.y.abs())
          .reduce((a, b) => a > b ? a : b);
      final maxY1 = bent.map((v) => v.y.abs()).reduce((a, b) => a > b ? a : b);
      expect(maxY1, greaterThan(maxY0 + 1));
    });
  });

  group('Sensör veri sözleşmesi', () {
    test('bütün ölçüm türleri JSON gidiş-dönüşünde korunur', () {
      const measurements = <SensorMeasurement>[
        RadarDetection(range: 12.5, azimuth: -0.2, radialVelocity: -3.1),
        LidarDetection(angleMin: -1, angleStep: 0.1, ranges: [1.0, null, 2.5]),
        UltrasonicMeasurement(range: null),
        CameraDetection(
          objectClass: ObjectClass.bicycle,
          confidence: 0.8,
          bbox: NormalizedBox(0.1, 0.2, 0.5, 0.9),
        ),
        ImuMeasurement(accelX: 0.1, yawRate: 0.02),
        GpsMeasurement(latitude: 41.0, longitude: 29.0, accuracy: 4),
        ScalarMeasurement(value: 3.2, unit: 'm/s'),
      ];
      const frame = SensorFrame(
        sensorId: 's1',
        sensorType: SensorType.radar,
        source: DataSource.simulated,
        timestamp: 1.25,
        seq: 7,
        measurements: measurements,
      );
      final json =
          jsonDecode(jsonEncode(frame.toJson())) as Map<String, dynamic>;
      expect(json['schemaVersion'], SensorFrame.schemaVersion);
      expect(json['units'], 'SI');
      final back = SensorFrame.fromJson(json);
      expect(jsonEncode(back.toJson()), jsonEncode(frame.toJson()));
    });

    test('bilinmeyen değerler null kalır, uydurulmaz', () {
      const r = RadarDetection(range: 5, azimuth: 0);
      expect(r.toJson()['radialVelocity'], isNull);
      const c = CameraDetection(objectClass: ObjectClass.car, confidence: 0.9);
      expect(c.toJson()['estimatedRange'], isNull);
      expect(c.toJson()['azimuth'], isNull);
    });

    test('kayıt oynatma özgün kaynağı korur', () {
      const phone = SensorFrame(
        sensorId: 'imu',
        sensorType: SensorType.imu,
        source: DataSource.phone,
        timestamp: 0,
        seq: 0,
        measurements: [],
      );
      final replay = phone.asReplay();
      expect(replay.source, DataSource.replay);
      expect(replay.originalSource, DataSource.phone);
      expect(replay.isSynthetic, isFalse);
      const sim = SensorFrame(
        sensorId: 'r',
        sensorType: SensorType.radar,
        source: DataSource.simulated,
        timestamp: 0,
        seq: 0,
        measurements: [],
      );
      expect(sim.asReplay().isSynthetic, isTrue);
    });

    test('IoU hesabı', () {
      const a = NormalizedBox(0, 0, 0.5, 0.5);
      const b = NormalizedBox(0.25, 0.25, 0.75, 0.75);
      expect(a.iou(b), closeTo(0.0625 / (0.25 + 0.25 - 0.0625), 1e-12));
      expect(a.iou(const NormalizedBox(0.6, 0.6, 1, 1)), 0);
    });
  });

  group('Senaryolar', () {
    test('yirmi hazır senaryo vardır ve kimlikleri benzersizdir', () {
      final all = ScenarioLibrary.all();
      expect(all.length, 20);
      expect(all.map((s) => s.id).toSet().length, 20);
    });

    test('senaryo JSON gidiş-dönüşünde korunur', () {
      for (final s in ScenarioLibrary.all()) {
        final json = jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>;
        final back = SimulationScenario.fromJson(json);
        expect(jsonEncode(back.toJson()), jsonEncode(s.toJson()), reason: s.id);
      }
    });
  });
}

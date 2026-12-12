import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/core/geometry/pose2.dart';
import 'package:gtech_mobile/core/math/deterministic_rng.dart';
import 'package:gtech_mobile/core/math/vec2.dart';
import 'package:gtech_mobile/domain/algorithms/sensor_fusion_engine.dart';
import 'package:gtech_mobile/domain/algorithms/tracking_engine.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/measurements.dart';
import 'package:gtech_mobile/domain/models/objects.dart';

TrackerDetection det(Vec2 p, {double std = 0.2, String sensor = 'radar'}) =>
    TrackerDetection.fromPolarNoise(
      sensorId: sensor,
      sensorType: SensorType.radar,
      position: p,
      losAngle: 0,
      stdAlong: std,
      stdAcross: std,
    );

List<TrackedObject> export(
  ObjectTrackingEngine t,
  double now, {
  bool tentative = false,
}) => t.export(
  now: now,
  egoPose: Pose2.identity,
  egoVelocity: Vec2.zero,
  egoYawRate: 0,
  includeTentative: tentative,
);

void main() {
  group('ObjectTrackingEngine', () {
    test('takip üç ölçümden sonra doğrulanır', () {
      final t = ObjectTrackingEngine();
      t.update(0.0, [det(const Vec2(10, 0))], synthetic: true);
      t.update(0.1, [det(const Vec2(10, 0))], synthetic: true);
      expect(export(t, 0.1), isEmpty);
      expect(export(t, 0.1, tentative: true), hasLength(1));
      t.update(0.2, [det(const Vec2(10, 0))], synthetic: true);
      expect(export(t, 0.2), hasLength(1));
    });

    test('sabit hızlı hedefin hızı kestirilir ve kimliği korunur', () {
      final t = ObjectTrackingEngine();
      final rng = DeterministicRng(3);
      int? id;
      for (var i = 0; i <= 40; i++) {
        final time = i * 0.1;
        final truth = Vec2(-20 + 5 * time, 3);
        t.update(time, [
          det(truth + Vec2(rng.nextGaussian(0.15), rng.nextGaussian(0.15))),
        ], synthetic: true);
        final out = export(t, time);
        if (out.isNotEmpty) {
          id ??= out.single.trackId;
          expect(out.single.trackId, id);
        }
      }
      final track = export(t, 4.0).single;
      expect(track.velocity.x, closeTo(5, 0.5));
      expect(track.velocity.y, closeTo(0, 0.5));
      expect(track.position.x, closeTo(0, 0.4));
      expect(track.coasting, isFalse);
    });

    test('iki ayrı hedef iki ayrı takip üretir', () {
      final t = ObjectTrackingEngine();
      for (var i = 0; i < 6; i++) {
        t.update(i * 0.1, [
          det(Vec2(5 + i * 0.2, 4)),
          det(Vec2(5 - i * 0.2, -4)),
        ], synthetic: true);
      }
      expect(export(t, 0.5), hasLength(2));
    });

    test('ölçüm kesilince takip önce tahmini olur, sonra silinir', () {
      final t = ObjectTrackingEngine();
      for (var i = 0; i < 6; i++) {
        t.update(i * 0.1, [det(Vec2(10 + i * 0.3, 0))], synthetic: true);
      }
      t.prune(1.0);
      final coasting = export(t, 1.0).single;
      expect(coasting.coasting, isTrue);
      // Tahmini konum harekete göre ilerler.
      expect(coasting.position.x, greaterThan(11.5));
      t.prune(1.6);
      expect(export(t, 1.6), isEmpty);
    });

    test('tek seferlik yanlış hedef doğrulanmaz ve silinir', () {
      final t = ObjectTrackingEngine();
      t.update(0, [det(const Vec2(30, 10))], synthetic: true);
      t.prune(0.7);
      expect(t.trackCount, 0);
    });

    test('gerçek ve sentetik ölçümler aynı takipte birleşmez', () {
      final t = ObjectTrackingEngine();
      for (var i = 0; i < 4; i++) {
        t.update(i * 0.1, [det(const Vec2(8, 0))], synthetic: true);
        t.update(i * 0.1, [det(const Vec2(8, 0))], synthetic: false);
      }
      final out = export(t, 0.3);
      expect(out, hasLength(2));
      expect(out.map((o) => o.synthetic).toSet(), {true, false});
    });

    test('radyal hız ölçümü hız kestirimini hızlandırır', () {
      Vec2 velocityAfter(bool doppler) {
        final t = ObjectTrackingEngine();
        for (var i = 0; i < 4; i++) {
          final time = i * 0.066;
          final pos = Vec2(-20 + 8 * time, 0);
          t.update(time, [
            TrackerDetection.fromPolarNoise(
              sensorId: 'radar',
              sensorType: SensorType.radar,
              position: pos,
              losAngle: math.pi,
              stdAlong: 0.3,
              stdAcross: 0.3,
              lineOfSight: const Vec2(-1, 0),
              // Hedef sensöre 8 m/s ile yaklaşıyor.
              radialVelocity: doppler ? -8 : null,
              radialVelocityStd: 0.15,
            ),
          ], synthetic: true);
        }
        return export(t, 0.2, tentative: true).single.velocity;
      }

      expect(
        (velocityAfter(true).x - 8).abs(),
        lessThan((velocityAfter(false).x - 8).abs()),
      );
      expect(velocityAfter(true).x, closeTo(8, 0.5));
    });

    test('kamera yön ölçümü takibe sınıf kazandırır, konumu değiştirmez', () {
      final t = ObjectTrackingEngine();
      for (var i = 0; i < 4; i++) {
        t.update(i * 0.1, [det(const Vec2(10, 2))], synthetic: true);
      }
      final before = export(t, 0.3).single;
      expect(before.objectClass, ObjectClass.unknown);
      for (var i = 0; i < 3; i++) {
        t.classify(0.3, [
          BearingDetection(
            sensorId: 'cam',
            sensorPosition: Vec2.zero,
            bearing: const Vec2(10, 2).angle,
            bearingStd: 0.01,
            objectClass: ObjectClass.motorcycle,
            confidence: 0.9,
            maxRange: 40,
          ),
        ], synthetic: true);
      }
      final after = export(t, 0.3).single;
      expect(after.objectClass, ObjectClass.motorcycle);
      expect(after.position.x, closeTo(before.position.x, 1e-9));
      expect(after.sensorIds, contains('cam'));
    });

    test('yalnızca mesafe ölçümü yönü belirsiz takip üretir', () {
      final t = ObjectTrackingEngine();
      for (var i = 0; i < 4; i++) {
        t.updateRangeOnly(
          i * 0.1,
          sensorId: 'us',
          sensorType: SensorType.ultrasonic,
          sensorPosition: Vec2.zero,
          axisAngle: 0,
          fov: 1.0,
          range: 2.0,
          rangeStd: 0.05,
          synthetic: true,
        );
      }
      final track = export(t, 0.3).single;
      expect(track.bearingAmbiguous, isTrue);
      expect(track.position.x, closeTo(2.0, 0.1));
    });

    test('mesafe ölçümü koni içindeki mevcut takibe uygulanır', () {
      final t = ObjectTrackingEngine();
      for (var i = 0; i < 4; i++) {
        t.update(i * 0.1, [det(const Vec2(2.0, 0.5))], synthetic: true);
      }
      t.updateRangeOnly(
        0.3,
        sensorId: 'us',
        sensorType: SensorType.ultrasonic,
        sensorPosition: Vec2.zero,
        axisAngle: 0,
        fov: 1.0,
        range: 2.1,
        rangeStd: 0.05,
        synthetic: true,
      );
      final tracks = export(t, 0.3, tentative: true);
      expect(tracks, hasLength(1));
      expect(tracks.single.bearingAmbiguous, isFalse);
      expect(tracks.single.sensorIds, containsAll(['radar', 'us']));
    });

    test('farklı ultrasonik sensörler aynı belirsiz takibi paylaşmaz', () {
      final t = ObjectTrackingEngine();
      for (var i = 0; i < 4; i++) {
        for (final id in ['us_l', 'us_r']) {
          t.updateRangeOnly(
            i * 0.1,
            sensorId: id,
            sensorType: SensorType.ultrasonic,
            sensorPosition: Vec2(0, id == 'us_l' ? 0.5 : -0.5),
            axisAngle: 0,
            fov: 1.0,
            range: 2.0,
            rangeStd: 0.05,
            synthetic: true,
          );
        }
      }
      t.prune(0.3);
      expect(export(t, 0.3), hasLength(2));
    });
  });

  group('LiDAR kümeleme', () {
    test('ayrık iki nesne iki küme verir, tek nokta gürültü sayılır', () {
      final ranges = List<double?>.filled(40, null);
      for (var i = 5; i < 10; i++) {
        ranges[i] = 4.0;
      }
      for (var i = 20; i < 26; i++) {
        ranges[i] = 9.0;
      }
      ranges[33] = 6.0;
      final clusters = clusterLidar(
        LidarDetection(angleMin: -1, angleStep: 0.05, ranges: ranges),
      );
      expect(clusters, hasLength(2));
      expect(clusters[0].range, closeTo(4, 1e-9));
      expect(clusters[0].pointCount, 5);
      expect(clusters[1].range, closeTo(9, 1e-9));
    });

    test('mesafe sıçraması kümeyi böler', () {
      final clusters = clusterLidar(
        const LidarDetection(
          angleMin: 0,
          angleStep: 0.02,
          ranges: [3.0, 3.0, 3.1, 8.0, 8.0, 8.1],
        ),
      );
      expect(clusters, hasLength(2));
    });
  });
}

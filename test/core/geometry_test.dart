import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/core/geometry/polygon.dart';
import 'package:gtech_mobile/core/geometry/pose2.dart';
import 'package:gtech_mobile/core/math/deterministic_rng.dart';
import 'package:gtech_mobile/core/math/statistics.dart';
import 'package:gtech_mobile/core/math/vec2.dart';

void main() {
  group('Vec2 ve açılar', () {
    test('döndürme ve kutupsal dönüşüm', () {
      final v = const Vec2(1, 0).rotated(math.pi / 2);
      expect(v.x, closeTo(0, 1e-12));
      expect(v.y, closeTo(1, 1e-12));
      final p = Vec2.polar(2, math.pi);
      expect(p.x, closeTo(-2, 1e-12));
      expect(p.angle.abs(), closeTo(math.pi, 1e-12));
    });

    test('açı normalizasyonu (-pi, pi] aralığında kalır', () {
      expect(normalizeAngle(3 * math.pi), closeTo(math.pi, 1e-9));
      expect(normalizeAngle(-3 * math.pi / 2), closeTo(math.pi / 2, 1e-9));
      expect(angleDiff(0.1, 2 * math.pi - 0.1), closeTo(0.2, 1e-9));
    });

    test('birim dönüşümleri', () {
      expect(kmhToMps(36), closeTo(10, 1e-12));
      expect(mpsToKmh(10), closeTo(36, 1e-12));
      expect(radToDeg(degToRad(73)), closeTo(73, 1e-9));
    });
  });

  group('Pose2', () {
    test('toParent ve toLocal birbirinin tersidir', () {
      const pose = Pose2(3, -2, 0.7);
      const p = Vec2(1.5, 4.2);
      final back = pose.toLocal(pose.toParent(p));
      expect(back.x, closeTo(p.x, 1e-12));
      expect(back.y, closeTo(p.y, 1e-12));
    });

    test('compose iç içe çerçeveleri birleştirir', () {
      const a = Pose2(1, 0, math.pi / 2);
      const b = Pose2(1, 0, 0);
      final c = a.compose(b);
      expect(c.x, closeTo(1, 1e-12));
      expect(c.y, closeTo(1, 1e-12));
      expect(c.theta, closeTo(math.pi / 2, 1e-12));
    });
  });

  group('Çokgen geometrisi', () {
    final square = Geometry.rect(0, 2, 0, 2);

    test('alan, ağırlık merkezi ve nokta içerme', () {
      expect(Geometry.area(square), closeTo(4, 1e-12));
      final c = Geometry.centroid(square);
      expect(c.x, closeTo(1, 1e-12));
      expect(c.y, closeTo(1, 1e-12));
      expect(Geometry.containsPoint(square, const Vec2(1, 1)), isTrue);
      expect(Geometry.containsPoint(square, const Vec2(3, 1)), isFalse);
    });

    test('nokta ve çokgen mesafeleri', () {
      expect(
        Geometry.distancePointPolygon(square, const Vec2(5, 1)),
        closeTo(3, 1e-12),
      );
      expect(Geometry.distancePointPolygon(square, const Vec2(1, 1)), 0);
      final other = Geometry.rect(5, 6, 0, 2);
      expect(Geometry.distancePolygons(square, other), closeTo(3, 1e-12));
      expect(Geometry.distancePolygons(square, Geometry.rect(1, 3, 1, 3)), 0);
    });

    test('ışın–çokgen kesişimi en yakın yüzeyi verir', () {
      final t = Geometry.rayPolygon(
        const Vec2(-3, 1),
        const Vec2(1, 0),
        square,
      );
      expect(t, closeTo(3, 1e-12));
      expect(
        Geometry.rayPolygon(const Vec2(-3, 1), const Vec2(-1, 0), square),
        isNull,
      );
    });

    test('yönlendirilmiş kutu dönüşle birlikte döner', () {
      final box = Geometry.orientedBox(Vec2.zero, math.pi / 2, 4, 2);
      final ys = box.map((p) => p.y.abs()).reduce(math.max);
      final xs = box.map((p) => p.x.abs()).reduce(math.max);
      expect(ys, closeTo(2, 1e-9));
      expect(xs, closeTo(1, 1e-9));
    });
  });

  group('DeterministicRng', () {
    test('aynı tohum aynı diziyi üretir', () {
      final a = DeterministicRng(42);
      final b = DeterministicRng(42);
      for (var i = 0; i < 100; i++) {
        expect(a.nextDouble(), b.nextDouble());
      }
    });

    test('farklı akışlar farklı dizi üretir', () {
      final a = DeterministicRng.forStream(1, 'radar_rl');
      final b = DeterministicRng.forStream(1, 'radar_rr');
      expect(a.nextDouble(), isNot(b.nextDouble()));
    });

    test('bilinen dizi sabittir (sürümler arası tekrarlanabilirlik)', () {
      final r = DeterministicRng(1);
      final values = [for (var i = 0; i < 3; i++) r.nextInt(1000000)];
      // Bu değerler değişirse eski kayıtlar ve senaryolar yeniden üretilemez.
      expect(values, [719580, 827295, 123556]);
    });

    test('normal dağılım yaklaşık doğru ortalama ve sapma verir', () {
      final r = DeterministicRng(7);
      final v = [for (var i = 0; i < 20000; i++) r.nextGaussian(2.0)];
      expect(Stats.mean(v)!.abs(), lessThan(0.05));
      expect(Stats.rmse(v), closeTo(2.0, 0.05));
    });
  });

  group('Stats', () {
    test('boş veride uydurma değer yerine null döner', () {
      expect(Stats.mean(const []), isNull);
      expect(Stats.rmse(const []), isNull);
      expect(Stats.percentile(const [], 95), isNull);
      expect(Stats.precision(0, 0), isNull);
      expect(Stats.f1(0, 0, 0), isNull);
    });

    test('MAE, RMSE, yüzdelik ve F1', () {
      expect(Stats.mae(const [1, -1, 3, -3]), closeTo(2, 1e-12));
      expect(Stats.rmse(const [3, 4]), closeTo(math.sqrt(12.5), 1e-12));
      expect(Stats.percentile(const [1, 2, 3, 4, 5], 50), closeTo(3, 1e-12));
      expect(Stats.precision(8, 2), closeTo(0.8, 1e-12));
      expect(Stats.recall(8, 8), closeTo(0.5, 1e-12));
      expect(Stats.f1(8, 2, 8), closeTo(2 * 0.8 * 0.5 / 1.3, 1e-12));
    });
  });
}

import 'dart:math' as math;

import '../math/vec2.dart';
import 'pose2.dart';

/// Çokgen ve ışın geometrisi yardımcıları. Çokgenler köşe listesi olarak
/// tutulur; son köşe ilk köşeye örtük olarak bağlanır.
abstract final class Geometry {
  /// Eksenlere hizalı dikdörtgen (köşeler saat yönünün tersine).
  static List<Vec2> rect(double xMin, double xMax, double yMin, double yMax) =>
      [Vec2(xMin, yMin), Vec2(xMax, yMin), Vec2(xMax, yMax), Vec2(xMin, yMax)];

  /// Merkezi, yönü ve boyutları verilen yönlendirilmiş kutu.
  static List<Vec2> orientedBox(
    Vec2 center,
    double heading,
    double length,
    double width,
  ) {
    final hl = length / 2;
    final hw = width / 2;
    return [
      Vec2(-hl, -hw),
      Vec2(hl, -hw),
      Vec2(hl, hw),
      Vec2(-hl, hw),
    ].map((p) => p.rotated(heading) + center).toList(growable: false);
  }

  static List<Vec2> transform(List<Vec2> polygon, Pose2 pose) =>
      polygon.map(pose.toParent).toList(growable: false);

  /// İşaretli alan (saat yönünün tersi pozitif).
  static double signedArea(List<Vec2> polygon) {
    var sum = 0.0;
    for (var i = 0; i < polygon.length; i++) {
      sum += polygon[i].cross(polygon[(i + 1) % polygon.length]);
    }
    return sum / 2;
  }

  static double area(List<Vec2> polygon) => signedArea(polygon).abs();

  static Vec2 centroid(List<Vec2> polygon) {
    if (polygon.isEmpty) return Vec2.zero;
    final a = signedArea(polygon);
    if (a.abs() < 1e-12) {
      var sx = 0.0;
      var sy = 0.0;
      for (final p in polygon) {
        sx += p.x;
        sy += p.y;
      }
      return Vec2(sx / polygon.length, sy / polygon.length);
    }
    var cx = 0.0;
    var cy = 0.0;
    for (var i = 0; i < polygon.length; i++) {
      final p = polygon[i];
      final q = polygon[(i + 1) % polygon.length];
      final c = p.cross(q);
      cx += (p.x + q.x) * c;
      cy += (p.y + q.y) * c;
    }
    return Vec2(cx / (6 * a), cy / (6 * a));
  }

  /// Nokta çokgenin içinde mi (ışın atma yöntemi).
  static bool containsPoint(List<Vec2> polygon, Vec2 p) {
    var inside = false;
    for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final a = polygon[i];
      final b = polygon[j];
      if ((a.y > p.y) != (b.y > p.y)) {
        final xCross = (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x;
        if (p.x < xCross) inside = !inside;
      }
    }
    return inside;
  }

  static Vec2 closestPointOnSegment(Vec2 p, Vec2 a, Vec2 b) {
    final ab = b - a;
    final len2 = ab.lengthSquared;
    if (len2 < 1e-18) return a;
    final t = clampDouble((p - a).dot(ab) / len2, 0, 1);
    return a + ab * t;
  }

  static double distancePointSegment(Vec2 p, Vec2 a, Vec2 b) =>
      p.distanceTo(closestPointOnSegment(p, a, b));

  /// Çokgen sınırı üzerinde [p] noktasına en yakın nokta.
  static Vec2 closestPointOnBoundary(List<Vec2> polygon, Vec2 p) {
    var best = polygon.first;
    var bestD = double.infinity;
    for (var i = 0; i < polygon.length; i++) {
      final c = closestPointOnSegment(
        p,
        polygon[i],
        polygon[(i + 1) % polygon.length],
      );
      final d = (c - p).lengthSquared;
      if (d < bestD) {
        bestD = d;
        best = c;
      }
    }
    return best;
  }

  /// Noktanın çokgene uzaklığı; nokta içerideyse 0.
  static double distancePointPolygon(List<Vec2> polygon, Vec2 p) {
    if (containsPoint(polygon, p)) return 0;
    return p.distanceTo(closestPointOnBoundary(polygon, p));
  }

  static bool segmentsIntersect(Vec2 a, Vec2 b, Vec2 c, Vec2 d) {
    final d1 = (b - a).cross(c - a);
    final d2 = (b - a).cross(d - a);
    final d3 = (d - c).cross(a - c);
    final d4 = (d - c).cross(b - c);
    if (((d1 > 0 && d2 < 0) || (d1 < 0 && d2 > 0)) &&
        ((d3 > 0 && d4 < 0) || (d3 < 0 && d4 > 0))) {
      return true;
    }
    bool onSeg(Vec2 p, Vec2 q, Vec2 r) =>
        r.x <= math.max(p.x, q.x) + 1e-12 &&
        r.x >= math.min(p.x, q.x) - 1e-12 &&
        r.y <= math.max(p.y, q.y) + 1e-12 &&
        r.y >= math.min(p.y, q.y) - 1e-12;
    if (d1.abs() < 1e-12 && onSeg(a, b, c)) return true;
    if (d2.abs() < 1e-12 && onSeg(a, b, d)) return true;
    if (d3.abs() < 1e-12 && onSeg(c, d, a)) return true;
    if (d4.abs() < 1e-12 && onSeg(c, d, b)) return true;
    return false;
  }

  /// İki çokgen kesişiyor veya biri diğerini içeriyor mu.
  static bool polygonsIntersect(List<Vec2> a, List<Vec2> b) {
    for (var i = 0; i < a.length; i++) {
      final a1 = a[i];
      final a2 = a[(i + 1) % a.length];
      for (var j = 0; j < b.length; j++) {
        if (segmentsIntersect(a1, a2, b[j], b[(j + 1) % b.length])) {
          return true;
        }
      }
    }
    return containsPoint(a, b.first) || containsPoint(b, a.first);
  }

  /// İki çokgen arasındaki en kısa mesafe; kesişiyorlarsa 0.
  static double distancePolygons(List<Vec2> a, List<Vec2> b) {
    if (polygonsIntersect(a, b)) return 0;
    var best = double.infinity;
    for (var i = 0; i < a.length; i++) {
      final a1 = a[i];
      final a2 = a[(i + 1) % a.length];
      for (var j = 0; j < b.length; j++) {
        final b1 = b[j];
        final b2 = b[(j + 1) % b.length];
        best = math.min(best, distancePointSegment(a1, b1, b2));
        best = math.min(best, distancePointSegment(b1, a1, a2));
      }
    }
    return best;
  }

  /// Daire (merkez, yarıçap) ile çokgen arasındaki en kısa mesafe.
  static double distanceCirclePolygon(
    List<Vec2> polygon,
    Vec2 center,
    double radius,
  ) => math.max(0, distancePointPolygon(polygon, center) - radius);

  /// [origin] noktasından [direction] (birim vektör) yönünde atılan ışının
  /// a-b doğru parçasını kestiği mesafe; kesişim yoksa null.
  static double? raySegment(Vec2 origin, Vec2 direction, Vec2 a, Vec2 b) {
    final v1 = origin - a;
    final v2 = b - a;
    final denom = direction.cross(v2);
    if (denom.abs() < 1e-12) return null;
    final t = v2.cross(v1) / denom;
    final u = direction.cross(v1) / denom;
    if (t >= 0 && u >= 0 && u <= 1) return t;
    return null;
  }

  /// Işının çokgeni kestiği en yakın mesafe; kesişim yoksa null.
  static double? rayPolygon(Vec2 origin, Vec2 direction, List<Vec2> polygon) {
    double? best;
    for (var i = 0; i < polygon.length; i++) {
      final t = raySegment(
        origin,
        direction,
        polygon[i],
        polygon[(i + 1) % polygon.length],
      );
      if (t != null && (best == null || t < best)) best = t;
    }
    return best;
  }

  /// Sektör (yelpaze) çokgeni: sensör kapsama alanı çizimi ve kapsama
  /// analizi için kullanılır.
  static List<Vec2> sector(
    Vec2 origin,
    double heading,
    double fov,
    double minRange,
    double maxRange, {
    int segments = 16,
  }) {
    final pts = <Vec2>[];
    final start = heading - fov / 2;
    for (var i = 0; i <= segments; i++) {
      pts.add(origin + Vec2.polar(maxRange, start + fov * i / segments));
    }
    if (minRange > 1e-6) {
      for (var i = segments; i >= 0; i--) {
        pts.add(origin + Vec2.polar(minRange, start + fov * i / segments));
      }
    } else {
      pts.add(origin);
    }
    return pts;
  }
}

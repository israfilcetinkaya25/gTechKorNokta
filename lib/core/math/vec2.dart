import 'dart:math' as math;

/// Değiştirilemez iki boyutlu vektör. Bütün değerler SI birimindedir (metre,
/// metre/saniye); açı gerektiren işlemler radyan kullanır.
class Vec2 {
  const Vec2(this.x, this.y);

  /// Kutupsal koordinattan (mesafe, açı) kartezyen vektör üretir.
  factory Vec2.polar(double range, double angle) =>
      Vec2(range * math.cos(angle), range * math.sin(angle));

  factory Vec2.fromJson(Object? json) {
    final list = json as List<dynamic>;
    return Vec2((list[0] as num).toDouble(), (list[1] as num).toDouble());
  }

  final double x;
  final double y;

  static const Vec2 zero = Vec2(0, 0);

  Vec2 operator +(Vec2 o) => Vec2(x + o.x, y + o.y);
  Vec2 operator -(Vec2 o) => Vec2(x - o.x, y - o.y);
  Vec2 operator *(double s) => Vec2(x * s, y * s);
  Vec2 operator /(double s) => Vec2(x / s, y / s);
  Vec2 operator -() => Vec2(-x, -y);

  double dot(Vec2 o) => x * o.x + y * o.y;

  /// İki boyutlu çapraz çarpımın z bileşeni.
  double cross(Vec2 o) => x * o.y - y * o.x;

  double get length => math.sqrt(x * x + y * y);
  double get lengthSquared => x * x + y * y;

  /// +X ekseninden saat yönünün tersine ölçülen açı (radyan).
  double get angle => math.atan2(y, x);

  double distanceTo(Vec2 o) => (this - o).length;

  /// Birim vektör. Sıfır vektör için sıfır döner.
  Vec2 get normalized {
    final l = length;
    return l < 1e-12 ? Vec2.zero : Vec2(x / l, y / l);
  }

  /// Vektörü [theta] radyan kadar saat yönünün tersine döndürür.
  Vec2 rotated(double theta) {
    final c = math.cos(theta);
    final s = math.sin(theta);
    return Vec2(c * x - s * y, s * x + c * y);
  }

  /// 90 derece saat yönünün tersine dik vektör.
  Vec2 get perpendicular => Vec2(-y, x);

  Vec2 lerp(Vec2 o, double t) => Vec2(x + (o.x - x) * t, y + (o.y - y) * t);

  List<double> toJson() => [x, y];

  @override
  bool operator ==(Object other) =>
      other is Vec2 && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'Vec2(${x.toStringAsFixed(3)}, ${y.toStringAsFixed(3)})';
}

/// Açıyı (-pi, pi] aralığına indirger.
double normalizeAngle(double a) {
  var r = a % (2 * math.pi);
  if (r > math.pi) r -= 2 * math.pi;
  if (r <= -math.pi) r += 2 * math.pi;
  return r;
}

/// İki açı arasındaki işaretli en kısa fark (a - b).
double angleDiff(double a, double b) => normalizeAngle(a - b);

double degToRad(double deg) => deg * math.pi / 180.0;
double radToDeg(double rad) => rad * 180.0 / math.pi;

double mpsToKmh(double mps) => mps * 3.6;
double kmhToMps(double kmh) => kmh / 3.6;

double clampDouble(double v, double lo, double hi) =>
    v < lo ? lo : (v > hi ? hi : v);

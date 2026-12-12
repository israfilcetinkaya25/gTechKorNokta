import 'dart:math' as math;

/// Üç eksenli ölçüm (cihaz eksenlerinde).
typedef Vec3 = ({double x, double y, double z});

extension Vec3Ops on Vec3 {
  double get length => math.sqrt(x * x + y * y + z * z);

  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;

  Vec3 cross(Vec3 o) =>
      (x: y * o.z - z * o.y, y: z * o.x - x * o.z, z: x * o.y - y * o.x);

  Vec3 plus(Vec3 o) => (x: x + o.x, y: y + o.y, z: z + o.z);

  Vec3 minus(Vec3 o) => (x: x - o.x, y: y - o.y, z: z - o.z);

  Vec3 scaled(double k) => (x: x * k, y: y * k, z: z * k);

  /// Birim vektör; uzunluk sıfıra çok yakınsa null.
  Vec3? get normalized {
    final n = length;
    return n < 1e-9 ? null : scaled(1 / n);
  }

  List<double> toList() => [x, y, z];
}

Vec3? vec3FromJson(Object? json) {
  if (json is! List || json.length != 3) return null;
  return (
    x: (json[0] as num).toDouble(),
    y: (json[1] as num).toDouble(),
    z: (json[2] as num).toDouble(),
  );
}

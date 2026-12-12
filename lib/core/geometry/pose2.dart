import '../math/vec2.dart';

/// Düzlemde konum ve yönelim. [theta] radyan, +X ekseninden saat yönünün
/// tersine ölçülür.
class Pose2 {
  const Pose2(this.x, this.y, this.theta);

  factory Pose2.fromJson(Map<String, dynamic> json) => Pose2(
    (json['x'] as num).toDouble(),
    (json['y'] as num).toDouble(),
    (json['theta'] as num).toDouble(),
  );

  final double x;
  final double y;
  final double theta;

  static const Pose2 identity = Pose2(0, 0, 0);

  Vec2 get position => Vec2(x, y);

  /// Bu pozun yerel çerçevesindeki noktayı üst çerçeveye taşır.
  Vec2 toParent(Vec2 local) => local.rotated(theta) + position;

  /// Üst çerçevedeki noktayı bu pozun yerel çerçevesine taşır.
  Vec2 toLocal(Vec2 parent) => (parent - position).rotated(-theta);

  /// Üst çerçevedeki yön vektörünü (öteleme olmadan) yerel çerçeveye çevirir.
  Vec2 directionToLocal(Vec2 parent) => parent.rotated(-theta);

  /// Yerel yön vektörünü üst çerçeveye çevirir.
  Vec2 directionToParent(Vec2 local) => local.rotated(theta);

  /// Bu poz üst çerçevedeyken, [child] bu pozun çerçevesinde tanımlıysa
  /// child'ın üst çerçevedeki pozunu verir.
  Pose2 compose(Pose2 child) {
    final p = toParent(child.position);
    return Pose2(p.x, p.y, normalizeAngle(theta + child.theta));
  }

  /// İki poz arasında doğrusal ara değer (açı en kısa yoldan).
  Pose2 lerp(Pose2 o, double t) => Pose2(
    x + (o.x - x) * t,
    y + (o.y - y) * t,
    normalizeAngle(theta + angleDiff(o.theta, theta) * t),
  );

  Map<String, dynamic> toJson() => {'x': x, 'y': y, 'theta': theta};

  @override
  String toString() =>
      'Pose2(${x.toStringAsFixed(2)}, ${y.toStringAsFixed(2)}, '
      '${radToDeg(theta).toStringAsFixed(1)}°)';
}

import 'dart:math' as math;

import '../models/enums.dart';
import '../models/measurements.dart';

/// Modelin ham nesne algılaması (görüntü dik konuma getirilmiş haliyle).
class RawObjectDetection {
  const RawObjectDetection({
    required this.label,
    required this.score,
    required this.box,
  });

  /// Modelin ürettiği özgün etiket (ör. "person").
  final String label;

  /// Modelin güven puanı (0–1).
  final double score;
  final NormalizedBox box;
}

/// Kamera görüntüsündeki kutuları yön ve mesafe TAHMİNİNE çeviren saf
/// hesaplar. Buradaki mesafe hiçbir zaman ölçüm değildir.
abstract final class CameraGeometry {
  /// COCO etiketinden uygulamanın nesne sınıfına. İlgisiz etiketler
  /// (mobilya, yiyecek vb.) null döner ve hatta girmez.
  static ObjectClass? classOfLabel(String label) =>
      switch (label.trim().toLowerCase()) {
        'person' => ObjectClass.pedestrian,
        'bicycle' => ObjectClass.bicycle,
        'motorcycle' => ObjectClass.motorcycle,
        'car' => ObjectClass.car,
        'truck' => ObjectClass.truck,
        'bus' => ObjectClass.bus,
        'dog' || 'cat' || 'horse' || 'sheep' || 'cow' => ObjectClass.animal,
        _ => null,
      };

  /// Sınıfa göre TİPİK nesne yüksekliği (m). Örnek değerlerdir; gerçek
  /// nesnenin boyu bilinmez, bu yüzden bunlardan türetilen mesafe yalnızca
  /// kaba bir tahmindir.
  static double? typicalHeight(ObjectClass c) => switch (c) {
    ObjectClass.pedestrian => 1.7,
    ObjectClass.bicycle => 1.6,
    ObjectClass.motorcycle => 1.5,
    ObjectClass.car => 1.5,
    ObjectClass.truck => 3.2,
    ObjectClass.bus => 3.0,
    _ => null,
  };

  /// Dikey görüş açısı; [aspect] = görüntü genişliği / yüksekliği.
  static double verticalFov(double horizontalFov, double aspect) =>
      2 * math.atan(math.tan(horizontalFov / 2) / aspect);

  /// Kutunun merkezinin kamera eksenine göre yönü (radyan). Görüntünün
  /// solundaki nesne pozitif (saat yönünün tersi) açıdadır.
  static double azimuth(NormalizedBox box, double horizontalFov) =>
      math.atan((0.5 - box.centerX) * 2 * math.tan(horizontalFov / 2));

  /// Kutu yüksekliğinden iğne deliği modeliyle mesafe TAHMİNİ (m).
  ///
  /// Kutu görüntünün üst veya alt kenarına dayanıyorsa (nesne kesilmiş),
  /// çok küçükse ya da sınıfın tipik boyu bilinmiyorsa null döner; yerine
  /// sayı uydurulmaz.
  static double? estimateRange(
    NormalizedBox box,
    ObjectClass objectClass,
    double verticalFov,
  ) {
    final h = typicalHeight(objectClass);
    if (h == null) return null;
    const edge = 0.02;
    if (box.top <= edge || box.bottom >= 1 - edge) return null;
    if (box.height < 0.04) return null;
    final range = h / (box.height * 2 * math.tan(verticalFov / 2));
    return range.isFinite && range > 0 ? range : null;
  }

  /// Ham algılamaları hat ölçümlerine çevirir: ilgisiz etiketler ve
  /// [minScore] altındakiler atılır.
  static List<CameraDetection> toMeasurements(
    Iterable<RawObjectDetection> detections, {
    required double horizontalFov,
    required double aspect,
    required double minScore,
  }) {
    final vfov = verticalFov(horizontalFov, aspect);
    final out = <CameraDetection>[];
    for (final d in detections) {
      if (d.score < minScore) continue;
      final cls = classOfLabel(d.label);
      if (cls == null) continue;
      out.add(
        CameraDetection(
          objectClass: cls,
          confidence: d.score,
          rawLabel: d.label,
          bbox: d.box,
          azimuth: azimuth(d.box, horizontalFov),
          // Kutu kenarı belirsizliği ve kalibre edilmemiş görüş açısı.
          azimuthStd: math.max(0.03, 0.15 * d.box.width * horizontalFov),
          estimatedRange: estimateRange(d.box, cls, vfov),
        ),
      );
    }
    return out;
  }
}

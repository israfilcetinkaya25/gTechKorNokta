import 'dart:math' as math;

import '../../core/math/vec3.dart';
import '../models/app_models.dart';

/// Kalibrasyon adımının neden yapılamadığı.
enum CalibrationFailure {
  /// Yeterli sensör örneği gelmedi (sensör yok veya izin yok).
  notEnoughSamples,

  /// Telefon ölçüm sırasında hareket etti.
  moving,

  /// Ölçülen yer çekimi beklenen aralığın dışında (ivmeölçer güvenilmez).
  gravityOutOfRange,

  /// Yatay ivme, ileri yönü belirlemek için çok zayıf.
  accelerationTooWeak,
}

/// Dururken yapılan ölçümün sonucu.
class StationaryCalibration {
  const StationaryCalibration({
    required this.up,
    required this.gravity,
    required this.gyroBias,
    required this.accelSpread,
    required this.gyroSpread,
    required this.samples,
  });

  /// Cihaz eksenlerinde "yukarı" birim vektörü.
  final Vec3 up;

  /// Ölçülen yer çekimi ivmesi (m/s²).
  final double gravity;

  /// Jiroskopun durağan ortalaması (rad/s).
  final Vec3 gyroBias;

  /// Örneklerin ortalamadan sapması (m/s² ve rad/s); ölçüm kalitesi.
  final double accelSpread;
  final double gyroSpread;
  final int samples;
}

/// Telefon montajı kalibrasyonunun saf hesapları. Sensör okuma ve saklama
/// bu katmanın işi değildir.
abstract final class MountCalibration {
  static const int minSamples = 20;

  /// Durağan sayılmak için izin verilen en büyük sapmalar.
  static const double maxAccelSpread = 0.35;
  static const double maxGyroSpread = 0.03;

  /// Gerçek bir jiroskop sapması bundan büyük olmaz; daha büyüğü dönüştür.
  static const double maxGyroBias = 0.1;

  static const double minGravity = 9.3;
  static const double maxGravity = 10.3;

  /// İleri yönün belirlenebilmesi için gereken en küçük yatay ivme (m/s²).
  static const double minForwardAcceleration = 0.6;

  static Vec3 _mean(List<Vec3> v) {
    var x = 0.0, y = 0.0, z = 0.0;
    for (final s in v) {
      x += s.x;
      y += s.y;
      z += s.z;
    }
    return (x: x / v.length, y: y / v.length, z: z / v.length);
  }

  /// Örneklerin ortalamaya uzaklığının karekök ortalaması.
  static double _spread(List<Vec3> v, Vec3 mean) {
    var sum = 0.0;
    for (final s in v) {
      final d = s.minus(mean);
      sum += d.dot(d);
    }
    return math.sqrt(sum / v.length);
  }

  /// Araç ve telefon dururken toplanan örneklerden eğimi ve jiroskop
  /// sapmasını hesaplar. Koşullar sağlanmıyorsa sonuç üretmez.
  static (StationaryCalibration?, CalibrationFailure?) stationary(
    List<Vec3> accel,
    List<Vec3> gyro,
  ) {
    if (accel.length < minSamples || gyro.length < minSamples) {
      return (null, CalibrationFailure.notEnoughSamples);
    }
    final a = _mean(accel);
    final w = _mean(gyro);
    final accelSpread = _spread(accel, a);
    final gyroSpread = _spread(gyro, w);
    if (accelSpread > maxAccelSpread ||
        gyroSpread > maxGyroSpread ||
        w.length > maxGyroBias) {
      return (null, CalibrationFailure.moving);
    }
    final g = a.length;
    final up = a.normalized;
    if (up == null || g < minGravity || g > maxGravity) {
      return (null, CalibrationFailure.gravityOutOfRange);
    }
    return (
      StationaryCalibration(
        up: up,
        gravity: g,
        gyroBias: w,
        accelSpread: accelSpread,
        gyroSpread: gyroSpread,
        samples: math.min(accel.length, gyro.length),
      ),
      null,
    );
  }

  /// Araç düz bir hatta HIZLANIRKEN toplanan ivme örneklerinden, cihaz
  /// eksenlerinde aracın ileri yönünü hesaplar. Ortalama yatay ivme
  /// yeterince büyük değilse sonuç üretmez.
  static (Vec3?, CalibrationFailure?) forward(
    List<Vec3> accel, {
    required Vec3 up,
    required double gravity,
  }) {
    if (accel.length < minSamples) {
      return (null, CalibrationFailure.notEnoughSamples);
    }
    final linear = _mean(accel).minus(up.scaled(gravity));
    final horizontal = linear.minus(up.scaled(linear.dot(up)));
    if (horizontal.length < minForwardAcceleration) {
      return (null, CalibrationFailure.accelerationTooWeak);
    }
    return (horizontal.normalized, null);
  }

  /// Ham ivme örneğinden aracın boyuna (ileri +) ve yanal (sol +) ivmesi
  /// (m/s²). İleri yön kalibre edilmediyse null.
  static ({double longitudinal, double lateral})? vehicleAcceleration(
    Vec3 accel,
    CalibrationProfile c,
  ) {
    final up = c.mountUp, fwd = c.mountForward, g = c.gravity;
    if (up == null || fwd == null || g == null) return null;
    final linear = accel.minus(up.scaled(g));
    // Araç çerçevesi: X ileri, Y sol, Z yukarı → sol = yukarı × ileri.
    final left = up.cross(fwd);
    return (longitudinal: linear.dot(fwd), lateral: linear.dot(left));
  }

  /// Ekran normalinin düşeyle yaptığı açı (rad): 0 = telefon sırtüstü
  /// yatık, π/2 = dik.
  static double tilt(Vec3 up) => math.acos(up.z.clamp(-1.0, 1.0));

  /// Telefonun ekran düzleminde yana yatışı (rad): 0 = üst kenar yukarıda.
  /// Telefon yatıkken (ekran yukarı / aşağı) tanımsızdır ve null döner.
  static double? roll(Vec3 up) {
    if (math.sqrt(up.x * up.x + up.y * up.y) < 0.2) return null;
    return math.atan2(up.x, up.y);
  }
}

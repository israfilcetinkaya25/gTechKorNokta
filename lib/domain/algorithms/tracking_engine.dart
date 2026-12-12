import 'dart:math' as math;

import '../../core/geometry/pose2.dart';
import '../../core/math/vec2.dart';
import '../models/enums.dart';
import '../models/objects.dart';

/// Takip motoruna verilen konum ölçümü (odometri çerçevesinde).
class TrackerDetection {
  const TrackerDetection({
    required this.sensorId,
    required this.sensorType,
    required this.position,
    required this.rxx,
    required this.rxy,
    required this.ryy,
    this.lineOfSight,
    this.radialVelocity,
    this.radialVelocityStd,
    this.sensorVelocity = Vec2.zero,
    this.rangeIsEstimate = false,
    this.objectClass,
    this.classConfidence,
  });

  /// Görüş hattı açısı ve hat boyunca/dik belirsizliklerden kovaryans kurar.
  factory TrackerDetection.fromPolarNoise({
    required String sensorId,
    required SensorType sensorType,
    required Vec2 position,
    required double losAngle,
    required double stdAlong,
    required double stdAcross,
    Vec2? lineOfSight,
    double? radialVelocity,
    double? radialVelocityStd,
    Vec2 sensorVelocity = Vec2.zero,
    bool rangeIsEstimate = false,
    ObjectClass? objectClass,
    double? classConfidence,
  }) {
    final c = math.cos(losAngle);
    final s = math.sin(losAngle);
    final a2 = stdAlong * stdAlong;
    final c2 = stdAcross * stdAcross;
    return TrackerDetection(
      sensorId: sensorId,
      sensorType: sensorType,
      position: position,
      rxx: c * c * a2 + s * s * c2,
      rxy: c * s * (a2 - c2),
      ryy: s * s * a2 + c * c * c2,
      lineOfSight: lineOfSight,
      radialVelocity: radialVelocity,
      radialVelocityStd: radialVelocityStd,
      sensorVelocity: sensorVelocity,
      rangeIsEstimate: rangeIsEstimate,
      objectClass: objectClass,
      classConfidence: classConfidence,
    );
  }

  final String sensorId;
  final SensorType sensorType;
  final Vec2 position;

  /// Ölçüm kovaryansı (m²).
  final double rxx;
  final double rxy;
  final double ryy;

  /// Sensörden hedefe birim vektör (odometri çerçevesinde).
  final Vec2? lineOfSight;
  final double? radialVelocity;
  final double? radialVelocityStd;

  /// Sensörün yere göre hızı (odometri çerçevesi eksenlerinde).
  final Vec2 sensorVelocity;
  final bool rangeIsEstimate;
  final ObjectClass? objectClass;
  final double? classConfidence;
}

/// Yalnızca yön ve sınıf veren ölçüm (kamera). Konum güncellemez; mevcut
/// bir takibe sınıf bilgisi kazandırır.
class BearingDetection {
  const BearingDetection({
    required this.sensorId,
    required this.sensorPosition,
    required this.bearing,
    required this.bearingStd,
    required this.objectClass,
    required this.confidence,
    required this.maxRange,
  });

  final String sensorId;

  /// Sensörün odometri çerçevesindeki konumu.
  final Vec2 sensorPosition;

  /// Hedefin odometri çerçevesindeki yönü (radyan).
  final double bearing;
  final double bearingStd;
  final ObjectClass objectClass;
  final double confidence;
  final double maxRange;
}

class _Track {
  _Track({
    required this.id,
    required this.x,
    required this.p,
    required this.time,
    required this.synthetic,
  }) : firstTime = time,
       lastUpdateTime = time;

  final int id;

  /// Durum: [px, py, vx, vy] (odometri çerçevesi).
  final List<double> x;

  /// 4x4 kovaryans (satır öncelikli).
  final List<double> p;

  /// Durumun ait olduğu zaman.
  double time;
  final double firstTime;
  double lastUpdateTime;
  final bool synthetic;
  int hits = 1;
  bool confirmed = false;
  bool rangeIsEstimate = false;

  /// Yön bilgisi veren bir sensör bu takibe katkı verdi mi.
  bool bearingKnown = false;
  final Map<ObjectClass, double> classVotes = {};
  final Set<String> sensorIds = {};

  double get posStd => math.sqrt(math.max(0, (p[0] + p[5]) / 2));
}

/// Takip motoru ayarları.
class TrackingConfig {
  const TrackingConfig({
    this.accelerationNoise = 2.0,
    this.gateMahalanobisSq = 11.8,
    this.gateDistance = 6.0,
    this.confirmHits = 3,
    this.tentativeTimeout = 0.6,
    this.confirmedTimeout = 1.0,
    this.coastingAfter = 0.35,
    this.maxOutOfSequence = 0.25,
    this.maxTracks = 64,
    this.mergeDistance = 1.2,
  });

  /// Sabit hız modelinin süreç gürültüsü (beklenen ivme, m/s²).
  final double accelerationNoise;
  final double gateMahalanobisSq;
  final double gateDistance;

  /// Takibin doğrulanması için gereken ölçüm sayısı.
  final int confirmHits;
  final double tentativeTimeout;
  final double confirmedTimeout;

  /// Bu süreden uzun ölçümsüz kalan takip "tahmini" olarak işaretlenir.
  final double coastingAfter;

  /// Kabul edilen en büyük sıra dışı (gecikmiş) ölçüm yaşı (s).
  final double maxOutOfSequence;
  final int maxTracks;
  final double mergeDistance;
}

/// Çok hedefli takip motoru.
///
/// Her hedef için sabit hız modelli doğrusal Kalman filtresi kullanır.
/// Ölçüm–takip eşleştirmesi, Mahalanobis mesafesine göre sıralı açgözlü
/// (greedy) en yakın komşu yöntemidir. Takipler aracın dönüşünden
/// etkilenmemesi için odometri çerçevesinde tutulur.
///
/// Gerçek ve sentetik kaynaklı ölçümler ayrı takip kümelerinde tutulur;
/// hiçbir zaman aynı hedefte birleştirilmez.
class ObjectTrackingEngine {
  ObjectTrackingEngine({this.config = const TrackingConfig()});

  final TrackingConfig config;
  final List<_Track> _tracks = [];
  int _nextId = 1;

  int get trackCount => _tracks.length;

  void reset() {
    _tracks.clear();
    _nextId = 1;
  }

  // ---- Kalman filtresi -------------------------------------------------

  void _predict(_Track t, double toTime) {
    final dt = toTime - t.time;
    if (dt <= 0) return;
    final x = t.x;
    final p = t.p;
    x[0] += x[2] * dt;
    x[1] += x[3] * dt;
    // P = F P Fᵀ; F = [I, dt·I; 0, I]
    for (var axis = 0; axis < 2; axis++) {
      final v = axis + 2;
      // Satır işlemleri: satır(axis) += dt * satır(v)
      for (var c = 0; c < 4; c++) {
        p[axis * 4 + c] += dt * p[v * 4 + c];
      }
    }
    for (var axis = 0; axis < 2; axis++) {
      final v = axis + 2;
      // Sütun işlemleri: sütun(axis) += dt * sütun(v)
      for (var r = 0; r < 4; r++) {
        p[r * 4 + axis] += dt * p[r * 4 + v];
      }
    }
    final q = config.accelerationNoise * config.accelerationNoise;
    final dt2 = dt * dt;
    final q11 = q * dt2 * dt2 / 4;
    final q12 = q * dt2 * dt / 2;
    final q22 = q * dt2;
    for (var axis = 0; axis < 2; axis++) {
      final v = axis + 2;
      p[axis * 4 + axis] += q11;
      p[axis * 4 + v] += q12;
      p[v * 4 + axis] += q12;
      p[v * 4 + v] += q22;
    }
    t.time = toTime;
  }

  /// Yeniliğin (innovation) Mahalanobis mesafesinin karesi; kapı dışıysa
  /// null. [lag], ölçümün takip zamanından ne kadar eski olduğudur.
  double? _gate(_Track t, TrackerDetection d, double lag) {
    final px = t.x[0] - t.x[2] * lag;
    final py = t.x[1] - t.x[3] * lag;
    final yx = d.position.x - px;
    final yy = d.position.y - py;
    if (yx * yx + yy * yy > config.gateDistance * config.gateDistance) {
      return null;
    }
    final sxx = t.p[0] + d.rxx;
    final sxy = t.p[1] + d.rxy;
    final syy = t.p[5] + d.ryy;
    final det = sxx * syy - sxy * sxy;
    if (det <= 1e-12) return null;
    final d2 = (yx * yx * syy - 2 * yx * yy * sxy + yy * yy * sxx) / det;
    return d2 <= config.gateMahalanobisSq ? d2 : null;
  }

  void _updatePosition(_Track t, TrackerDetection d, double lag) {
    final x = t.x;
    final p = t.p;
    final yx = d.position.x - (x[0] - x[2] * lag);
    final yy = d.position.y - (x[1] - x[3] * lag);
    final sxx = p[0] + d.rxx;
    final sxy = p[1] + d.rxy;
    final syy = p[5] + d.ryy;
    final det = sxx * syy - sxy * sxy;
    if (det <= 1e-12) return;
    final ixx = syy / det;
    final ixy = -sxy / det;
    final iyy = sxx / det;
    // K = P Hᵀ S⁻¹ (4x2)
    final k = List<double>.filled(8, 0);
    for (var r = 0; r < 4; r++) {
      final a = p[r * 4];
      final b = p[r * 4 + 1];
      k[r * 2] = a * ixx + b * ixy;
      k[r * 2 + 1] = a * ixy + b * iyy;
    }
    for (var r = 0; r < 4; r++) {
      x[r] += k[r * 2] * yx + k[r * 2 + 1] * yy;
    }
    // P = P − K (H P); H P = P'nin ilk iki satırı
    final row0 = p.sublist(0, 4);
    final row1 = p.sublist(4, 8);
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        p[r * 4 + c] -= k[r * 2] * row0[c] + k[r * 2 + 1] * row1[c];
      }
    }
    _symmetrize(p);
  }

  /// Radar radyal hızıyla skaler güncelleme: z = los · (v − v_sensör).
  void _updateDoppler(_Track t, TrackerDetection d) {
    final los = d.lineOfSight;
    final vr = d.radialVelocity;
    if (los == null || vr == null) return;
    final x = t.x;
    final p = t.p;
    final std = d.radialVelocityStd ?? 0.3;
    final predicted =
        los.x * (x[2] - d.sensorVelocity.x) +
        los.y * (x[3] - d.sensorVelocity.y);
    final y = vr - predicted;
    final pht = List<double>.generate(
      4,
      (r) => p[r * 4 + 2] * los.x + p[r * 4 + 3] * los.y,
    );
    final s = los.x * pht[2] + los.y * pht[3] + std * std;
    if (s <= 1e-12) return;
    // Aşırı tutarsız hız ölçümleri (ör. yanlış eşleşme) kullanılmaz.
    if (y * y > 16 * s) return;
    final hp = List<double>.generate(
      4,
      (c) => los.x * p[2 * 4 + c] + los.y * p[3 * 4 + c],
    );
    for (var r = 0; r < 4; r++) {
      final k = pht[r] / s;
      x[r] += k * y;
      for (var c = 0; c < 4; c++) {
        p[r * 4 + c] -= k * hp[c];
      }
    }
    _symmetrize(p);
  }

  static void _symmetrize(List<double> p) {
    for (var r = 0; r < 4; r++) {
      for (var c = r + 1; c < 4; c++) {
        final m = (p[r * 4 + c] + p[c * 4 + r]) / 2;
        p[r * 4 + c] = m;
        p[c * 4 + r] = m;
      }
      if (p[r * 4 + r] < 1e-9) p[r * 4 + r] = 1e-9;
    }
  }

  // ---- Ölçüm işleme ----------------------------------------------------

  /// Tek sensörün [time] anına ait konum ölçümlerini işler.
  void update(
    double time,
    List<TrackerDetection> detections, {
    required bool synthetic,
  }) {
    final candidates = <_Track>[];
    final lags = <_Track, double>{};
    for (final t in _tracks) {
      if (t.synthetic != synthetic) continue;
      final lag = t.time - time;
      if (lag > config.maxOutOfSequence) continue;
      if (lag <= 0) {
        _predict(t, time);
        lags[t] = 0;
      } else {
        lags[t] = lag;
      }
      candidates.add(t);
    }

    // Aday eşleşmeler, en iyi (küçük) mesafeden başlayarak atanır.
    final pairs = <(double, int, int)>[];
    for (var di = 0; di < detections.length; di++) {
      for (var ti = 0; ti < candidates.length; ti++) {
        final d2 = _gate(candidates[ti], detections[di], lags[candidates[ti]]!);
        if (d2 != null) pairs.add((d2, di, ti));
      }
    }
    pairs.sort((a, b) => a.$1.compareTo(b.$1));
    final usedDet = <int>{};
    final usedTrack = <int>{};
    for (final (_, di, ti) in pairs) {
      if (usedDet.contains(di) || usedTrack.contains(ti)) continue;
      usedDet.add(di);
      usedTrack.add(ti);
      final t = candidates[ti];
      final d = detections[di];
      _updatePosition(t, d, lags[t]!);
      _updateDoppler(t, d);
      t.hits++;
      if (time > t.lastUpdateTime) t.lastUpdateTime = time;
      t.sensorIds.add(d.sensorId);
      t.bearingKnown = true;
      // Gerçek bir mesafe ölçümü geldiğinde "tahmini mesafe" işareti kalkar.
      t.rangeIsEstimate = t.rangeIsEstimate && d.rangeIsEstimate;
      if (!t.confirmed && t.hits >= config.confirmHits) t.confirmed = true;
      _vote(t, d.objectClass, d.classConfidence);
    }

    for (var di = 0; di < detections.length; di++) {
      if (usedDet.contains(di)) continue;
      if (_tracks.length >= config.maxTracks) break;
      _startTrack(time, detections[di], synthetic);
    }
  }

  /// Yalnızca mesafe veren, yanal konumu koni genişliği kadar belirsiz
  /// ölçümü (ultrasonik/ToF) işler.
  ///
  /// Koninin içinde ve ölçülen mesafeyle uyumlu bir takip varsa ölçüm o
  /// takibin yönünde yalnızca mesafe bilgisi olarak uygulanır; böylece aynı
  /// nesne için sensör ekseninde ikinci bir takip açılmaz. Uygun takip yoksa
  /// sensör ekseni üzerinde, geniş yanal belirsizlikle yeni takip başlatılır.
  void updateRangeOnly(
    double time, {
    required String sensorId,
    required SensorType sensorType,
    required Vec2 sensorPosition,
    required double axisAngle,
    required double fov,
    required double range,
    required double rangeStd,
    required bool synthetic,
  }) {
    _Track? best;
    var bestErr = double.infinity;
    var bestBearing = axisAngle;
    var bestLag = 0.0;
    for (final t in _tracks) {
      if (t.synthetic != synthetic) continue;
      // Yönü bilinmeyen takipler yalnızca kendi sensörüyle güncellenir;
      // farklı sensörlerin mesafeleri farklı nesnelere ait olabilir.
      if (!t.bearingKnown &&
          !(t.sensorIds.length == 1 && t.sensorIds.contains(sensorId))) {
        continue;
      }
      var lag = t.time - time;
      if (lag > config.maxOutOfSequence) continue;
      if (lag <= 0) {
        _predict(t, time);
        lag = 0;
      }
      final rel = Vec2(
        t.x[0] - t.x[2] * lag - sensorPosition.x,
        t.x[1] - t.x[3] * lag - sensorPosition.y,
      );
      final bearing = rel.angle;
      if (angleDiff(bearing, axisAngle).abs() > fov / 2 + 0.12) continue;
      final err = (rel.length - range).abs();
      final tolerance = clampDouble(3 * rangeStd + 2 * t.posStd, 0.6, 1.0);
      if (err <= tolerance && err < bestErr) {
        bestErr = err;
        best = t;
        bestBearing = bearing;
        bestLag = lag;
      }
    }
    if (best != null) {
      final d = TrackerDetection.fromPolarNoise(
        sensorId: sensorId,
        sensorType: sensorType,
        position: sensorPosition + Vec2.polar(range, bestBearing),
        losAngle: bestBearing,
        stdAlong: rangeStd,
        // Yanal bilgi yok: çok geniş belirsizlik, durumu yanal yönde
        // değiştirmez.
        stdAcross: 8.0,
      );
      _updatePosition(best, d, bestLag);
      best.hits++;
      if (time > best.lastUpdateTime) best.lastUpdateTime = time;
      best.sensorIds.add(sensorId);
      if (!best.confirmed && best.hits >= config.confirmHits) {
        best.confirmed = true;
      }
      return;
    }
    if (_tracks.length >= config.maxTracks) return;
    _startTrack(
      time,
      TrackerDetection.fromPolarNoise(
        sensorId: sensorId,
        sensorType: sensorType,
        position: sensorPosition + Vec2.polar(range, axisAngle),
        losAngle: axisAngle,
        stdAlong: rangeStd,
        stdAcross: math.max(0.15, range * math.tan(fov / 2) * 0.6),
      ),
      synthetic,
      bearingKnown: false,
    );
  }

  void _startTrack(
    double time,
    TrackerDetection d,
    bool synthetic, {
    bool bearingKnown = true,
  }) {
    var vx = 0.0;
    var vy = 0.0;
    final los = d.lineOfSight;
    final vr = d.radialVelocity;
    if (los != null && vr != null) {
      // Radyal bileşen biliniyor; teğet bileşen bilinmediği için 0 alınır
      // ve geniş hız belirsizliğiyle temsil edilir.
      vx = d.sensorVelocity.x + los.x * vr;
      vy = d.sensorVelocity.y + los.y * vr;
    }
    const velVar = 36.0;
    final p = List<double>.filled(16, 0);
    p[0] = d.rxx;
    p[1] = d.rxy;
    p[4] = d.rxy;
    p[5] = d.ryy;
    p[10] = velVar;
    p[15] = velVar;
    final t = _Track(
      id: _nextId++,
      x: [d.position.x, d.position.y, vx, vy],
      p: p,
      time: time,
      synthetic: synthetic,
    );
    t.sensorIds.add(d.sensorId);
    t.bearingKnown = bearingKnown;
    t.rangeIsEstimate = d.rangeIsEstimate;
    _vote(t, d.objectClass, d.classConfidence);
    _tracks.add(t);
  }

  static void _vote(_Track t, ObjectClass? c, double? confidence) {
    if (c == null || c == ObjectClass.unknown) return;
    t.classVotes.updateAll((_, v) => v * 0.97);
    t.classVotes[c] = (t.classVotes[c] ?? 0) + (confidence ?? 0.5);
  }

  /// Yön/sınıf ölçümlerini (kamera) en uygun takiplere sınıf oyu olarak
  /// işler. Konum durumunu değiştirmez.
  void classify(
    double time,
    List<BearingDetection> detections, {
    required bool synthetic,
  }) {
    for (final d in detections) {
      _Track? best;
      var bestErr = double.infinity;
      for (final t in _tracks) {
        if (t.synthetic != synthetic) continue;
        final dt = clampDouble(time - t.time, -config.maxOutOfSequence, 1.0);
        final pos = Vec2(t.x[0] + t.x[2] * dt, t.x[1] + t.x[3] * dt);
        final rel = pos - d.sensorPosition;
        final range = rel.length;
        if (range > d.maxRange * 1.1 || range < 0.2) continue;
        // Takibin konum belirsizliği de açı toleransına eklenir.
        final tolerance =
            math.max(3 * d.bearingStd, 0.07) +
            math.atan2(math.max(t.posStd, 0.4), range);
        final err = angleDiff(rel.angle, d.bearing).abs();
        if (err <= tolerance && err < bestErr) {
          bestErr = err;
          best = t;
        }
      }
      if (best != null) {
        _vote(best, d.objectClass, d.confidence);
        best.sensorIds.add(d.sensorId);
      }
    }
  }

  /// Süresi dolan takipleri siler ve aynı nesneye ait yinelenen takipleri
  /// birleştirir.
  void prune(double now) {
    _tracks.removeWhere((t) {
      final idle = now - t.lastUpdateTime;
      if (t.posStd > 8) return true;
      return idle >
          (t.confirmed ? config.confirmedTimeout : config.tentativeTimeout);
    });

    final remove = <_Track>{};
    for (var i = 0; i < _tracks.length; i++) {
      final a = _tracks[i];
      // Yönü bilinmeyen takipler birleştirilmez; her biri kendi sensörünün
      // mesafe ölçümünü temsil eder.
      if (!a.confirmed || !a.bearingKnown || remove.contains(a)) continue;
      for (var j = i + 1; j < _tracks.length; j++) {
        final b = _tracks[j];
        if (!b.confirmed ||
            !b.bearingKnown ||
            b.synthetic != a.synthetic ||
            remove.contains(b)) {
          continue;
        }
        final dt = a.time - b.time;
        final dx = a.x[0] - (b.x[0] + b.x[2] * dt);
        final dy = a.x[1] - (b.x[1] + b.x[3] * dt);
        final dvx = a.x[2] - b.x[2];
        final dvy = a.x[3] - b.x[3];
        if (dx * dx + dy * dy < config.mergeDistance * config.mergeDistance &&
            dvx * dvx + dvy * dvy < 2.5 * 2.5) {
          final loser = a.hits >= b.hits ? b : a;
          final winner = identical(loser, a) ? b : a;
          winner.sensorIds.addAll(loser.sensorIds);
          loser.classVotes.forEach((c, v) {
            winner.classVotes[c] = (winner.classVotes[c] ?? 0) + v;
          });
          remove.add(loser);
        }
      }
    }
    if (remove.isNotEmpty) _tracks.removeWhere(remove.contains);
  }

  /// Takipleri [now] anına öngörerek araç çerçevesinde dışa verir. İç durum
  /// değiştirilmez.
  List<TrackedObject> export({
    required double now,
    required Pose2 egoPose,
    required Vec2 egoVelocity,
    required double egoYawRate,
    bool includeTentative = false,
  }) {
    final out = <TrackedObject>[];
    for (final t in _tracks) {
      if (!t.confirmed && !includeTentative) continue;
      final dt = clampDouble(now - t.time, 0, config.confirmedTimeout);
      final posOdom = Vec2(t.x[0] + t.x[2] * dt, t.x[1] + t.x[3] * dt);
      final velOdom = Vec2(t.x[2], t.x[3]);
      final pos = egoPose.toLocal(posOdom);
      final vel = egoPose.directionToLocal(velOdom);
      // Dönen araç çerçevesinde görünen (bağıl) hız.
      final rel =
          egoPose.directionToLocal(velOdom - egoVelocity) -
          pos.perpendicular * egoYawRate;
      final idle = math.max(0.0, now - t.lastUpdateTime);
      final posVar = (t.p[0] + t.p[5]) / 2 + (t.p[10] + t.p[15]) / 2 * dt * dt;
      final posStd = math.sqrt(math.max(0, posVar));

      var cls = ObjectClass.unknown;
      var clsConf = 0.0;
      if (t.classVotes.isNotEmpty) {
        var total = 0.0;
        var top = 0.0;
        t.classVotes.forEach((c, v) {
          total += v;
          if (v > top) {
            top = v;
            cls = c;
          }
        });
        clsConf = top / (total + 0.5);
        if (top < 0.5) {
          cls = ObjectClass.unknown;
          clsConf = 0;
        }
      }

      final hitFactor = math.min(1.0, t.hits / 6);
      final fresh = math.exp(-idle / 0.8);
      final certainty = 1 / (1 + (posStd / 1.5) * (posStd / 1.5));
      final confidence = clampDouble(
        hitFactor * fresh * certainty * (t.confirmed ? 1 : 0.5),
        0,
        1,
      );

      // Hız kovaryansının araç eksenlerine döndürülmesi.
      final c = math.cos(egoPose.theta);
      final sn = math.sin(egoPose.theta);
      final pvx = t.p[10];
      final pvxy = t.p[11];
      final pvy = t.p[15];
      final varX = c * c * pvx + 2 * c * sn * pvxy + sn * sn * pvy;
      final varY = sn * sn * pvx - 2 * c * sn * pvxy + c * c * pvy;

      out.add(
        TrackedObject(
          trackId: t.id,
          position: pos,
          velocity: vel,
          relativeVelocity: rel,
          positionStd: posStd,
          objectClass: cls,
          classConfidence: clsConf,
          confidence: confidence,
          age: math.max(0, now - t.firstTime),
          timeSinceUpdate: idle,
          hits: t.hits,
          confirmed: t.confirmed,
          coasting: idle > config.coastingAfter,
          synthetic: t.synthetic,
          sensorIds: Set.unmodifiable(t.sensorIds),
          rangeIsEstimate: t.rangeIsEstimate,
          bearingAmbiguous: !t.bearingKnown,
          velocityStd: Vec2(
            math.sqrt(math.max(0, varX)),
            math.sqrt(math.max(0, varY)),
          ),
        ),
      );
    }
    return out;
  }
}

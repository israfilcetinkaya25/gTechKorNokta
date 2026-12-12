import 'dart:math' as math;

import '../../core/geometry/polygon.dart';
import '../../core/geometry/pose2.dart';
import '../../core/math/vec2.dart';
import '../models/enums.dart';
import '../models/objects.dart';
import '../models/risk.dart';
import '../models/sensor.dart';
import '../models/vehicle.dart';

/// İki noktasal cismin en yakın geçiş (CPA) analizi sonucu.
class CpaResult {
  const CpaResult({required this.time, required this.distance});

  /// En yakın geçişe kalan süre (s); cisimler uzaklaşıyorsa 0.
  final double time;

  /// En yakın geçişteki mesafe (m).
  final double distance;
}

/// Bağıl konum ve bağıl hızdan en yakın geçiş noktasını hesaplar
/// (sabit hız varsayımıyla, vektörel analiz).
CpaResult closestPointOfApproach(Vec2 relativePosition, Vec2 relativeVelocity) {
  final v2 = relativeVelocity.lengthSquared;
  if (v2 < 1e-9) {
    return CpaResult(time: 0, distance: relativePosition.length);
  }
  final t = math.max(0.0, -relativePosition.dot(relativeVelocity) / v2);
  return CpaResult(
    time: t,
    distance: (relativePosition + relativeVelocity * t).length,
  );
}

/// Sabit hız ve sabit dönüş hızı (CTRV) modeliyle aracın [t] saniye sonraki
/// pozu, şimdiki araç çerçevesinde.
Pose2 predictEgoPose(double speed, double yawRate, double t) {
  if (yawRate.abs() < 1e-4) return Pose2(speed * t, 0, 0);
  final theta = yawRate * t;
  final r = speed / yawRate;
  return Pose2(r * math.sin(theta), r * (1 - math.cos(theta)), theta);
}

class _Coverage {
  const _Coverage(this.all, this.ranging);

  final Set<String> all;
  final Set<String> ranging;
}

/// Risk hesaplama motoru.
///
/// Girdi olarak yalnızca araç profilini, sensörlerden kestirilen araç
/// durumunu, takip edilen hedefleri ve sensör sağlık durumunu alır.
/// Simülasyonun gerçek nesne konumlarına erişmez. Her sonuç, hangi kuralın
/// tetiklendiğini açıklayan nedenlerle birlikte üretilir.
///
/// Kurallar ve eşikler deneyseldir (bkz. [RiskConfig]).
class RiskEngine {
  RiskEngine({this.config = const RiskConfig()});

  RiskConfig config;

  /// Hedefin kapladığı alan için kullanılan yarıçap (m). Takip konumu
  /// hedefin sensöre en yakın yüzey noktasını temsil ettiğinden küçük
  /// tutulur.
  static const double targetRadius = 0.3;

  VehicleProfile? _profile;
  final Map<ZoneSide, _Coverage> _coverageBySide = {};

  VehicleProfile? get profile => _profile;

  void setProfile(VehicleProfile profile) {
    _profile = profile;
    _coverageBySide.clear();
    for (final zone in profile.zones) {
      if (!zone.enabled) continue;
      final polygon = _zonePolygon(zone, profile.geometry, 0);
      final entry = _coverageBySide.putIfAbsent(
        zone.side,
        () => _Coverage({}, {}),
      );
      for (final s in profile.sensors) {
        if (!s.enabled || !s.isPerception) continue;
        final cov = s.coveragePolygon(segments: 10);
        if (cov.isEmpty || !Geometry.polygonsIntersect(cov, polygon)) continue;
        entry.all.add(s.id);
        if (s.type != SensorType.camera) entry.ranging.add(s.id);
      }
    }
  }

  static List<Vec2> _zonePolygon(
    RiskZone zone,
    VehicleGeometry g,
    double articulation,
  ) {
    final t = g.trailer;
    if (!zone.attachedToTrailer || t == null) return zone.polygon;
    return Geometry.transform(zone.polygon, Pose2(t.hitchX, 0, -articulation));
  }

  static double _distance(List<List<Vec2>> bodies, Vec2 p) {
    var best = double.infinity;
    for (final b in bodies) {
      best = math.min(best, Geometry.distancePointPolygon(b, p));
    }
    return math.max(0, best - targetRadius);
  }

  /// Hiçbir bölgede olmayan hedefin araca göre tarafı.
  static ZoneSide _geometricSide(VehicleGeometry g, Vec2 p) {
    // Gövde boyunca yanda duran hedef, ne kadar yakın olursa olsun yandadır.
    if (p.x >= g.rearX && p.x <= g.frontX) {
      return p.y >= 0 ? ZoneSide.left : ZoneSide.right;
    }
    if (p.y.abs() <= g.halfWidth + 0.3) {
      return p.x > g.frontX ? ZoneSide.front : ZoneSide.rear;
    }
    return p.y > 0 ? ZoneSide.left : ZoneSide.right;
  }

  static bool _isVulnerable(ObjectClass c) =>
      c == ObjectClass.pedestrian ||
      c == ObjectClass.bicycle ||
      c == ObjectClass.motorcycle ||
      c == ObjectClass.animal ||
      c == ObjectClass.unknown;

  RiskSummary evaluate({
    required double now,
    required VehicleState ego,
    required List<TrackedObject> tracks,
    required Map<String, SensorStatus> sensorStatus,
  }) {
    final profile = _profile;
    if (profile == null) return RiskSummary.empty(now);
    final g = profile.geometry;
    final cfg = config;
    final assessments = <RiskAssessment>[];

    final egoSpeed = ego.speed.abs() < 0.05 ? 0.0 : ego.speed;
    final egoMoving = egoSpeed.abs() > cfg.egoMovingSpeed;
    final reversing = ego.gear == Gear.reverse || egoSpeed < -0.05;
    final turningLeft = ego.yawRate > 0.08 && egoMoving;
    final turningRight = ego.yawRate < -0.08 && egoMoving;

    // Tahmin ufku boyunca araç (ve treyler) gövdesinin süpürdüğü konumlar.
    final steps = (cfg.predictionHorizon / cfg.predictionStep).round();
    final trailerLocal = g.trailerPolygon(ego.articulation);
    final bodiesAt = List<List<List<Vec2>>>.generate(steps + 1, (i) {
      final pose = predictEgoPose(
        egoSpeed,
        ego.yawRate,
        i * cfg.predictionStep,
      );
      return [
        Geometry.transform(g.bodyPolygon, pose),
        if (trailerLocal != null) Geometry.transform(trailerLocal, pose),
      ];
    });

    final zonePolygons = {
      for (final z in profile.zones)
        if (z.enabled) z: _zonePolygon(z, g, ego.articulation),
    };

    for (final track in tracks) {
      if (!track.confirmed) continue;
      final p0 = track.position;
      // İstatistiksel olarak anlamsız (belirsizliğinin iki katından küçük)
      // hız bileşenleri ileriye taşınmaz; aksi halde yakın ve paralel duran
      // nesnelerde hız gürültüsü sahte çarpışma öngörüsü üretir.
      final vg = Vec2(
        track.velocity.x.abs() < 2 * track.velocityStd.x ? 0 : track.velocity.x,
        track.velocity.y.abs() < 2 * track.velocityStd.y ? 0 : track.velocity.y,
      );
      final objectMoving = vg.length > 0.3;

      final d0 = _distance(bodiesAt[0], p0);
      var dMin = d0;
      var tMin = 0.0;
      double? ttc = d0 <= cfg.collisionMargin ? 0 : null;
      var dHalf = d0;
      for (var i = 1; i <= steps; i++) {
        final t = i * cfg.predictionStep;
        final d = _distance(bodiesAt[i], p0 + vg * t);
        if (d < dMin) {
          dMin = d;
          tMin = t;
        }
        if (ttc == null && d <= cfg.collisionMargin) ttc = t;
        if ((t - 0.5).abs() < cfg.predictionStep / 2) dHalf = d;
      }
      final closing = (d0 - dHalf) / 0.5;
      final relativeMotion = egoMoving || objectMoving;

      final hits = <RiskZone>[
        for (final e in zonePolygons.entries)
          if (Geometry.containsPoint(e.value, p0)) e.key,
      ];
      RiskZone? zoneOf(ZoneKind kind) {
        for (final z in hits) {
          if (z.kind == kind) return z;
        }
        return null;
      }

      final blind = zoneOf(ZoneKind.blindSpot);
      final maneuver = zoneOf(ZoneKind.maneuver);
      final warning = zoneOf(ZoneKind.warning);
      // Geri manevrada arka bölgedeki hedef, komşu kör nokta bölgesiyle
      // çakışsa bile "arka" olarak bildirilir.
      final side = (reversing && maneuver?.side == ZoneSide.rear)
          ? ZoneSide.rear
          : (blind ?? maneuver ?? warning)?.side ?? _geometricSide(g, p0);

      final towardSide =
          (side == ZoneSide.left &&
              (ego.indicator == TurnIndicator.left || turningLeft)) ||
          (side == ZoneSide.right &&
              (ego.indicator == TurnIndicator.right || turningRight));

      var level = RiskLevel.none;
      final reasons = <RiskReason>[];
      void raise(RiskLevel l, RiskReason r) {
        if (l.priority > level.priority) {
          level = l;
          reasons.insert(0, r);
        } else if (!reasons.contains(r)) {
          reasons.add(r);
        }
      }

      final pathReason = reversing
          ? RiskReason.reversePathConflict
          : ((turningLeft || turningRight)
                ? RiskReason.turnPathConflict
                : RiskReason.collisionCourse);

      // 1) Çarpışma geometrisi: TTC yalnızca gövdelerin tahmini konumları
      // gerçekten kesiştiğinde ve bağıl hareket varken geçerlidir. Konumu
      // belirsiz hedeflerde (ör. yalnızca ultrasonik mesafe) yol kesişimi
      // güvenilir olmadığından sonuç orta riskle sınırlandırılır.
      final positionReliable =
          !track.bearingAmbiguous &&
          track.positionStd <= cfg.maxPathPositionStd &&
          track.hits >= cfg.minHitsForPath &&
          track.velocityStd.x <= cfg.maxPathVelocityStd &&
          track.velocityStd.y <= cfg.maxPathVelocityStd;
      RiskLevel capped(RiskLevel l) =>
          (!positionReliable && l.priority > RiskLevel.medium.priority)
          ? RiskLevel.medium
          : l;
      if (ttc != null && relativeMotion) {
        if (ttc <= cfg.ttcCritical) {
          raise(capped(RiskLevel.critical), pathReason);
        } else if (ttc <= cfg.ttcHigh) {
          raise(capped(RiskLevel.high), pathReason);
        } else if (ttc <= cfg.ttcMedium) {
          raise(RiskLevel.medium, pathReason);
        } else {
          raise(RiskLevel.low, pathReason);
        }
        if (!positionReliable) reasons.add(RiskReason.lowConfidence);
      } else if (relativeMotion && tMin > 0 && d0 - dMin > 0.2) {
        // 2) Kesişim yok ama mesafe belirgin biçimde azalıyor ve tahmini en
        // küçük mesafe çok dar. Paralel duran/ilerleyen nesneler (mesafe
        // azalmıyorsa) bu kurala girmez.
        if (dMin < cfg.criticalDistance && tMin <= cfg.ttcHigh) {
          raise(capped(RiskLevel.high), pathReason);
        } else if (dMin < cfg.highDistance && tMin <= cfg.ttcMedium) {
          raise(RiskLevel.medium, pathReason);
        }
      }

      // 3) Kör nokta bölgesi.
      if (blind != null) {
        if (towardSide) {
          raise(RiskLevel.high, RiskReason.maneuverTowardObject);
        } else if (egoMoving) {
          raise(
            RiskLevel.medium,
            closing > cfg.approachSpeedThreshold
                ? RiskReason.approachingInBlindSpot
                : RiskReason.inBlindSpot,
          );
        } else {
          raise(RiskLevel.low, RiskReason.inBlindSpot);
        }
      }

      // 4) Manevra bölgeleri (ön/arka).
      if (maneuver != null) {
        if (maneuver.side == ZoneSide.rear && reversing) {
          raise(RiskLevel.high, RiskReason.reversePathConflict);
        } else if (maneuver.side == ZoneSide.front &&
            !reversing &&
            egoSpeed > 0.3 &&
            egoSpeed < cfg.lowSpeedManeuver &&
            closing > 0.2) {
          // Düşük hızda ileri manevrada (park vb.) öndeki engele yaklaşma.
          raise(RiskLevel.high, RiskReason.collisionCourse);
        } else if (maneuver.side == ZoneSide.front &&
            !egoMoving &&
            !reversing &&
            _isVulnerable(track.objectClass)) {
          raise(RiskLevel.medium, RiskReason.moveOffProximity);
        }
      }

      // 5) Uyarı bölgesi: arkadan hızla yaklaşan hedef.
      if (warning != null && blind == null) {
        final approach = track.relativeVelocity.x;
        if (approach > cfg.approachSpeedThreshold) {
          final timeToRear = (g.rearX - p0.x) / approach;
          if (timeToRear >= 0 && timeToRear < 3.5) {
            raise(
              towardSide ? RiskLevel.high : RiskLevel.medium,
              RiskReason.approachingInBlindSpot,
            );
          } else {
            raise(RiskLevel.low, RiskReason.inWarningZone);
          }
        }
      }

      // 6) Yakınlık.
      if (d0 < cfg.proximityDistance && relativeMotion) {
        raise(
          d0 < cfg.criticalDistance && closing > 0.2
              ? RiskLevel.medium
              : RiskLevel.low,
          RiskReason.closeProximity,
        );
      }

      // Veri güveni: belirsiz veriye dayalı sonuçlar sınırlandırılır ve
      // nedeni açıkça belirtilir.
      var confidence = track.confidence;
      if (track.rangeIsEstimate) {
        if (level.priority > RiskLevel.medium.priority) {
          level = RiskLevel.medium;
        }
        if (level != RiskLevel.none) reasons.add(RiskReason.estimatedRange);
        confidence = math.min(confidence, 0.4);
      }
      if (track.confidence < cfg.minTrackConfidence) {
        if (level.priority > RiskLevel.low.priority) level = RiskLevel.low;
        if (level != RiskLevel.none) reasons.add(RiskReason.lowConfidence);
      } else if (track.coasting && level != RiskLevel.none) {
        reasons.add(RiskReason.predictedOnly);
      }

      if (level == RiskLevel.none) continue;
      assessments.add(
        RiskAssessment(
          timestamp: now,
          level: level,
          side: side,
          reasons: List.unmodifiable(reasons),
          synthetic: track.synthetic,
          trackId: track.trackId,
          objectClass: track.objectClass,
          ttc: (ttc != null && relativeMotion) ? ttc : null,
          minDistance: dMin,
          timeOfMinDistance: tMin,
          currentDistance: d0,
          closingSpeed: closing,
          zoneIds: [for (final z in hits) z.id],
          confidence: confidence,
        ),
      );
    }

    // Bölge düzeyi: sensör kapsaması ve sağlığı. Arızalı sensörün izlediği
    // bölge "güvenli" kabul edilemez.
    final synthetic = profile.sensors.every(
      (s) => !s.enabled || s.source.isSynthetic,
    );
    _coverageBySide.forEach((side, coverage) {
      if (coverage.ranging.isEmpty) {
        assessments.add(
          RiskAssessment(
            timestamp: now,
            level: RiskLevel.insufficientData,
            side: side,
            reasons: const [RiskReason.insufficientData],
            synthetic: synthetic,
            confidence: 0,
          ),
        );
        return;
      }
      final faulty = coverage.all.any((id) {
        final s = sensorStatus[id];
        if (s == null) return false;
        return s.state == SensorConnectionState.stale ||
            s.state == SensorConnectionState.fault ||
            s.frameStatus == FrameStatus.blocked;
      });
      if (faulty) {
        assessments.add(
          RiskAssessment(
            timestamp: now,
            level: RiskLevel.sensorFault,
            side: side,
            reasons: const [RiskReason.sensorFault],
            synthetic: synthetic,
            confidence: 0,
          ),
        );
      }
    });

    // Araç hareketi bilinmiyorsa değerlendirme güvenilir değildir.
    if (ego.isEstimate && ego.confidence < 0.4) {
      assessments.add(
        RiskAssessment(
          timestamp: now,
          level: RiskLevel.insufficientData,
          side: ZoneSide.front,
          reasons: const [RiskReason.insufficientData],
          synthetic: synthetic,
          confidence: ego.confidence,
        ),
      );
    }

    assessments.sort((a, b) {
      final p = b.level.priority.compareTo(a.level.priority);
      if (p != 0) return p;
      return (a.ttc ?? double.infinity).compareTo(b.ttc ?? double.infinity);
    });

    final bySide = <ZoneSide, RiskLevel>{};
    var overall = RiskLevel.none;
    for (final a in assessments) {
      final current = bySide[a.side];
      if (current == null || a.level.priority > current.priority) {
        bySide[a.side] = a.level;
      }
      if (a.level.priority > overall.priority) overall = a.level;
    }

    return RiskSummary(
      timestamp: now,
      overall: overall,
      bySide: Map.unmodifiable(bySide),
      assessments: List.unmodifiable(assessments),
    );
  }
}

import 'dart:convert';
import 'dart:math' as math;

import '../../core/geometry/polygon.dart';
import '../../core/math/deterministic_rng.dart';
import '../../core/math/statistics.dart';
import '../../core/math/vec2.dart';
import '../../domain/algorithms/alert_manager.dart';
import '../../domain/algorithms/perception_pipeline.dart';
import '../../domain/algorithms/risk_engine.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/objects.dart';
import '../../domain/models/risk.dart';
import '../../domain/models/scenario.dart';
import '../../domain/models/vehicle.dart';
import 'simulation_engine.dart';
import 'virtual_sensors.dart';

/// Bir senaryonun başsız (arayüzsüz) çalıştırılmasının ölçüm sonuçları.
///
/// Bütün metrikler simülasyonun gerçek durumu (ground truth) ile algılama
/// hattının çıktısı karşılaştırılarak hesaplanır. Sonuçlar SENTETİK veriye
/// aittir; gerçek dünya performansını temsil etmez.
class ScenarioRunResult {
  ScenarioRunResult({
    required this.scenarioId,
    required this.profileId,
    required this.seed,
    required this.duration,
    required this.maxLevelBySide,
    required this.sensorFaultSeen,
    required this.insufficientDataSeen,
    required this.alerts,
    required this.truePositives,
    required this.falsePositives,
    required this.falseNegatives,
    required this.positionErrors,
    required this.velocityErrors,
    required this.firstHazardTime,
    required this.referenceHazardTime,
    required this.idSwitches,
    required this.falseAlarmTicks,
    required this.evaluatedTicks,
    required this.frameCount,
    required this.frameDigest,
    required this.passed,
    required this.failureReasons,
    required this.computeMicros,
  });

  final String scenarioId;
  final String profileId;
  final int seed;
  final double duration;
  final Map<ZoneSide, RiskLevel> maxLevelBySide;
  final bool sensorFaultSeen;
  final bool insufficientDataSeen;
  final List<AlertEvent> alerts;

  /// Nesne algılama sayımları (değerlendirme adımı × nesne).
  final int truePositives;
  final int falsePositives;
  final int falseNegatives;

  /// Takip konumunun gerçek nesne yüzeyine uzaklığı (m).
  final List<double> positionErrors;

  /// Takip hızı ile gerçek hız farkının büyüklüğü (m/s).
  final List<double> velocityErrors;

  /// Algılama hattının ilk tehlike (orta ve üzeri) bildirdiği an.
  final double? firstHazardTime;

  /// Aynı risk kurallarının GERÇEK konumlarla ilk tehlike bildirdiği an.
  final double? referenceHazardTime;
  final int idSwitches;

  /// Referansta tehlike yokken hattın tehlike bildirdiği adım sayısı.
  final int falseAlarmTicks;
  final int evaluatedTicks;
  final int frameCount;

  /// Üretilen bütün sensör çerçevelerinin özeti; tekrarlanabilirlik
  /// denetimi için.
  final int frameDigest;

  /// Senaryonun beklentisi karşılandı mı; beklenti tanımlı değilse null.
  final bool? passed;
  final List<String> failureReasons;

  /// Algılama hattının toplam işlem süresi (mikrosaniye).
  final int computeMicros;

  RiskLevel get maxHazard {
    var best = RiskLevel.none;
    for (final l in maxLevelBySide.values) {
      if (l.isHazard && l.priority > best.priority) best = l;
    }
    return best;
  }

  double? get precision => Stats.precision(truePositives, falsePositives);
  double? get recall => Stats.recall(truePositives, falseNegatives);
  double? get f1 => Stats.f1(truePositives, falsePositives, falseNegatives);
  double? get positionMae => Stats.mae(positionErrors);
  double? get positionRmse => Stats.rmse(positionErrors);
  double? get velocityMae => Stats.mae(velocityErrors);

  /// Uyarı gecikmesi: hattın ilk tehlike anı − referans ilk tehlike anı (s).
  /// İkisinden biri yoksa null.
  double? get alertDelay {
    final a = firstHazardTime;
    final r = referenceHazardTime;
    return (a == null || r == null) ? null : a - r;
  }

  /// Takip sürekliliği: algılanabilir nesne-adımlarının eşleşen oranı.
  double? get trackingContinuity => recall;

  double? get falseAlarmRate =>
      evaluatedTicks == 0 ? null : falseAlarmTicks / evaluatedTicks;

  Map<String, dynamic> toJson() => {
    'scenarioId': scenarioId,
    'profileId': profileId,
    'seed': seed,
    'duration': duration,
    'synthetic': true,
    'maxLevelBySide': {
      for (final e in maxLevelBySide.entries) e.key.name: e.value.name,
    },
    'sensorFaultSeen': sensorFaultSeen,
    'insufficientDataSeen': insufficientDataSeen,
    'alertCount': alerts.length,
    'truePositives': truePositives,
    'falsePositives': falsePositives,
    'falseNegatives': falseNegatives,
    'precision': precision,
    'recall': recall,
    'f1': f1,
    'positionMae': positionMae,
    'positionRmse': positionRmse,
    'velocityMae': velocityMae,
    'firstHazardTime': firstHazardTime,
    'referenceHazardTime': referenceHazardTime,
    'alertDelay': alertDelay,
    'idSwitches': idSwitches,
    'falseAlarmRate': falseAlarmRate,
    'frameCount': frameCount,
    'frameDigest': frameDigest,
    'passed': passed,
    'failureReasons': failureReasons,
    'computeMicros': computeMicros,
  };
}

/// Senaryoları arayüz olmadan, olabildiğince hızlı çalıştırır ve sonucu
/// gerçek durumla karşılaştırır. Test ve doğrulama merkezinin çekirdeğidir.
class ScenarioRunner {
  ScenarioRunner({
    this.tick = 0.05,
    this.riskConfig = const RiskConfig(),
    this.matchDistance = 1.5,
  });

  /// Algılama hattının çalışma aralığı (s).
  final double tick;
  final RiskConfig riskConfig;

  /// Bir takibin gerçek nesneyle eşleşmiş sayılacağı en büyük uzaklık (m).
  final double matchDistance;

  ScenarioRunResult run(
    SimulationScenario scenario,
    VehicleProfile profile, {
    bool computeDigest = false,
  }) {
    final engine = SimulationEngine(scenario: scenario, profile: profile);
    final pipeline = PerceptionPipeline(riskConfig: riskConfig)
      ..configure(profile);
    final reference = RiskEngine(config: riskConfig)..setProfile(profile);
    final alerts = AlertManager();
    final wallStart = DateTime.fromMillisecondsSinceEpoch(0);

    final maxBySide = <ZoneSide, RiskLevel>{};
    final events = <AlertEvent>[];
    final posErrors = <double>[];
    final velErrors = <double>[];
    final lastTrackOfObject = <String, int>{};
    var faultSeen = false;
    var insufficientSeen = false;
    var tp = 0;
    var fp = 0;
    var fn = 0;
    var idSwitches = 0;
    var falseAlarmTicks = 0;
    var ticks = 0;
    var frameCount = 0;
    var digest = 0x811C9DC5;
    double? firstHazard;
    double? referenceHazard;
    final watch = Stopwatch();

    final stepsPerTick = math.max(1, (tick / engine.dt).round());
    final rangingSensors = [
      for (final s in profile.sensors)
        if (s.enabled && s.isPerception && s.type != SensorType.camera) s,
    ];

    while (!engine.finished) {
      final frames = [
        for (var i = 0; i < stepsPerTick && !engine.finished; i++)
          ...engine.step(),
      ];
      frameCount += frames.length;
      if (computeDigest) {
        for (final f in frames) {
          digest ^= DeterministicRng.stableHash(jsonEncode(f.toJson()));
          digest = (digest * 0x01000193) & 0xFFFFFFFF;
        }
      }
      final now = engine.time;
      pipeline.setIntent(indicator: engine.indicator, gear: engine.gear);
      watch.start();
      final out = pipeline.process(now, frames);
      watch.stop();

      for (final d in alerts.update(
        out.risk,
        wallTime: wallStart.add(Duration(milliseconds: (now * 1000).round())),
      )) {
        if (!d.isRepeat) events.add(d.event);
      }

      out.risk.bySide.forEach((side, level) {
        final current = maxBySide[side];
        if (level.isHazard &&
            (current == null || level.priority > current.priority)) {
          maxBySide[side] = level;
        }
        if (level == RiskLevel.sensorFault) faultSeen = true;
        if (level == RiskLevel.insufficientData) insufficientSeen = true;
      });
      for (final a in out.risk.assessments) {
        if (a.level == RiskLevel.sensorFault) faultSeen = true;
        if (a.level == RiskLevel.insufficientData) insufficientSeen = true;
      }
      final hazardNow = out.risk.assessments.any((a) => a.level.isHazard);
      if (hazardNow) firstHazard ??= now;

      // ---- Gerçek durumla karşılaştırma (yalnızca doğrulama amaçlı) ----
      final world = engine.world;
      final truthTracks = _perfectTracks(world);
      final refSummary = reference.evaluate(
        now: now,
        ego: world.ego,
        tracks: truthTracks,
        sensorStatus: const {},
      );
      final refHazard = refSummary.assessments.any(
        (a) => a.trackId != null && a.level.isHazard,
      );
      if (refHazard) referenceHazard ??= now;
      if (hazardNow && !refHazard && referenceHazard == null) {
        falseAlarmTicks++;
      }
      ticks++;

      final confirmed = [
        for (final t in out.tracks)
          if (t.confirmed) t,
      ];
      final polygons = {
        for (final o in world.objects)
          o.id: [for (final p in o.polygon) world.ego.pose.toLocal(p)],
      };
      final usedTracks = <int>{};
      for (final o in world.objects) {
        final poly = polygons[o.id]!;
        final detectable = rangingSensors.any((s) {
          final near = Geometry.closestPointOnBoundary(poly, s.pose.position);
          return s.covers(near);
        });
        TrackedObject? best;
        var bestD = matchDistance;
        for (final t in confirmed) {
          if (usedTracks.contains(t.trackId)) continue;
          final d = Geometry.distancePointPolygon(poly, t.position);
          if (d <= bestD) {
            bestD = d;
            best = t;
          }
        }
        if (best != null) {
          usedTracks.add(best.trackId);
          if (detectable) tp++;
          posErrors.add(bestD);
          final truthVel = world.ego.pose.directionToLocal(o.velocity);
          velErrors.add((best.velocity - truthVel).length);
          final previous = lastTrackOfObject[o.id];
          if (previous != null && previous != best.trackId) idSwitches++;
          lastTrackOfObject[o.id] = best.trackId;
        } else if (detectable) {
          fn++;
        }
      }
      for (final t in confirmed) {
        if (usedTracks.contains(t.trackId)) continue;
        // Aynı büyük nesnenin farklı yüzeylerini izleyen ek takipler yanlış
        // pozitif sayılmaz.
        final nearAny = polygons.values.any(
          (poly) =>
              Geometry.distancePointPolygon(poly, t.position) <= matchDistance,
        );
        if (!nearAny) fp++;
      }
    }

    final failures = <String>[];
    bool? passed;
    final expect = scenario.expectHazard;
    final anyHazard = maxBySide.values.any((l) => l.isHazard);
    if (expect != null) {
      passed = true;
      if (expect && !anyHazard) {
        passed = false;
        failures.add('expectedHazardNotRaised');
      }
      if (!expect && anyHazard) {
        passed = false;
        failures.add('unexpectedHazard');
      }
      final side = scenario.expectedSide;
      if (expect && side != null && !(maxBySide[side]?.isHazard ?? false)) {
        passed = false;
        failures.add('expectedSideNotRaised');
      }
    }
    if (scenario.expectSensorFault) {
      passed = (passed ?? true) && faultSeen;
      if (!faultSeen) failures.add('expectedSensorFaultNotRaised');
    }

    return ScenarioRunResult(
      scenarioId: scenario.id,
      profileId: profile.id,
      seed: scenario.seed,
      duration: engine.time,
      maxLevelBySide: maxBySide,
      sensorFaultSeen: faultSeen,
      insufficientDataSeen: insufficientSeen,
      alerts: events,
      truePositives: tp,
      falsePositives: fp,
      falseNegatives: fn,
      positionErrors: posErrors,
      velocityErrors: velErrors,
      firstHazardTime: firstHazard,
      referenceHazardTime: referenceHazard,
      idSwitches: idSwitches,
      falseAlarmTicks: falseAlarmTicks,
      evaluatedTicks: ticks,
      frameCount: frameCount,
      frameDigest: digest,
      passed: passed,
      failureReasons: failures,
      computeMicros: watch.elapsedMicroseconds,
    );
  }

  /// Gerçek nesne durumlarından, risk kurallarına referans girdi olacak
  /// "kusursuz" takipler üretir.
  static List<TrackedObject> _perfectTracks(SimWorldView world) {
    final ego = world.ego;
    final center = Vec2((world.geometry.frontX + world.geometry.rearX) / 2, 0);
    var id = 1;
    return [
      for (final o in world.objects)
        () {
          final poly = [for (final p in o.polygon) ego.pose.toLocal(p)];
          final pos = Geometry.closestPointOnBoundary(poly, center);
          final vel = ego.pose.directionToLocal(o.velocity);
          final rel =
              ego.pose.directionToLocal(o.velocity - ego.velocity) -
              pos.perpendicular * ego.yawRate;
          return TrackedObject(
            trackId: id++,
            position: pos,
            velocity: vel,
            relativeVelocity: rel,
            positionStd: 0,
            objectClass: o.objectClass,
            classConfidence: 1,
            confidence: 1,
            age: world.time,
            timeSinceUpdate: 0,
            hits: 100,
            confirmed: true,
            coasting: false,
            synthetic: true,
            sensorIds: const {},
          );
        }(),
    ];
  }
}

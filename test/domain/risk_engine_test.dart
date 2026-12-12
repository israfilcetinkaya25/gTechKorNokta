import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/core/geometry/pose2.dart';
import 'package:gtech_mobile/core/math/vec2.dart';
import 'package:gtech_mobile/domain/algorithms/risk_engine.dart';
import 'package:gtech_mobile/domain/algorithms/vehicle_defaults.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/objects.dart';
import 'package:gtech_mobile/domain/models/risk.dart';
import 'package:gtech_mobile/domain/models/sensor.dart';
import 'package:gtech_mobile/domain/models/vehicle.dart';

TrackedObject track(
  Vec2 position, {
  Vec2 velocity = Vec2.zero,
  Vec2? relativeVelocity,
  double confidence = 0.9,
  bool coasting = false,
  bool rangeIsEstimate = false,
  bool bearingAmbiguous = false,
  ObjectClass objectClass = ObjectClass.car,
  int id = 1,
}) => TrackedObject(
  trackId: id,
  position: position,
  velocity: velocity,
  relativeVelocity: relativeVelocity ?? velocity,
  positionStd: 0.1,
  objectClass: objectClass,
  classConfidence: 0.9,
  confidence: confidence,
  age: 2,
  timeSinceUpdate: coasting ? 0.5 : 0.02,
  hits: 30,
  confirmed: true,
  coasting: coasting,
  synthetic: true,
  sensorIds: const {'radar_rr'},
  rangeIsEstimate: rangeIsEstimate,
  bearingAmbiguous: bearingAmbiguous,
  velocityStd: const Vec2(0.1, 0.1),
);

VehicleState ego({
  double speed = 13.9,
  double yawRate = 0,
  TurnIndicator indicator = TurnIndicator.none,
  Gear gear = Gear.forward,
  double confidence = 1,
}) => VehicleState(
  timestamp: 1,
  pose: Pose2.identity,
  speed: speed,
  yawRate: yawRate,
  indicator: indicator,
  gear: gear,
  isEstimate: true,
  confidence: confidence,
);

Map<String, SensorStatus> healthy(VehicleProfile p) => {
  for (final s in p.sensors)
    s.id: SensorStatus(
      sensorId: s.id,
      type: s.type,
      source: s.source,
      state: SensorConnectionState.active,
    ),
};

void main() {
  final car = VehicleDefaults.builtInProfiles().first;
  late RiskEngine engine;

  setUp(() => engine = RiskEngine()..setProfile(car));

  RiskSummary eval(
    VehicleState e,
    List<TrackedObject> tracks, {
    Map<String, SensorStatus>? status,
  }) => engine.evaluate(
    now: 1,
    ego: e,
    tracks: tracks,
    sensorStatus: status ?? healthy(car),
  );

  group('CPA ve hareket öngörüsü', () {
    test('kafa kafaya yaklaşmada CPA mesafesi sıfırdır', () {
      final r = closestPointOfApproach(const Vec2(10, 0), const Vec2(-5, 0));
      expect(r.time, closeTo(2, 1e-9));
      expect(r.distance, closeTo(0, 1e-9));
    });

    test('uzaklaşan cisimde CPA şimdiki andır', () {
      final r = closestPointOfApproach(const Vec2(10, 0), const Vec2(5, 0));
      expect(r.time, 0);
      expect(r.distance, closeTo(10, 1e-9));
    });

    test('yandan geçişte CPA yanal açıklığa eşittir', () {
      final r = closestPointOfApproach(const Vec2(-20, 3), const Vec2(10, 0));
      expect(r.time, closeTo(2, 1e-9));
      expect(r.distance, closeTo(3, 1e-9));
    });

    test('CTRV öngörüsü düz ve dönüşte tutarlıdır', () {
      final straight = predictEgoPose(10, 0, 2);
      expect(straight.x, closeTo(20, 1e-9));
      expect(straight.y, 0);
      final turn = predictEgoPose(10, 0.5, 1);
      expect(turn.theta, closeTo(0.5, 1e-9));
      expect(turn.y, greaterThan(0));
    });
  });

  group('Kör nokta kuralları', () {
    test('boş çevrede risk yoktur', () {
      expect(eval(ego(), const []).overall, RiskLevel.none);
    });

    test('hareket halinde kör noktadaki hedef orta risktir', () {
      final s = eval(ego(), [
        track(
          const Vec2(-2, -3),
          velocity: const Vec2(13.9, 0),
          relativeVelocity: Vec2.zero,
        ),
      ]);
      expect(s.levelFor(ZoneSide.right), RiskLevel.medium);
      expect(s.assessments.first.reasons, contains(RiskReason.inBlindSpot));
    });

    test('hedefin bulunduğu tarafa sinyal verilince risk yükselir', () {
      final s = eval(ego(indicator: TurnIndicator.right), [
        track(
          const Vec2(-2, -3),
          velocity: const Vec2(13.9, 0),
          relativeVelocity: Vec2.zero,
        ),
      ]);
      expect(s.levelFor(ZoneSide.right), RiskLevel.high);
      expect(
        s.assessments.first.primaryReason,
        RiskReason.maneuverTowardObject,
      );
    });

    test('diğer tarafa sinyal riski yükseltmez', () {
      final s = eval(ego(indicator: TurnIndicator.left), [
        track(
          const Vec2(-2, -3),
          velocity: const Vec2(13.9, 0),
          relativeVelocity: Vec2.zero,
        ),
      ]);
      expect(s.levelFor(ZoneSide.right), RiskLevel.medium);
    });

    test('araç dururken kör noktadaki hedef yalnızca düşük risktir', () {
      final s = eval(ego(speed: 0), [track(const Vec2(-2, -3))]);
      expect(s.levelFor(ZoneSide.right), RiskLevel.low);
    });

    test('yol kenarındaki sabit nesne risk üretmez', () {
      final s = eval(ego(), [
        track(
          const Vec2(20, -7.2),
          relativeVelocity: const Vec2(-13.9, 0),
          objectClass: ObjectClass.staticObstacle,
        ),
      ]);
      expect(s.overall, RiskLevel.none);
    });

    test('arkadan hızla yaklaşan hedef uyarı bölgesinde orta risktir', () {
      final s = eval(ego(), [
        track(
          const Vec2(-18, 3.4),
          velocity: const Vec2(22, 0),
          relativeVelocity: const Vec2(8.1, 0),
        ),
      ]);
      expect(s.levelFor(ZoneSide.left), RiskLevel.medium);
      expect(
        s.assessments.first.primaryReason,
        RiskReason.approachingInBlindSpot,
      );
    });
  });

  group('Çarpışma geometrisi', () {
    test('TTC yalnızca yollar kesiştiğinde hesaplanır', () {
      // Yan şeritte paralel giden araç: mesafe/hız oranı küçük olsa da TTC yok.
      final parallel = eval(ego(), [
        track(
          const Vec2(-2, -3),
          velocity: const Vec2(20, 0),
          relativeVelocity: const Vec2(6.1, 0),
        ),
      ]);
      expect(parallel.assessments.first.ttc, isNull);

      // Geri manevrada tam arkadaki engel: TTC = açıklık / hız.
      final behind = eval(ego(speed: -1, gear: Gear.reverse), [
        track(const Vec2(-3.4, 0), objectClass: ObjectClass.staticObstacle),
      ]);
      final a = behind.assessments.first;
      expect(a.side, ZoneSide.rear);
      expect(a.ttc, isNotNull);
      // Açıklık: 3.4 − 0.9 (arka çıkıntı) − 0.3 (hedef yarıçapı) ≈ 2.2 m.
      expect(a.ttc!, closeTo(2.1, 0.25));
      expect(a.level.priority, greaterThanOrEqualTo(RiskLevel.high.priority));
      expect(a.reasons, contains(RiskReason.reversePathConflict));
    });

    test('yakın çarpışma kritik risktir', () {
      final s = eval(ego(speed: -1.5, gear: Gear.reverse), [
        track(const Vec2(-2.4, 0.2), objectClass: ObjectClass.pedestrian),
      ]);
      expect(s.overall, RiskLevel.critical);
    });

    test('sağa dönüşte iç taraftaki hedef dönüş çatışması üretir', () {
      final bus = VehicleDefaults.builtInProfiles().firstWhere(
        (p) => p.type == VehicleType.bus,
      );
      engine.setProfile(bus);
      final s = engine.evaluate(
        now: 1,
        ego: ego(speed: 4, yawRate: -0.28, indicator: TurnIndicator.right),
        tracks: [
          track(
            const Vec2(6, -2.3),
            velocity: const Vec2(5, 0),
            relativeVelocity: const Vec2(1, 0),
            objectClass: ObjectClass.bicycle,
          ),
        ],
        sensorStatus: healthy(bus),
      );
      final a = s.assessments.first;
      expect(a.side, ZoneSide.right);
      expect(a.level.priority, greaterThanOrEqualTo(RiskLevel.high.priority));
      expect(a.reasons, contains(RiskReason.turnPathConflict));
    });

    test('duran araç ve duran nesne arasında çarpışma riski üretilmez', () {
      final s = eval(ego(speed: 0), [track(const Vec2(-1.3, 0))]);
      expect(s.overall.priority, lessThan(RiskLevel.medium.priority));
    });
  });

  group('Veri güveni', () {
    test('düşük güvenli takip en fazla düşük risk üretir', () {
      final s = eval(ego(indicator: TurnIndicator.right), [
        track(
          const Vec2(-2, -3),
          velocity: const Vec2(13.9, 0),
          relativeVelocity: Vec2.zero,
          confidence: 0.2,
        ),
      ]);
      expect(s.levelFor(ZoneSide.right), RiskLevel.low);
      expect(s.assessments.first.reasons, contains(RiskReason.lowConfidence));
    });

    test('tahmine dayalı konum nedenlerde belirtilir', () {
      final s = eval(ego(), [
        track(
          const Vec2(-2, -3),
          velocity: const Vec2(13.9, 0),
          relativeVelocity: Vec2.zero,
          coasting: true,
        ),
      ]);
      expect(s.assessments.first.reasons, contains(RiskReason.predictedOnly));
    });

    test('monoküler mesafe tahmini orta riskle sınırlanır', () {
      final s = eval(ego(speed: -1.5, gear: Gear.reverse), [
        track(const Vec2(-2.4, 0.2), rangeIsEstimate: true),
      ]);
      expect(s.overall, RiskLevel.medium);
      expect(s.assessments.first.reasons, contains(RiskReason.estimatedRange));
    });

    test('yönü belirsiz hedefte yol kesişimi orta riskle sınırlanır', () {
      final s = eval(ego(speed: 3), [
        track(
          const Vec2(6.5, 0.5),
          bearingAmbiguous: true,
          relativeVelocity: const Vec2(-3, 0),
          objectClass: ObjectClass.unknown,
        ),
      ]);
      expect(s.overall, RiskLevel.medium);
    });

    test('bölgeyi izleyen sensör arızalıysa sensör arızası bildirilir', () {
      final status = healthy(car);
      status['radar_rr'] = const SensorStatus(
        sensorId: 'radar_rr',
        type: SensorType.radar,
        source: DataSource.simulated,
        state: SensorConnectionState.fault,
      );
      final s = eval(ego(), const [], status: status);
      expect(s.levelFor(ZoneSide.right), RiskLevel.sensorFault);
      expect(s.levelFor(ZoneSide.left), RiskLevel.none);
    });

    test(
      'mesafe ölçen sensörü olmayan bölge için veri yetersiz bildirilir',
      () {
        engine.setProfile(
          car.copyWith(
            sensors: [
              for (final s in car.sensors)
                if (!s.isPerception) s,
            ],
          ),
        );
        final s = eval(ego(), const []);
        expect(s.overall, RiskLevel.insufficientData);
      },
    );

    test('araç hareketi bilinmiyorsa veri yetersiz bildirilir', () {
      final s = eval(ego(confidence: 0), const []);
      expect(s.overall, RiskLevel.insufficientData);
    });
  });

  test('risk eşikleri JSON gidiş-dönüşünde korunur', () {
    const cfg = RiskConfig(ttcCritical: 1.2, highDistance: 0.8);
    final back = RiskConfig.fromJson(cfg.toJson());
    expect(back.ttcCritical, 1.2);
    expect(back.highDistance, 0.8);
  });

  test('risk eşiklerinin bütün alanları JSON ve copyWith ile korunur', () {
    const cfg = RiskConfig(
      maxPathPositionStd: 0.9,
      maxPathVelocityStd: 2.5,
      minHitsForPath: 8,
      lowSpeedManeuver: 3.5,
    );
    for (final c in [RiskConfig.fromJson(cfg.toJson()), cfg.copyWith()]) {
      expect(c.maxPathPositionStd, 0.9);
      expect(c.maxPathVelocityStd, 2.5);
      expect(c.minHitsForPath, 8);
      expect(c.lowSpeedManeuver, 3.5);
    }
    final changed = cfg.copyWith(ttcHigh: 2.2);
    expect(changed.ttcHigh, 2.2);
    expect(changed.minHitsForPath, 8);
    // Eski kayıtlarda bu alanlar yoktur; varsayılan kullanılır.
    expect(RiskConfig.fromJson(const {}).minHitsForPath, 5);
  });
}

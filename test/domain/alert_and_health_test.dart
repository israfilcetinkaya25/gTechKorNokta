import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/domain/algorithms/alert_manager.dart';
import 'package:gtech_mobile/domain/algorithms/sensor_health_monitor.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/measurements.dart';
import 'package:gtech_mobile/domain/models/risk.dart';
import 'package:gtech_mobile/domain/models/sensor.dart';

RiskSummary summary(double t, Map<ZoneSide, RiskLevel> levels) => RiskSummary(
  timestamp: t,
  overall: levels.values.fold(
    RiskLevel.none,
    (a, b) => b.priority > a.priority ? b : a,
  ),
  bySide: levels,
  assessments: [
    for (final e
        in (levels.entries.toList()
          ..sort((a, b) => b.value.priority.compareTo(a.value.priority))))
      RiskAssessment(
        timestamp: t,
        level: e.value,
        side: e.key,
        reasons: const [RiskReason.inBlindSpot],
        synthetic: true,
        trackId: 1,
      ),
  ],
);

final wall = DateTime(2026, 1, 1);

void main() {
  group('AlertManager', () {
    test('risk yükselince uyarı hemen üretilir', () {
      final m = AlertManager();
      final d = m.update(
        summary(1, {ZoneSide.right: RiskLevel.high}),
        wallTime: wall,
      );
      expect(d, hasLength(1));
      expect(d.single.isRepeat, isFalse);
      expect(d.single.event.level, RiskLevel.high);
      expect(d.single.event.side, ZoneSide.right);
      expect(
        d.single.event.channels,
        containsAll([AlertChannelType.sound, AlertChannelType.vibration]),
      );
      expect(m.active.levelFor(ZoneSide.right), RiskLevel.high);
    });

    test('düşük risk yalnızca görsel kalır, olay üretmez', () {
      final m = AlertManager();
      final d = m.update(
        summary(1, {ZoneSide.left: RiskLevel.low}),
        wallTime: wall,
      );
      expect(d, isEmpty);
      expect(m.active.levelFor(ZoneSide.left), RiskLevel.low);
    });

    test('hysteresis: risk kısa süre düşünce uyarı hemen kalkmaz', () {
      final m = AlertManager(holdTime: 1.0);
      m.update(summary(1, {ZoneSide.right: RiskLevel.medium}), wallTime: wall);
      m.update(summary(1.2, const {}), wallTime: wall);
      expect(m.active.levelFor(ZoneSide.right), RiskLevel.medium);
      m.update(summary(1.9, const {}), wallTime: wall);
      expect(m.active.levelFor(ZoneSide.right), RiskLevel.medium);
      m.update(summary(2.3, const {}), wallTime: wall);
      expect(m.active.levelFor(ZoneSide.right), RiskLevel.none);
    });

    test('sınırda gidip gelen risk tekrar tekrar olay üretmez', () {
      final m = AlertManager();
      var events = 0;
      for (var i = 0; i < 40; i++) {
        final level = i.isEven ? RiskLevel.medium : RiskLevel.none;
        events += m
            .update(
              summary(i * 0.1, {
                if (level != RiskLevel.none) ZoneSide.left: level,
              }),
              wallTime: wall,
            )
            .where((d) => !d.isRepeat)
            .length;
      }
      expect(events, 1);
    });

    test('cooldown dolmadan aynı seviye için yeni olay açılmaz', () {
      final m = AlertManager(holdTime: 0.2, cooldown: 3.0);
      expect(
        m.update(summary(0, {ZoneSide.left: RiskLevel.medium}), wallTime: wall),
        hasLength(1),
      );
      m.update(summary(0.1, const {}), wallTime: wall);
      m.update(summary(0.5, const {}), wallTime: wall);
      expect(m.active.levelFor(ZoneSide.left), RiskLevel.none);
      expect(
        m.update(summary(1, {ZoneSide.left: RiskLevel.medium}), wallTime: wall),
        isEmpty,
      );
      m.update(summary(1.1, const {}), wallTime: wall);
      m.update(summary(1.5, const {}), wallTime: wall);
      expect(
        m.update(summary(4, {ZoneSide.left: RiskLevel.medium}), wallTime: wall),
        hasLength(1),
      );
    });

    test('süren kritik uyarı aralıklarla sesli tekrarlanır', () {
      final m = AlertManager(criticalRepeatInterval: 1.0);
      var repeats = 0;
      for (var i = 0; i <= 30; i++) {
        repeats += m
            .update(
              summary(i * 0.1, {ZoneSide.rear: RiskLevel.critical}),
              wallTime: wall,
            )
            .where((d) => d.isRepeat)
            .length;
      }
      expect(repeats, 3);
    });

    test('aynı anda yalnızca en öncelikli uyarı sesli kanalı kullanır', () {
      final m = AlertManager();
      final d = m.update(
        summary(1, {
          ZoneSide.left: RiskLevel.medium,
          ZoneSide.right: RiskLevel.critical,
        }),
        wallTime: wall,
      );
      expect(d, hasLength(2));
      expect(d.first.event.level, RiskLevel.critical);
      expect(d.first.event.channels, contains(AlertChannelType.sound));
      expect(d.last.event.channels, isNot(contains(AlertChannelType.sound)));
      expect(d.last.event.channels, contains(AlertChannelType.visual));
    });

    test('kullanıcı tercihleri kanalları kapatır', () {
      final m = AlertManager(
        preferences: const AlertPreferences(
          soundEnabled: false,
          vibrationEnabled: false,
          speechEnabled: false,
        ),
      );
      final d = m.update(
        summary(1, {ZoneSide.right: RiskLevel.critical}),
        wallTime: wall,
      );
      expect(d.single.event.channels, {
        AlertChannelType.visual,
        AlertChannelType.log,
      });
    });

    test('uyarı sentetik/gerçek bilgisini taşır ve JSON ile korunur', () {
      final m = AlertManager();
      final e = m
          .update(summary(2, {ZoneSide.left: RiskLevel.high}), wallTime: wall)
          .single
          .event;
      expect(e.synthetic, isTrue);
      final back = AlertEvent.fromJson(e.toJson());
      expect(back.level, e.level);
      expect(back.side, e.side);
      expect(back.synthetic, isTrue);
      expect(back.channels, e.channels);
    });
  });

  group('SensorHealthMonitor', () {
    const radar = SensorConfiguration(
      id: 'radar',
      name: 'Radar',
      type: SensorType.radar,
      pose: SensorPose(x: 0, y: 0),
      rateHz: 10,
    );

    SensorFrame frame(
      double t,
      int seq, {
      FrameStatus status = FrameStatus.ok,
    }) => SensorFrame(
      sensorId: 'radar',
      sensorType: SensorType.radar,
      source: DataSource.simulated,
      timestamp: t,
      seq: seq,
      measurements: const [],
      status: status,
    );

    test('boş çerçeve "hedef yok" demektir, sensör etkindir', () {
      final h = SensorHealthMonitor()..configure([radar], 0);
      h.onFrame(frame(0.1, 0), 0.1);
      final s = h.statusAt(0.15)['radar']!;
      expect(s.state, SensorConnectionState.active);
      expect(s.isHealthy, isTrue);
    });

    test('veri gelmemesi önce bayat, sonra arıza olarak bildirilir', () {
      final h = SensorHealthMonitor()..configure([radar], 0);
      h.onFrame(frame(0.1, 0), 0.1);
      expect(h.statusAt(0.3)['radar']!.state, SensorConnectionState.active);
      expect(h.statusAt(0.7)['radar']!.state, SensorConnectionState.stale);
      expect(h.statusAt(2.0)['radar']!.state, SensorConnectionState.fault);
    });

    test('hiç veri göndermeyen sensör bağlanıyor, sonra arızalı sayılır', () {
      final h = SensorHealthMonitor()..configure([radar], 0);
      expect(h.statusAt(0.5)['radar']!.state, SensorConnectionState.connecting);
      expect(h.statusAt(2.0)['radar']!.state, SensorConnectionState.fault);
    });

    test('veri yeniden gelince sensör etkin duruma döner', () {
      final h = SensorHealthMonitor()..configure([radar], 0);
      h.onFrame(frame(0.1, 0), 0.1);
      expect(h.statusAt(3)['radar']!.state, SensorConnectionState.fault);
      h.onFrame(frame(3.0, 30), 3.0);
      expect(h.statusAt(3.05)['radar']!.state, SensorConnectionState.active);
    });

    test('görüşü kapanan sensör sağlıklı sayılmaz', () {
      final h = SensorHealthMonitor()..configure([radar], 0);
      h.onFrame(frame(0.1, 0, status: FrameStatus.blocked), 0.1);
      final s = h.statusAt(0.15)['radar']!;
      expect(s.state, SensorConnectionState.active);
      expect(s.isHealthy, isFalse);
      expect(s.message, 'viewBlocked');
    });

    test('kayıp oranı beklenen çerçeve sayısından hesaplanır', () {
      final h = SensorHealthMonitor()..configure([radar], 0);
      for (var i = 0; i < 5; i++) {
        h.onFrame(frame(i * 0.2, i * 2), i * 0.2);
      }
      final s = h.statusAt(1.0)['radar']!;
      expect(s.framesReceived, 5);
      expect(s.lossRatio, closeTo(0.5, 0.01));
    });

    test('devre dışı sensör izlenmez', () {
      final h = SensorHealthMonitor()
        ..configure([radar.copyWith(enabled: false)], 0);
      expect(h.statusAt(5), isEmpty);
    });
  });
}

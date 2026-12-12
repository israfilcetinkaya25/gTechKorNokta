import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/app/app.dart';
import 'package:gtech_mobile/app/providers.dart';
import 'package:gtech_mobile/app/session_controller.dart';
import 'package:gtech_mobile/domain/algorithms/hardware_protocol.dart';
import 'package:gtech_mobile/domain/algorithms/vehicle_defaults.dart';
import 'package:gtech_mobile/domain/models/app_models.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/measurements.dart';
import 'package:gtech_mobile/infrastructure/sensors/external_sensor_provider.dart';
import 'package:gtech_mobile/infrastructure/sensors/mock_hardware_transport.dart';
import 'package:gtech_mobile/infrastructure/sensors/simulated_sensor_provider.dart';
import 'package:gtech_mobile/infrastructure/simulation/scenario_library.dart';
import 'package:gtech_mobile/infrastructure/simulation/simulation_engine.dart';

/// Gövdeye geçerli sağlama toplamı ekleyip satır üretir.
String line(String body) => '\$$body*${HardwareProtocol.checksum(body)}';

SensorFrame radarFrame({int seq = 0, double t = 1.0, String id = 'r1'}) =>
    SensorFrame(
      sensorId: id,
      sensorType: SensorType.radar,
      source: DataSource.simulated,
      timestamp: t,
      seq: seq,
      measurements: const [
        RadarDetection(range: 12.5, azimuth: -0.25, radialVelocity: -3.0),
      ],
    );

HardwareLinkDecoder decoder() => HardwareLinkDecoder(
  sensors: const {'r1': SensorType.radar, 'u1': SensorType.ultrasonic},
  source: DataSource.external,
);

String hello(double nodeTime) => HardwareProtocol.encodeHello(
  HardwareHello(node: 'n', nodeTime: nodeTime, sensorIds: const ['r1']),
);

SimulationEngine engine() {
  final scenario = ScenarioLibrary.byId(ScenarioLibrary.defaultScenarioId)!;
  final profile = VehicleDefaults.builtInProfiles().firstWhere(
    (p) =>
        p.id == (scenario.vehicleProfileId ?? VehicleDefaults.defaultProfileId),
  );
  return SimulationEngine(scenario: scenario, profile: profile);
}

void main() {
  group('satır protokolü', () {
    test('sağlama toplamı baytların XOR değeridir', () {
      expect(HardwareProtocol.checksum(''), '00');
      expect(HardwareProtocol.checksum('A'), '41');
      expect(HardwareProtocol.checksum('AB'), '03');
      // UTF-8: ç = C3 A7
      expect(HardwareProtocol.checksum('ç'), '64');
    });

    test('el sıkışma kodlanır ve çözülür', () {
      final l = HardwareProtocol.encodeHello(
        const HardwareHello(
          node: 'düğüm*1',
          firmware: '1.2',
          nodeTime: 42.5,
          sensorIds: ['a', 'b'],
        ),
      );
      expect(l, startsWith(r'$GT1,H,{'));
      final m = HardwareProtocol.parse('$l\r\n').message as HardwareHello;
      expect(m.node, 'düğüm*1');
      expect(m.firmware, '1.2');
      expect(m.nodeTime, 42.5);
      expect(m.sensorIds, ['a', 'b']);
    });

    test('çerçeve kodlanır ve çözülür; boş çerçeve boş kalır', () {
      final f = radarFrame(seq: 7);
      final m =
          HardwareProtocol.parse(
                HardwareProtocol.encodeFrame(f, nodeTime: 101.25),
              ).message
              as HardwareFrame;
      expect(m.sensorId, 'r1');
      expect(m.sensorType, SensorType.radar);
      expect(m.nodeTime, 101.25);
      expect(m.seq, 7);
      expect(m.status, FrameStatus.ok);
      expect(
        jsonEncode([for (final x in m.measurements) x.toJson()]),
        jsonEncode([for (final x in f.measurements) x.toJson()]),
      );

      const empty = SensorFrame(
        sensorId: 'u1',
        sensorType: SensorType.ultrasonic,
        source: DataSource.simulated,
        timestamp: 0,
        seq: 0,
        measurements: [],
        status: FrameStatus.blocked,
      );
      final e =
          HardwareProtocol.parse(
                HardwareProtocol.encodeFrame(empty, nodeTime: 3),
              ).message
              as HardwareFrame;
      expect(e.measurements, isEmpty);
      expect(e.status, FrameStatus.blocked);
    });

    test('bozuk ve eksik satırlar nedeniyle birlikte reddedilir', () {
      HardwareLineError? err(String s) => HardwareProtocol.parse(s).error;
      final good = HardwareProtocol.encodeFrame(radarFrame(), nodeTime: 1);
      expect(err(good), isNull);
      // Tek karakter değişirse sağlama toplamı tutmaz.
      final i = good.indexOf('12.5');
      expect(
        err(good.replaceRange(i, i + 1, '9')),
        HardwareLineError.badChecksum,
      );
      expect(err(''), HardwareLineError.malformed);
      expect(err(good.substring(1)), HardwareLineError.malformed);
      expect(
        err(good.substring(0, good.length ~/ 2)),
        HardwareLineError.malformed,
      );
      expect(
        err(good.substring(0, good.length - 3)),
        HardwareLineError.malformed,
      );
      expect(err(line('GT1,F')), HardwareLineError.malformed);
      expect(err(line('XX1,F,{}')), HardwareLineError.malformed);
      expect(err(line('GT2,F,{}')), HardwareLineError.badVersion);
      expect(err(line('GT1,Q,{}')), HardwareLineError.unknownType);
      expect(err(line('GT1,F,{not json')), HardwareLineError.badPayload);
      expect(err(line('GT1,F,[1,2]')), HardwareLineError.badPayload);
      expect(err(line('GT1,F,{}')), HardwareLineError.badPayload);
      expect(err(line('GT1,H,{"t":1}')), HardwareLineError.badPayload);
      // Bilinmeyen sensör türü varsayılana çevrilmez.
      expect(
        err(line('GT1,F,{"id":"r1","ty":"sonar","t":1,"n":0,"m":[]}')),
        HardwareLineError.badPayload,
      );
      expect(
        err(line('GT1,F,{"id":"r1","ty":"radar","t":1,"n":-1,"m":[]}')),
        HardwareLineError.badPayload,
      );
      expect(
        err(line('GT1,F,{"id":"r1","ty":"radar","t":1,"n":0,"st":"x","m":[]}')),
        HardwareLineError.badPayload,
      );
      // Zorunlu ölçüm alanı eksik.
      expect(
        err(
          line(
            'GT1,F,{"id":"r1","ty":"radar","t":1,"n":0,"m":[{"kind":"radar"}]}',
          ),
        ),
        HardwareLineError.badPayload,
      );
      expect(
        err(line('GT1,F,{"x":"${'a' * HardwareProtocol.maxLineLength}"}')),
        HardwareLineError.tooLong,
      );
      // Küçük harfli sağlama toplamı kabul edilir.
      final star = good.lastIndexOf('*');
      expect(
        err(good.substring(0, star) + good.substring(star).toLowerCase()),
        isNull,
      );
    });
  });

  group('bağlantı çözücü', () {
    String frame(int seq, double nodeTime, {String id = 'r1'}) =>
        HardwareProtocol.encodeFrame(
          radarFrame(seq: seq, id: id),
          nodeTime: nodeTime,
        );

    test('el sıkışmadan önce gelen çerçeve kullanılmaz', () {
      final d = decoder();
      expect(d.accept(frame(0, 100), 0), isNull);
      final s = d.status(transportName: 't', connected: true);
      expect(s.handshakeDone, isFalse);
      expect(s.lastError, HardwareLineError.noHandshake);
      expect(s.linesRejected, 1);
      expect(s.framesAccepted, 0);
    });

    test('düğüm saati oturum saatine çevrilir, kaynak korunur', () {
      final d = decoder();
      expect(d.accept(hello(500), 2), isNull);
      final f = d.accept(frame(0, 500.4), 2.5)!;
      expect(f.timestamp, closeTo(2.4, 1e-9));
      expect(f.source, DataSource.external);
      expect(f.isSynthetic, isFalse);
      expect(f.seq, 0);
      final s = d.status(transportName: 't', connected: true);
      expect(s.clockOffset, -498);
      expect(s.node, 'n');
      expect(s.synthetic, isFalse);
      expect(s.linesReceived, 2);
      expect(s.framesAccepted, 1);
      expect(s.linesRejected, 0);
      expect(s.lastFrameAt, 2.5);
    });

    test('sıra dışı, yinelenen ve kayıp çerçeveler sayılır', () {
      final d = decoder();
      d.accept(hello(0), 0);
      expect(d.accept(frame(0, 0.1), 0.1), isNotNull);
      expect(d.accept(frame(1, 0.2), 0.2), isNotNull);
      expect(d.accept(frame(1, 0.2), 0.2), isNull); // yinelenen
      expect(d.accept(frame(5, 0.6), 0.6), isNotNull); // 2,3,4 kayıp
      expect(d.accept(frame(3, 0.4), 0.6), isNull); // geç gelen
      final s = d.status(transportName: 't', connected: true);
      expect(s.framesAccepted, 3);
      expect(s.framesLost, 3);
      expect(s.rejectedBy, {HardwareLineError.outOfOrder: 2});
      expect(s.lastError, HardwareLineError.outOfOrder);
      expect(s.lastErrorAt, 0.6);
    });

    test('bilinmeyen sensör, tür uyuşmazlığı ve kötü zaman reddedilir', () {
      final d = decoder();
      d.accept(hello(0), 10);
      expect(d.accept(frame(0, 0, id: 'zz'), 10), isNull);
      expect(d.accept(frame(0, 0, id: 'u1'), 10), isNull);
      expect(d.accept(frame(0, 1), 10), isNull); // 1 s gelecekte
      expect(d.accept(frame(0, -6), 10), isNull); // 6 s eski
      // Sonlu olmayan zaman (JSON'da taşan sayı).
      expect(
        d.accept(
          line('GT1,F,{"id":"r1","ty":"radar","t":1e400,"n":0,"m":[]}'),
          10,
        ),
        isNull,
      );
      expect(d.accept('çöp', 10), isNull);
      final s = d.status(transportName: 't', connected: true);
      expect(s.framesAccepted, 0);
      expect(s.rejectedBy[HardwareLineError.unknownSensor], 1);
      expect(s.rejectedBy[HardwareLineError.typeMismatch], 1);
      expect(s.rejectedBy[HardwareLineError.badTimestamp], 3);
      expect(s.linesRejected, 6);
      // Reddedilen çerçeve sıra durumunu değiştirmez.
      expect(d.accept(frame(0, 0), 10), isNotNull);
    });

    test('yeni el sıkışma sıra numaralarını ve saati sıfırlar', () {
      final d = decoder();
      d.accept(hello(0), 0);
      expect(d.accept(frame(9, 0.1), 0.1), isNotNull);
      d.accept(hello(0), 5); // düğüm yeniden başladı
      final f = d.accept(frame(0, 0.2), 5.2)!;
      expect(f.timestamp, closeTo(5.2, 1e-9));
      expect(d.status(transportName: 't', connected: true).framesLost, 0);
    });
  });

  group('sahte donanım düğümü', () {
    test(
      'hatasız hatta simülasyon çerçeveleri eksiksiz ve aynı gelir',
      () async {
        final direct = SimulatedSensorProvider(engine());
        await direct.start();
        final inner = SimulatedSensorProvider(engine());
        final ext = ExternalSensorProvider(
          MockHardwareTransport(inner),
          sensors: inner.sensors,
        );
        expect(ext.poll(0.1), isEmpty); // bağlı değil
        await ext.start();
        expect(ext.isRunning, isTrue);
        // Sahte düğümün verisi gerçek donanım verisi sayılmaz.
        expect(ext.source, DataSource.simulated);
        var total = 0;
        for (var t = 0.1; t < 3.0; t += 0.1) {
          final a = direct.poll(t);
          final b = ext.poll(t);
          expect(b.length, a.length);
          for (var i = 0; i < a.length; i++) {
            expect(b[i].sensorId, a[i].sensorId);
            expect(b[i].sensorType, a[i].sensorType);
            expect(b[i].seq, a[i].seq);
            expect(b[i].status, a[i].status);
            expect(b[i].source, DataSource.simulated);
            expect(b[i].isSynthetic, isTrue);
            expect(b[i].timestamp, closeTo(a[i].timestamp, 1e-9));
            expect(
              jsonEncode([for (final m in b[i].measurements) m.toJson()]),
              jsonEncode([for (final m in a[i].measurements) m.toJson()]),
            );
          }
          total += a.length;
        }
        expect(total, greaterThan(0));
        final s = ext.status;
        expect(s.synthetic, isTrue);
        expect(s.connected, isTrue);
        expect(s.node, MockHardwareTransport.nodeName);
        expect(s.clockOffset, closeTo(-100, 1e-9));
        expect(s.framesAccepted, total);
        expect(s.linesReceived, total + 1);
        expect(s.linesRejected, 0);
        expect(s.framesLost, 0);
        expect(s.announcedSensors, [for (final c in inner.sensors) c.id]);
        await ext.stop();
        expect(ext.status.connected, isFalse);
        expect(ext.poll(5), isEmpty);
      },
    );

    test('hat hataları sayılır, bozuk satır çerçeveye dönüşmez', () async {
      final direct = SimulatedSensorProvider(engine());
      await direct.start();
      final inner = SimulatedSensorProvider(engine());
      final ext = ExternalSensorProvider(
        MockHardwareTransport(inner, faultRate: 0.2, seed: 3),
        sensors: inner.sensors,
      );
      await ext.start();
      var sent = 0;
      var got = 0;
      for (var t = 0.1; t < 5.0; t += 0.1) {
        sent += direct.poll(t).length;
        got += ext.poll(t).length;
      }
      final s = ext.status;
      expect(s.framesAccepted, got);
      expect(got, lessThan(sent));
      expect(got, greaterThan(sent ~/ 2));
      expect(s.linesRejected, greaterThan(0));
      expect(s.framesLost, greaterThan(0));
      expect(s.rejectedBy.keys.toSet(), {
        HardwareLineError.badChecksum,
        HardwareLineError.malformed,
        HardwareLineError.outOfOrder,
      });
      expect(s.lastError, isNotNull);
    });
  });

  test('sahte donanım ayarları JSON ile korunur', () {
    const s = AppSettings(mockHardwareEnabled: true, mockHardwareFaults: true);
    final r = AppSettings.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    expect(r.mockHardwareEnabled, isTrue);
    expect(r.mockHardwareFaults, isTrue);
    expect(const AppSettings().mockHardwareEnabled, isFalse);
    expect(AppSettings.fromJson(const {}).mockHardwareEnabled, isFalse);
  });

  testWidgets('donanım ekranı: uyarı, sahte düğüm, sayaçlar', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 3000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appServicesProvider.overrideWithValue(
            AppServices.memory(
              settings: const AppSettings(onboardingDone: true),
            ),
          ),
        ],
        child: const GTechApp(initialLocation: '/more/hardware'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Harici donanım'), findsOneWidget);
    expect(find.byKey(const ValueKey('hw_disclaimer')), findsOneWidget);
    expect(find.textContaining('donanım bağlantısı YOKTUR'), findsOneWidget);
    expect(find.byKey(const ValueKey('hw_inactive')), findsOneWidget);
    expect(find.byKey(const ValueKey('hw_mock_tag')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('hw_mock_switch')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('hw_inactive')), findsNothing);
    expect(find.text('SAHTE DONANIM'), findsOneWidget);
    expect(find.text('El sıkışma bekleniyor'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    final session = container.read(sessionProvider.notifier);
    await session.start();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    session.pause();
    await tester.pump();
    final hw = container.read(sessionProvider).hardware!;
    expect(hw.synthetic, isTrue);
    expect(hw.handshakeDone, isTrue);
    expect(hw.framesAccepted, greaterThan(0));
    expect(hw.linesRejected, 0);
    expect(find.text('Bağlı'), findsOneWidget);
    expect(find.text('mock-node'), findsOneWidget);
    expect(find.text('${hw.framesAccepted}'), findsWidgets);
    expect(find.byKey(const ValueKey('hw_reasons')), findsNothing);
    // Algılama hattı sahte düğümden gelen veriyle çalıştı.
    expect(container.read(sessionProvider).output, isNotNull);

    // Hat hatası açılınca oturum yeniden kurulur ve retler sayılır.
    await tester.tap(find.byKey(const ValueKey('hw_fault_switch')));
    await tester.pumpAndSettle();
    await session.start();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    session.pause();
    await tester.pump();
    final faulty = container.read(sessionProvider).hardware!;
    expect(faulty.linesRejected, greaterThan(0));
    expect(find.byKey(const ValueKey('hw_reasons')), findsOneWidget);
    expect(find.text('Yok'), findsNothing);
  });
}

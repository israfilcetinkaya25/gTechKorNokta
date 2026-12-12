import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/app/app.dart';
import 'package:gtech_mobile/app/providers.dart';
import 'package:gtech_mobile/app/session_controller.dart';
import 'package:gtech_mobile/domain/algorithms/session_export.dart';
import 'package:gtech_mobile/domain/models/app_models.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/measurements.dart';
import 'package:gtech_mobile/domain/models/risk.dart';
import 'package:gtech_mobile/domain/models/sensor.dart';
import 'package:gtech_mobile/infrastructure/export/export_service.dart';
import 'package:gtech_mobile/infrastructure/sensors/replay_sensor_provider.dart';

SensorFrame _frame(String id, double t, int seq, {DataSource? source}) =>
    SensorFrame(
      sensorId: id,
      sensorType: SensorType.radar,
      source: source ?? DataSource.simulated,
      timestamp: t,
      seq: seq,
      measurements: const [],
    );

const _radar = SensorConfiguration(
  id: 'r',
  name: 'R',
  type: SensorType.radar,
  pose: SensorPose(x: 0, y: 0),
);
const _slow = SensorConfiguration(
  id: 'slow',
  name: 'S',
  type: SensorType.radar,
  pose: SensorPose(x: 0, y: 0),
  latency: 0.2,
);

AppServices _services({bool record = true, MemoryExportService? exporter}) =>
    AppServices.memory(
      settings: AppSettings(onboardingDone: true, recordSessions: record),
      exporter: exporter,
    );

ProviderContainer _container(AppServices services) {
  final c = ProviderContainer(
    overrides: [appServicesProvider.overrideWithValue(services)],
  );
  addTearDown(c.dispose);
  final sub = c.listen(sessionProvider, (_, _) {});
  addTearDown(sub.close);
  return c;
}

Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// Oturumu sonuna kadar ilerletir ve her döngünün özetini döndürür.
List<String> _runToEnd(ProviderContainer c) {
  final ctrl = c.read(sessionProvider.notifier);
  final log = <String>[];
  for (var i = 0; i < 2000; i++) {
    ctrl.advance(0.05);
    final s = c.read(sessionProvider);
    final o = s.output!;
    log.add(
      '${o.time.toStringAsFixed(2)} ${o.confirmedTrackCount} '
      '${o.risk.overall.name} ${o.ego.speed.toStringAsFixed(3)}',
    );
    if (s.status == SessionStatus.finished) return log;
  }
  fail('oturum bitmedi');
}

/// Varsayılan senaryoyu kaydederek çalıştırır; kaydın kimliğini döndürür.
Future<(String, List<String>)> _record(ProviderContainer c) async {
  final ctrl = c.read(sessionProvider.notifier);
  await ctrl.start();
  ctrl.pause();
  final id = c.read(sessionProvider).sessionId!;
  final log = _runToEnd(c);
  await _settle();
  return (id, log);
}

void main() {
  group('ReplaySensorProvider', () {
    test(
      'çerçeveleri ölçüm anı + gecikmede, özgün kaynağı koruyarak verir',
      () async {
        final p = ReplaySensorProvider(
          [
            _frame('slow', 0.0, 0),
            _frame('r', 0.1, 0),
            _frame('r', 0.2, 1, source: DataSource.phone),
          ],
          sensors: const [_radar, _slow],
        );
        expect(p.poll(1), isEmpty, reason: 'başlatılmadan veri vermez');
        await p.start();
        expect(p.poll(0.05), isEmpty);
        expect(p.poll(0.1).single.sensorId, 'r');
        // Gecikmeli sensörün çerçevesi 0,2 s sonra ulaşır.
        final later = p.poll(0.2);
        expect(later.map((f) => f.sensorId), ['slow', 'r']);
        expect(later.every((f) => f.source == DataSource.replay), isTrue);
        expect(later[0].originalSource, DataSource.simulated);
        expect(later[0].isSynthetic, isTrue);
        // Gerçek veri oynatmada da gerçek kalır.
        expect(later[1].originalSource, DataSource.phone);
        expect(later[1].isSynthetic, isFalse);
        expect(p.finished, isTrue);
        expect(p.poll(5), isEmpty, reason: 'kayıtta olmayan veri üretilmez');
        // Yeniden başlatınca baştan oynar.
        await p.start();
        expect(p.poll(5).length, 3);
      },
    );
  });

  group('SessionExport', () {
    final alert = AlertEvent(
      id: 'a1',
      wallTime: DateTime.utc(2026, 12, 12, 10, 30),
      sessionTime: 3.25,
      level: RiskLevel.medium,
      side: ZoneSide.right,
      reason: RiskReason.inBlindSpot,
      synthetic: true,
      channels: const {AlertChannelType.visual, AlertChannelType.sound},
      objectClass: ObjectClass.motorcycle,
      trackId: 4,
      sessionId: 's,1',
    );

    test('uyarı CSV: başlık, kaçış, boş hücre, ondalık nokta', () {
      final csv = SessionExport.alertsCsv([alert]);
      expect(csv.startsWith('﻿'), isTrue);
      final lines = const LineSplitter().convert(csv.substring(1));
      expect(lines.length, 2);
      final header = lines[0].split(',');
      expect(header, contains('session_time_s'));
      expect(header, contains('distance_m'));
      // Virgül içeren alan tırnaklanır.
      expect(lines[1], contains('"s,1"'));
      expect(lines[1], contains('2026-12-12T10:30:00.000Z'));
      expect(lines[1], contains(',3.25,synthetic,medium,right,inBlindSpot,'));
      // Bilinmeyen TTC ve mesafe boş hücredir (0 yazılmaz).
      expect(lines[1], contains(',4,,,sound visual'));
    });

    test('çerçeve CSV: "hedef yok" satırı ve sütun sayısı tutarlı', () {
      final csv = SessionExport.framesCsv([
        _frame('r', 0.5, 0),
        SensorFrame(
          sensorId: 'r',
          sensorType: SensorType.radar,
          source: DataSource.replay,
          originalSource: DataSource.phone,
          timestamp: 0.6,
          seq: 1,
          measurements: const [
            RadarDetection(range: 12.5, azimuth: -0.25, radialVelocity: null),
            CameraDetection(
              objectClass: ObjectClass.car,
              confidence: 0.8,
              azimuth: 0.1,
              estimatedRange: 9,
            ),
          ],
        ),
      ]);
      final lines = const LineSplitter().convert(csv.substring(1));
      final cols = lines[0].split(',').length;
      expect(lines.length, 4);
      for (final l in lines) {
        expect(l.split(',').length, cols, reason: l);
      }
      expect(lines[1].split(',')[7], 'none');
      expect(lines[1], contains(',simulated,synthetic,'));
      // Oynatılan gerçek veri, özgün kaynağıyla ve "real" olarak yazılır.
      expect(lines[2], contains(',phone,real,'));
      expect(lines[2], contains(',radar,true,12.5,-0.25,,'));
      expect(lines[3], contains(',camera,true,9,0.1,,car,0.8,true,'));
    });

    test('oturum JSON ve oturum modeli gidiş-dönüş', () {
      final session = SimulationSession(
        id: 's1',
        startedAt: DateTime.utc(2026, 12, 12),
        mode: OperatingMode.hybrid,
        profileId: 'p',
        duration: 4,
        synthetic: false,
        intents: const [
          IntentChange(
            time: 1.5,
            indicator: TurnIndicator.right,
            gear: Gear.forward,
          ),
        ],
      );
      final text = SessionExport.sessionJson(
        session,
        alerts: [alert],
        frames: [_frame('r', 0.5, 0)],
        exportedAt: DateTime.utc(2026, 12, 13),
        appVersion: '9.9.9',
      );
      final j = jsonDecode(text) as Map<String, dynamic>;
      expect(j['format'], 'gtech-session');
      expect(j['appVersion'], '9.9.9');
      expect((j['alerts'] as List).single['id'], 'a1');
      expect((j['frames'] as List).single['sensorId'], 'r');
      final back = SimulationSession.fromJson(
        j['session'] as Map<String, dynamic>,
      );
      expect(back.mode, OperatingMode.hybrid);
      expect(back.synthetic, isFalse);
      expect(back.intents.single.indicator, TurnIndicator.right);
      expect(back.intents.single.time, 1.5);
      expect(back.profile, isNull);
    });
  });

  group('Kayıt ve oynatma', () {
    test('kayıt profil ve çerçevelerle saklanır', () async {
      final services = _services();
      final c = _container(services);
      final (id, _) = await _record(c);
      final saved = (await services.sessions.getSessions()).single;
      expect(saved.id, id);
      expect(saved.recorded, isTrue);
      expect(saved.frameCount, greaterThan(100));
      expect(saved.profile, isNotNull);
      expect(saved.profile!.sensors, isNotEmpty);
      expect(saved.intents, isNotEmpty);
      expect(
        await services.sessions.frameCount(sessionId: id),
        saved.frameCount,
      );
    });

    test(
      'oynatma tekrarlanabilirdir ve özgün oturumla aynı riski verir',
      () async {
        final services = _services();
        final c = _container(services);
        final (id, original) = await _record(c);
        final alertsBefore = await services.alerts.count();
        expect(alertsBefore, greaterThan(0));
        final saved = (await services.sessions.getSessions()).single;

        final ctrl = c.read(sessionProvider.notifier);
        expect(await ctrl.loadReplay(id), isTrue);
        var s = c.read(sessionProvider);
        expect(s.mode, OperatingMode.replay);
        expect(s.isReplay, isTrue);
        expect(s.usesSimulation, isFalse);
        expect(
          s.world,
          isNull,
          reason: 'oynatmada simülasyonun gerçek durumu yok',
        );
        expect(s.replay!.id, id);
        expect(s.status, SessionStatus.idle);

        final first = _runToEnd(c);
        s = c.read(sessionProvider);
        expect(s.status, SessionStatus.finished);
        expect(s.output!.risk.assessments.every((a) => a.synthetic), isTrue);
        expect(s.alertCount, greaterThan(0));

        // Başa dönüp yeniden oynatınca birebir aynı çıktı.
        await ctrl.reset();
        expect(c.read(sessionProvider).time, 0);
        final second = _runToEnd(c);
        expect(second, first);

        // Özgün oturumla aynı en yüksek risk seviyesine ulaşılır.
        RiskLevel maxOf(List<String> log) => log
            .map((l) => RiskLevel.values.byName(l.split(' ')[2]))
            .reduce((a, b) => a.priority >= b.priority ? a : b);
        expect(maxOf(first), saved.maxLevel);
        expect(maxOf(first), maxOf(original));

        await _settle();
        // Oynatma geçmişe yeni uyarı veya oturum yazmaz.
        expect(await services.alerts.count(), alertsBefore);
        expect((await services.sessions.getSessions()).length, 1);

        await ctrl.exitReplay();
        s = c.read(sessionProvider);
        expect(s.mode, OperatingMode.fullSimulation);
        expect(s.replay, isNull);
        expect(s.world, isNotNull);
      },
    );

    test('çerçevesi olmayan oturum oynatılamaz', () async {
      final services = _services(record: false);
      final c = _container(services);
      final (id, _) = await _record(c);
      final saved = (await services.sessions.getSessions()).single;
      expect(saved.recorded, isFalse);
      final ctrl = c.read(sessionProvider.notifier);
      expect(await ctrl.loadReplay(id), isFalse);
      expect(await ctrl.loadReplay('yok'), isFalse);
      expect(c.read(sessionProvider).mode, OperatingMode.fullSimulation);
    });
  });

  testWidgets('raporlar ekranı: listele, oynat, dışa aktar, sil', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 2400);
    addTearDown(tester.view.reset);
    final exporter = MemoryExportService();
    final services = _services(exporter: exporter);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appServicesProvider.overrideWithValue(services)],
        child: const GTechApp(initialLocation: '/more/reports'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Henüz kayıtlı oturum yok.'), findsOneWidget);

    final c = ProviderScope.containerOf(tester.element(find.byType(GTechApp)));
    late String id;
    await tester.runAsync(() async => id = (await _record(c)).$1);
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('session_$id')), findsOneWidget);
    expect(find.text('Kayıtlı'), findsOneWidget);

    // JSON dışa aktarma: içerik gerçekten kayıttaki oturumdur.
    await tester.tap(find.byKey(ValueKey('session_menu_$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('JSON dışa aktar'));
    await tester.runAsync(_settle);
    await tester.pumpAndSettle();
    final name = exporter.files.keys.single;
    expect(name, endsWith('.json'));
    final j = jsonDecode(exporter.files[name]!) as Map<String, dynamic>;
    expect((j['session'] as Map)['id'], id);
    expect(j['frames'], isNotEmpty);
    expect(j['alerts'], isNotEmpty);

    // Oynat: oynatma paneli görünür.
    await tester.tap(find.byKey(ValueKey('session_play_$id')));
    await tester.runAsync(_settle);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('replay_panel')), findsOneWidget);
    expect(find.text('KAYIT'), findsWidgets);
    expect(c.read(sessionProvider).isReplay, isTrue);

    await tester.tap(find.byKey(const ValueKey('replay_exit')));
    await tester.runAsync(_settle);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('replay_panel')), findsNothing);

    // Sil.
    await tester.tap(find.byKey(ValueKey('session_menu_$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil').last);
    await tester.runAsync(_settle);
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('session_$id')), findsNothing);
    expect(await tester.runAsync(() => services.sessions.frameCount()), 0);
  });
}

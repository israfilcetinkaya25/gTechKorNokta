import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/app/app.dart';
import 'package:gtech_mobile/app/providers.dart';
import 'package:gtech_mobile/app/session_controller.dart';
import 'package:gtech_mobile/domain/models/app_models.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/measurements.dart';
import 'package:gtech_mobile/infrastructure/sensors/phone_sensor_provider.dart';

/// Testlerin elle beslediği sahte telefon sensör kaynağı.
class FakePhoneSensorSource implements PhoneSensorSource {
  FakePhoneSensorSource({this.access = LocationAccess.granted});

  LocationAccess access;
  int accessRequests = 0;
  final accel = StreamController<Vec3>.broadcast(sync: true);
  final gyro = StreamController<Vec3>.broadcast(sync: true);
  final gps = StreamController<PhoneGpsFix>.broadcast(sync: true);

  @override
  Stream<Vec3> accelerometer() => accel.stream;

  @override
  Stream<Vec3> gyroscope() => gyro.stream;

  @override
  Future<LocationAccess> ensureLocationAccess() async {
    accessRequests++;
    return access;
  }

  @override
  Stream<PhoneGpsFix> positions() => gps.stream;
}

const _flat = (x: 0.0, y: 0.0, z: 9.81);

ProviderContainer _container(FakePhoneSensorSource source, OperatingMode mode) {
  final c = ProviderContainer(
    overrides: [
      appServicesProvider.overrideWithValue(
        AppServices.memory(
          settings: AppSettings(onboardingDone: true, operatingMode: mode),
          phoneSensors: source,
        ),
      ),
    ],
  );
  addTearDown(c.dispose);
  final sub = c.listen(sessionProvider, (_, _) {});
  addTearDown(sub.close);
  return c;
}

void main() {
  group('PhoneSensorProvider', () {
    test('başlatılmadan veri üretmez ve izin istemez', () {
      final src = FakePhoneSensorSource();
      final p = PhoneSensorProvider(src);
      src.gyro.add((x: 0, y: 0, z: 1));
      expect(p.poll(1), isEmpty);
      expect(src.accessRequests, 0);
    });

    test('sapma hızı düşey eksen etrafındadır (montajdan bağımsız)', () async {
      final src = FakePhoneSensorSource();
      final p = PhoneSensorProvider(src);
      await p.start();

      // Telefon masada düz: düşey = cihazın z ekseni.
      src.accel.add(_flat);
      src.gyro.add((x: 0.3, y: -0.2, z: 0.5));
      var imu = p.poll(0.1).single.measurements.single as ImuMeasurement;
      expect(imu.yawRate, closeTo(0.5, 1e-9));
      expect(imu.gyroX, 0.3);

      // Telefon dik (tutucuda): düşey = cihazın y ekseni. Süzgecin oturması
      // için birkaç örnek gerekir.
      for (var i = 0; i < 200; i++) {
        src.accel.add((x: 0.0, y: 9.81, z: 0.0));
      }
      src.gyro.add((x: 0.0, y: 0.4, z: 0.9));
      imu = p.poll(0.2).single.measurements.single as ImuMeasurement;
      expect(imu.yawRate, closeTo(0.4, 1e-3));
      await p.stop();
    });

    test('ivmeölçer yoksa sapma hızı null kalır, uydurulmaz', () async {
      final src = FakePhoneSensorSource();
      final p = PhoneSensorProvider(src);
      await p.start();
      src.gyro.add((x: 0, y: 0, z: 0.7));
      final imu = p.poll(0.1).single.measurements.single as ImuMeasurement;
      expect(imu.yawRate, isNull);
      expect(imu.gyroZ, 0.7);
      expect(imu.accelX, isNull);
      await p.stop();
    });

    test('yeni ölçüm yoksa çerçeve yollamaz (veri yok ≠ hedef yok)', () async {
      final src = FakePhoneSensorSource();
      final p = PhoneSensorProvider(src);
      await p.start();
      src.accel.add(_flat);
      expect(p.poll(0.1), hasLength(1));
      expect(p.poll(0.2), isEmpty);
      expect(p.poll(0.3), isEmpty);
      await p.stop();
    });

    test('GPS: bilinmeyen hız null, yön radyana çevrilir', () async {
      final src = FakePhoneSensorSource();
      final p = PhoneSensorProvider(src);
      await p.start();
      src.gps.add(
        const PhoneGpsFix(latitude: 41.0, longitude: 29.0, accuracy: 4),
      );
      var f = p.poll(1).single;
      expect(f.source, DataSource.phone);
      var g = f.measurements.single as GpsMeasurement;
      expect(g.speed, isNull);
      expect(g.heading, isNull);
      expect(g.accuracy, 4);

      // Kuzeye (0°) gidiş → doğudan saat yönünün tersine +90°.
      src.gps.add(
        const PhoneGpsFix(
          latitude: 41.0,
          longitude: 29.0,
          speed: 12,
          headingDegrees: 0,
        ),
      );
      f = p.poll(2).single;
      g = f.measurements.single as GpsMeasurement;
      expect(g.speed, 12);
      expect(g.heading, closeTo(1.5708, 1e-3));
      expect(f.seq, 1);
      await p.stop();
    });

    test('konum izni reddedilirse GPS dinlenmez, IMU çalışır', () async {
      final src = FakePhoneSensorSource(access: LocationAccess.denied);
      final p = PhoneSensorProvider(src);
      await p.start();
      expect(src.gps.hasListener, isFalse);
      src.accel.add(_flat);
      expect(p.poll(0.1).single.sensorType, SensorType.imu);
      final caps = await p.capabilities();
      expect(
        caps.firstWhere((c) => c.type == SensorType.gps).available,
        isFalse,
      );
      expect(p.live.location, LocationAccess.denied);
      await p.stop();
    });
  });

  group('Çalışma modları', () {
    test('telefon modu: gerçek veri, risk "veri yetersiz"', () async {
      final src = FakePhoneSensorSource();
      final c = _container(src, OperatingMode.phoneSensors);
      final ctrl = c.read(sessionProvider.notifier);

      var s = c.read(sessionProvider);
      expect(s.mode, OperatingMode.phoneSensors);
      expect(s.world, isNull);
      expect(s.usesSimulation, isFalse);
      // İzin, oturum başlatılana kadar istenmez.
      expect(src.accessRequests, 0);
      // Araçta takılı algılama sensörü yok: yalnızca telefonun sensörleri.
      expect(s.profile.sensors.map((e) => e.source).toSet(), {
        DataSource.phone,
      });

      await ctrl.start();
      expect(src.accessRequests, 1);
      for (var i = 0; i < 40; i++) {
        src.accel.add(_flat);
        src.gyro.add((x: 0, y: 0, z: 0.2));
        if (i % 10 == 0) {
          src.gps.add(
            const PhoneGpsFix(latitude: 41, longitude: 29, speed: 10),
          );
        }
        ctrl.advance(0.1);
      }
      ctrl.pause();

      s = c.read(sessionProvider);
      expect(s.time, closeTo(4.0, 1e-6));
      final out = s.output!;
      expect(out.ego.speed, closeTo(10, 1e-6));
      expect(out.ego.yawRate, closeTo(0.2, 1e-6));
      expect(out.tracks, isEmpty);
      expect(out.risk.overall, RiskLevel.insufficientData);
      expect(out.risk.assessments.every((a) => !a.synthetic), isTrue);
      expect(s.phone!.fix!.speed, 10);
      // Duraklatınca sensör dinleme (konum dahil) durur.
      expect(src.gps.hasListener, isFalse);
      expect(src.accel.hasListener, isFalse);
    });

    test('hibrit: simülasyon sonucu telefon verisinden etkilenmez', () async {
      Future<List<String>> run(OperatingMode mode, bool feed) async {
        final src = FakePhoneSensorSource();
        final c = _container(src, mode);
        final ctrl = c.read(sessionProvider.notifier);
        await ctrl.start();
        final log = <String>[];
        for (var i = 0; i < 120; i++) {
          if (feed) {
            src.accel.add(_flat);
            // Sanal araçla çelişen gerçek hareket: hızlı dönüş ve 30 m/s.
            src.gyro.add((x: 0, y: 0, z: 1.5));
            src.gps.add(
              const PhoneGpsFix(latitude: 41, longitude: 29, speed: 30),
            );
          }
          ctrl.advance(0.05);
          final o = c.read(sessionProvider).output!;
          log.add(
            '${o.ego.speed.toStringAsFixed(4)} '
            '${o.ego.yawRate.toStringAsFixed(4)} '
            '${o.confirmedTrackCount} ${o.risk.overall.name}',
          );
        }
        ctrl.pause();
        if (mode == OperatingMode.hybrid) {
          final s = c.read(sessionProvider);
          expect(s.world, isNotNull);
          expect(s.usesPhone, isTrue);
          final st = s.output!.sensorStatus;
          expect(
            st[PhoneSensorProvider.imuId]!.state,
            SensorConnectionState.active,
          );
          expect(st[PhoneSensorProvider.imuId]!.source, DataSource.phone);
          expect(s.phone!.yawRate, closeTo(1.5, 1e-6));
        }
        return log;
      }

      final sim = await run(OperatingMode.fullSimulation, false);
      final hybrid = await run(OperatingMode.hybrid, true);
      expect(hybrid, sim);
    });

    test('mod değişince oturum baştan kurulur', () async {
      final src = FakePhoneSensorSource();
      final c = _container(src, OperatingMode.fullSimulation);
      final ctrl = c.read(sessionProvider.notifier);
      ctrl.advance(1);
      expect(c.read(sessionProvider).time, greaterThan(0.5));

      c
          .read(settingsProvider.notifier)
          .change((s) => s.copyWith(operatingMode: OperatingMode.phoneSensors));
      await Future<void>.delayed(Duration.zero);
      var s = c.read(sessionProvider);
      expect(s.mode, OperatingMode.phoneSensors);
      expect(s.time, 0);
      expect(s.output, isNull);

      // Oynatma henüz yok: tam simülasyon gibi davranır.
      c
          .read(settingsProvider.notifier)
          .change((s) => s.copyWith(operatingMode: OperatingMode.replay));
      await Future<void>.delayed(Duration.zero);
      s = c.read(sessionProvider);
      expect(s.mode, OperatingMode.fullSimulation);
      expect(s.world, isNotNull);
    });
  });

  testWidgets('panelden çalışma modu seçilir ve not gösterilir', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1600);
    addTearDown(tester.view.reset);
    final services = AppServices.memory(
      settings: const AppSettings(onboardingDone: true),
      phoneSensors: FakePhoneSensorSource(),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appServicesProvider.overrideWithValue(services)],
        child: const GTechApp(initialLocation: '/dashboard'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('SENTETİK'), findsWidgets);
    expect(find.text('GERÇEK'), findsNothing);

    await tester.tap(find.text('Tam simülasyon'));
    await tester.pumpAndSettle();
    expect(find.text('Çalışma modunu seç'), findsOneWidget);
    // Oynatma henüz seçilemez.
    final replay = tester.widget<ListTile>(
      find.byKey(const ValueKey('mode_replay')),
    );
    expect(replay.enabled, isFalse);

    await tester.tap(find.byKey(const ValueKey('mode_phoneSensors')));
    await tester.pumpAndSettle();
    expect(
      (await services.settings.load()).operatingMode,
      OperatingMode.phoneSensors,
    );
    expect(find.text('GERÇEK'), findsWidgets);
    expect(find.text('SENTETİK'), findsNothing);
    expect(
      find.textContaining('telefon yalnızca kendi hareketini ölçer'),
      findsOneWidget,
    );
  });
}

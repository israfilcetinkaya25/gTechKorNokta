import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/app/app.dart';
import 'package:gtech_mobile/app/calibration_capture.dart';
import 'package:gtech_mobile/app/providers.dart';
import 'package:gtech_mobile/app/session_controller.dart';
import 'package:gtech_mobile/domain/algorithms/mount_calibration.dart';
import 'package:gtech_mobile/domain/algorithms/vehicle_defaults.dart';
import 'package:gtech_mobile/domain/models/app_models.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/infrastructure/memory/memory_repositories.dart';
import 'package:gtech_mobile/infrastructure/sensors/camera_sensor_provider.dart';
import 'package:gtech_mobile/infrastructure/sensors/phone_sensor_provider.dart';

class _FakePhone implements PhoneSensorSource {
  final accel = StreamController<Vec3>.broadcast(sync: true);
  final gyro = StreamController<Vec3>.broadcast(sync: true);

  @override
  Stream<Vec3> accelerometer() => accel.stream;

  @override
  Stream<Vec3> gyroscope() => gyro.stream;

  @override
  Future<LocationAccess> ensureLocationAccess() async => LocationAccess.denied;

  @override
  Stream<PhoneGpsFix> positions() => const Stream.empty();

  /// [n] durağan örnek yollar.
  void feed(Vec3 a, Vec3 w, {int n = 30}) {
    for (var i = 0; i < n; i++) {
      // Küçük, belirlenimci titreşim.
      final e = (i.isEven ? 1 : -1) * 0.01;
      accel.add((x: a.x + e, y: a.y - e, z: a.z + e));
      gyro.add((x: w.x + e / 10, y: w.y, z: w.z - e / 10));
    }
  }
}

const Vec3 _upright = (x: 0, y: 9.81, z: 0);
const Vec3 _still = (x: 0, y: 0, z: 0);

List<Vec3> _n(Vec3 v, [int n = 30]) => List.filled(n, v);

CalibrationProfile _mounted({Vec3? forward}) {
  final c = const CalibrationProfile().withMount(
    up: (x: 0, y: 0, z: 1),
    gravity: 9.81,
    gyroBias: (x: 0, y: 0, z: 0.02),
    at: DateTime(2026),
  );
  return forward == null ? c : c.withForward(forward, DateTime(2026, 1, 2));
}

void main() {
  group('MountCalibration', () {
    test('dururken: eğim ve jiroskop sapması ölçülür', () {
      final (r, f) = MountCalibration.stationary(
        _n(_upright),
        _n((x: 0.01, y: -0.02, z: 0.005)),
      );
      expect(f, isNull);
      expect(r!.up.y, closeTo(1, 1e-9));
      expect(r.gravity, closeTo(9.81, 1e-9));
      expect(r.gyroBias.y, closeTo(-0.02, 1e-12));
      expect(r.accelSpread, closeTo(0, 1e-9));
      // Dik duran telefon: ekran normali yatay, yana yatış yok.
      expect(MountCalibration.tilt(r.up), closeTo(math.pi / 2, 1e-9));
      expect(MountCalibration.roll(r.up), closeTo(0, 1e-9));
    });

    test('yetersiz örnek, hareket veya bozuk ivmeölçer sonuç üretmez', () {
      expect(MountCalibration.stationary(_n(_upright, 5), _n(_still, 5)), (
        null,
        CalibrationFailure.notEnoughSamples,
      ));
      expect(MountCalibration.stationary(_n(_upright), const []), (
        null,
        CalibrationFailure.notEnoughSamples,
      ));
      // Sallanan telefon.
      final shaky = [
        for (var i = 0; i < 30; i++)
          (x: i.isEven ? 2.0 : -2.0, y: 9.81, z: 0.0),
      ];
      expect(
        MountCalibration.stationary(shaky, _n(_still)).$2,
        CalibrationFailure.moving,
      );
      // Sabit hızla dönen telefon: "sapma" olamayacak kadar büyük.
      expect(
        MountCalibration.stationary(_n(_upright), _n((x: 0, y: 0, z: 0.5))).$2,
        CalibrationFailure.moving,
      );
      expect(
        MountCalibration.stationary(_n((x: 0, y: 5, z: 0)), _n(_still)).$2,
        CalibrationFailure.gravityOutOfRange,
      );
    });

    test('yatık telefonda yana yatış tanımsızdır', () {
      expect(MountCalibration.roll((x: 0, y: 0, z: 1)), isNull);
      expect(MountCalibration.tilt((x: 0, y: 0, z: 1)), closeTo(0, 1e-9));
    });

    test('ileri yön: yatay ivmenin yönü; zayıf ivme sonuç üretmez', () {
      const up = (x: 0.0, y: 1.0, z: 0.0);
      final (fwd, f) = MountCalibration.forward(
        // Hızlanma −z yönünde; düşey sarsıntı (y) ileri yönü etkilemez.
        _n((x: 0, y: 10.4, z: -2)),
        up: up,
        gravity: 9.81,
      );
      expect(f, isNull);
      expect(fwd!.z, closeTo(-1, 1e-9));
      expect(fwd.y.abs(), lessThan(1e-9));

      expect(
        MountCalibration.forward(
          _n((x: 0.2, y: 9.81, z: 0.1)),
          up: up,
          gravity: 9.81,
        ),
        (null, CalibrationFailure.accelerationTooWeak),
      );
      expect(
        MountCalibration.forward(_n(_upright, 3), up: up, gravity: 9.81).$2,
        CalibrationFailure.notEnoughSamples,
      );
    });

    test('araç ivmesi: ileri + ve sol +; ileri yön yoksa null', () {
      const sample = (x: 1.0, y: 2.0, z: 9.81);
      expect(MountCalibration.vehicleAcceleration(sample, _mounted()), isNull);
      // Telefon sırtüstü, üst kenarı ileri bakıyor: cihazın +x'i sağdır.
      final a = MountCalibration.vehicleAcceleration(
        sample,
        _mounted(forward: (x: 0, y: 1, z: 0)),
      )!;
      expect(a.longitudinal, closeTo(2, 1e-9));
      expect(a.lateral, closeTo(-1, 1e-9));
    });
  });

  group('CalibrationProfile', () {
    test('boş profil: hiçbir değer uydurulmaz', () {
      const c = CalibrationProfile();
      expect(c.mountStatus, CalibrationStatus.notCalibrated);
      expect(c.cameraStatus, CalibrationStatus.notCalibrated);
      expect(c.mountUp, isNull);
      expect(c.gyroBias, isNull);
      expect(c.cameraHorizontalFov, isNull);
      final back = CalibrationProfile.fromJson(
        jsonDecode(jsonEncode(c.toJson())) as Map<String, dynamic>,
      );
      expect(back.hasMount, isFalse);
      expect(back.hasCamera, isFalse);
    });

    test('gidiş-dönüş ve durum geçişleri', () {
      var c = _mounted();
      expect(c.mountStatus, CalibrationStatus.estimated);
      c = c
          .withForward((x: 0, y: 1, z: 0), DateTime(2026, 1, 2))
          .withCamera(
            x: -0.5,
            y: 0.3,
            height: 1.4,
            yaw: math.pi,
            horizontalFov: 1.1,
            at: DateTime(2026, 1, 3),
          );
      expect(c.mountStatus, CalibrationStatus.calibrated);
      expect(c.cameraStatus, CalibrationStatus.estimated);
      final back = CalibrationProfile.fromJson(
        jsonDecode(jsonEncode(c.toJson())) as Map<String, dynamic>,
      );
      expect(back.mountForward, c.mountForward);
      expect(back.gyroBias, c.gyroBias);
      expect(back.cameraHeight, 1.4);
      expect(back.cameraSetAt, DateTime(2026, 1, 3));

      // Yeniden durağan kalibrasyon: telefon yerinden oynamış olabilir,
      // eski ileri yön geçersizdir. Kamera değerleri korunur.
      final again = c.withMount(
        up: (x: 0, y: 1, z: 0),
        gravity: 9.8,
        gyroBias: (x: 0, y: 0, z: 0),
        at: DateTime(2026, 2),
      );
      expect(again.mountForward, isNull);
      expect(again.mountStatus, CalibrationStatus.estimated);
      expect(again.hasCamera, isTrue);
      expect(c.withoutMount().hasMount, isFalse);
      expect(c.withoutMount().hasCamera, isTrue);
      expect(c.withoutCamera().hasCamera, isFalse);
      expect(c.withoutCamera().hasForward, isTrue);
    });
  });

  test(
    'jiroskop sapması dönüş hızından çıkarılır; araç ivmesi hesaplanır',
    () async {
      final source = _FakePhone();
      final p = PhoneSensorProvider(source);
      await p.start();
      source.accel.add((x: 0, y: 1.5, z: 9.81));
      source.gyro.add((x: 0, y: 0, z: 0.12));
      expect(p.live.yawRate, closeTo(0.12, 0.01));
      expect(p.live.longitudinalAccel, isNull);
      expect(p.live.lateralAccel, isNull);

      p.calibration = _mounted(forward: (x: 0, y: 1, z: 0));
      expect(p.live.yawRate, closeTo(0.10, 0.01));
      expect(p.live.longitudinalAccel, closeTo(1.5, 1e-9));
      expect(p.live.lateralAccel, closeTo(0, 1e-9));
      final frame = p.poll(1).single;
      expect(
        (frame.measurements.single as dynamic).yawRate as double,
        closeTo(0.10, 0.01),
      );
      await p.stop();
    },
  );

  test('kamera yapılandırması: varsayım ya da kullanıcının girdiği konum', () {
    final g = VehicleDefaults.builtInProfiles().first.geometry;
    final assumed = CameraSensorProvider.configFor(g);
    expect(assumed.calibration, CalibrationStatus.notCalibrated);
    expect(assumed.pose.x, g.rearX);
    expect(assumed.fov, CameraSensorProvider.assumedHorizontalFov);

    final custom = CameraSensorProvider.configFor(
      g,
      const CalibrationProfile().withCamera(
        x: 1.2,
        y: -0.4,
        height: 1.5,
        yaw: 0.3,
        horizontalFov: 1.2,
        at: DateTime(2026),
      ),
    );
    expect(custom.calibration, CalibrationStatus.estimated);
    expect((custom.pose.x, custom.pose.y, custom.pose.z), (1.2, -0.4, 1.5));
    expect(custom.pose.yaw, 0.3);
    expect(custom.fov, 1.2);
    expect(custom.id, CameraSensorProvider.cameraId);
  });

  group('kalibrasyon ölçümü', () {
    (ProviderContainer, AppServices, _FakePhone) setup() {
      final source = _FakePhone();
      final services = AppServices.memory(
        settings: const AppSettings(
          onboardingDone: true,
          operatingMode: OperatingMode.phoneSensors,
        ),
        phoneSensors: source,
      );
      final c = ProviderContainer(
        overrides: [
          appServicesProvider.overrideWithValue(services),
          captureWindowProvider.overrideWithValue(
            const Duration(milliseconds: 20),
          ),
        ],
      );
      addTearDown(c.dispose);
      final sub = c.listen(calibrationCaptureProvider, (_, _) {});
      addTearDown(sub.close);
      return (c, services, source);
    }

    test('dururken ölçüm kaydedilir; ileri yön sonra ölçülür', () async {
      final (c, services, source) = setup();
      final ctrl = c.read(calibrationCaptureProvider.notifier);
      // Montaj ölçülmeden ileri yön ölçülemez.
      expect(await ctrl.capture(CaptureKind.forward), isFalse);

      var run = ctrl.capture(CaptureKind.stationary);
      expect(c.read(calibrationCaptureProvider).active, CaptureKind.stationary);
      source.feed(_upright, (x: 0, y: 0, z: 0.01));
      expect(await run, isTrue);
      var cal = c.read(calibrationProvider);
      expect(cal.mountStatus, CalibrationStatus.estimated);
      expect(cal.mountUp!.y, closeTo(1, 1e-3));
      expect(cal.gyroBias!.z, closeTo(0.01, 1e-3));
      expect(c.read(calibrationCaptureProvider).active, isNull);
      expect(c.read(calibrationCaptureProvider).lastOk, CaptureKind.stationary);
      // Kalıcı depoya yazıldı.
      expect((await services.settings.loadCalibration()).hasMount, isTrue);

      run = ctrl.capture(CaptureKind.forward);
      source.feed((x: 0, y: 9.81, z: -1.5), _still);
      expect(await run, isTrue);
      cal = c.read(calibrationProvider);
      expect(cal.mountStatus, CalibrationStatus.calibrated);
      expect(cal.mountForward!.z, closeTo(-1, 1e-2));
      final logs = (services.logs as MemoryLogRepository).items;
      expect(logs.where((e) => e.tag == 'calibration'), hasLength(2));
    });

    test('başarısız ölçüm kalibrasyonu değiştirmez', () async {
      final (c, services, source) = setup();
      final ctrl = c.read(calibrationCaptureProvider.notifier);
      // Hiç örnek gelmedi.
      expect(await ctrl.capture(CaptureKind.stationary), isFalse);
      expect(
        c.read(calibrationCaptureProvider).failure,
        CalibrationFailure.notEnoughSamples,
      );
      expect(c.read(calibrationProvider).hasMount, isFalse);

      // Hareketli telefon.
      final run = ctrl.capture(CaptureKind.stationary);
      for (var i = 0; i < 30; i++) {
        source.accel.add((x: i.isEven ? 3.0 : -3.0, y: 9.81, z: 0));
        source.gyro.add(_still);
      }
      expect(await run, isFalse);
      expect(
        c.read(calibrationCaptureProvider).failure,
        CalibrationFailure.moving,
      );
      expect(c.read(calibrationProvider).hasMount, isFalse);
      expect((await services.settings.loadCalibration()).hasMount, isFalse);
    });

    test('çalışan oturum yeni kalibrasyonu hemen kullanır', () async {
      final (c, _, source) = setup();
      final sub = c.listen(sessionProvider, (_, _) {});
      addTearDown(sub.close);
      final session = c.read(sessionProvider.notifier);
      await session.start();
      addTearDown(session.pause);
      source.accel.add((x: 0, y: 0, z: 9.81));
      source.gyro.add((x: 0, y: 0, z: 0.12));
      session.advance(0.2);
      expect(c.read(sessionProvider).phone!.yawRate, closeTo(0.12, 0.01));

      c.read(calibrationProvider.notifier).set(_mounted());
      session.advance(0.2);
      expect(c.read(sessionProvider).phone!.yawRate, closeTo(0.10, 0.01));
    });
  });

  testWidgets('kalibrasyon ekranı: montaj ölçümü ve kamera konumu', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 3600);
    addTearDown(tester.view.reset);
    final source = _FakePhone();
    final services = AppServices.memory(
      settings: const AppSettings(onboardingDone: true),
      phoneSensors: source,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appServicesProvider.overrideWithValue(services)],
        child: const GTechApp(initialLocation: '/more/calibration'),
      ),
    );
    await tester.pumpAndSettle();
    final c = ProviderScope.containerOf(tester.element(find.byType(GTechApp)));

    expect(find.text('Kalibrasyon merkezi'), findsOneWidget);
    expect(find.text('Kalibre edilmedi'), findsWidgets);
    expect(find.text('VARSAYIM'), findsOneWidget);
    // İleri yön, montaj ölçülmeden başlatılamaz.
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const ValueKey('cal_forward_run')))
          .onPressed,
      isNull,
    );

    // Örnek gelmezse: hata, kalibrasyon yok.
    await tester.tap(find.byKey(const ValueKey('cal_stationary')));
    await tester.pump();
    expect(find.byKey(const ValueKey('cal_capturing')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cal_failure')), findsOneWidget);
    expect(c.read(calibrationProvider).hasMount, isFalse);

    // Durağan örneklerle: kaydedilir.
    await tester.tap(find.byKey(const ValueKey('cal_stationary')));
    await tester.pump();
    source.feed(_upright, (x: 0, y: 0, z: 0.01));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cal_failure')), findsNothing);
    expect(c.read(calibrationProvider).hasMount, isTrue);
    expect(find.text('Tahmini'), findsOneWidget);
    expect(find.text('90°'), findsOneWidget);
    expect(
      find.text('Ölçülmedi — boyuna / yanal ivme hesaplanmaz'),
      findsOneWidget,
    );

    // Kamera konumu: kaydır, kaydet.
    expect(c.read(calibrationProvider).hasCamera, isFalse);
    await tester.drag(
      find.byKey(const ValueKey('cal_slider_height')),
      const Offset(60, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('cal_camera_save')));
    await tester.pumpAndSettle();
    final cal = c.read(calibrationProvider);
    expect(cal.hasCamera, isTrue);
    expect(cal.cameraHeight, greaterThan(CameraSensorProvider.assumedHeight));
    expect(find.text('KULLANICI GİRDİ'), findsOneWidget);
    expect(find.text('VARSAYIM'), findsNothing);
    expect((await services.settings.loadCalibration()).hasCamera, isTrue);

    await tester.tap(find.byKey(const ValueKey('cal_camera_reset')));
    await tester.pumpAndSettle();
    expect(c.read(calibrationProvider).hasCamera, isFalse);
    expect(c.read(calibrationProvider).hasMount, isTrue);
    expect(find.text('VARSAYIM'), findsOneWidget);
  });
}

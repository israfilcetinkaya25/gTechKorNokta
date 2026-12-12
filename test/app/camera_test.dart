import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/app/app.dart';
import 'package:gtech_mobile/app/providers.dart';
import 'package:gtech_mobile/app/session_controller.dart';
import 'package:gtech_mobile/domain/algorithms/camera_geometry.dart';
import 'package:gtech_mobile/domain/algorithms/vehicle_defaults.dart';
import 'package:gtech_mobile/domain/models/app_models.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/measurements.dart';
import 'package:gtech_mobile/infrastructure/camera/camera_detection_source.dart';
import 'package:gtech_mobile/infrastructure/camera/detection_postprocess.dart';
import 'package:gtech_mobile/infrastructure/camera/image_preprocess.dart';
import 'package:gtech_mobile/infrastructure/sensors/camera_sensor_provider.dart';
import 'package:gtech_mobile/infrastructure/sensors/phone_sensor_provider.dart';

import 'phone_mode_test.dart' show FakePhoneSensorSource;

/// Testlerin elle beslediği sahte kamera + model kaynağı.
class FakeCameraSource implements CameraDetectionSource {
  FakeCameraSource({this.access = CameraAccess.granted});

  CameraAccess access;
  int starts = 0;
  int stops = 0;
  final results_ = StreamController<CameraInferenceResult>.broadcast(
    sync: true,
  );

  void emit(List<RawObjectDetection> detections) => results_.add(
    CameraInferenceResult(
      detections: detections,
      imageWidth: 480,
      imageHeight: 640,
      latencyMicros: 50000,
    ),
  );

  @override
  Future<CameraAccess> start({
    required String resolution,
    required int maxFps,
  }) async {
    starts++;
    return access;
  }

  @override
  Future<void> stop() async => stops++;

  @override
  Stream<CameraInferenceResult> results() => results_.stream;

  @override
  Widget? buildPreview() => null;

  @override
  String? get modelName => 'fake';

  @override
  String? get lastError => null;
}

RawObjectDetection _det(
  String label,
  double score, {
  double cx = 0.5,
  double top = 0.35,
  double bottom = 0.65,
  double w = 0.3,
}) => RawObjectDetection(
  label: label,
  score: score,
  box: NormalizedBox(cx - w / 2, top, cx + w / 2, bottom),
);

CameraSensorProvider _provider(FakeCameraSource src) => CameraSensorProvider(
  src,
  config: CameraSensorProvider.configFor(
    VehicleDefaults.builtInProfiles().first.geometry,
  ),
);

void main() {
  group('CameraGeometry', () {
    test('etiket eşlemesi: ilgisiz etiketler hatta girmez', () {
      expect(CameraGeometry.classOfLabel('person'), ObjectClass.pedestrian);
      expect(CameraGeometry.classOfLabel('Car'), ObjectClass.car);
      expect(CameraGeometry.classOfLabel('motorcycle'), ObjectClass.motorcycle);
      expect(CameraGeometry.classOfLabel('chair'), isNull);
      expect(CameraGeometry.classOfLabel('???'), isNull);
    });

    test('yön: görüntünün solu pozitif açı, merkez sıfır', () {
      const fov = 1.0;
      NormalizedBox at(double cx) =>
          NormalizedBox(cx - 0.05, 0.4, cx + 0.05, 0.6);
      expect(CameraGeometry.azimuth(at(0.5), fov), closeTo(0, 1e-12));
      expect(CameraGeometry.azimuth(at(0.2), fov), greaterThan(0));
      expect(CameraGeometry.azimuth(at(0.8), fov), lessThan(0));
      // Görüntü kenarı, görüş açısının yarısına denk gelir.
      expect(
        CameraGeometry.azimuth(const NormalizedBox(0, 0.4, 0, 0.6), fov),
        closeTo(fov / 2, 1e-9),
      );
    });

    test('mesafe tahmini iğne deliği modeline uyar', () {
      // 1,7 m boyunda yaya, 10 m uzakta, dikey görüş açısı 60°.
      const vfov = math.pi / 3;
      final h = 1.7 / (10 * 2 * math.tan(vfov / 2));
      final box = NormalizedBox(0.4, 0.5 - h / 2, 0.6, 0.5 + h / 2);
      expect(
        CameraGeometry.estimateRange(box, ObjectClass.pedestrian, vfov),
        closeTo(10, 1e-9),
      );
    });

    test('kesilmiş, çok küçük veya boyu bilinmeyen nesnede tahmin yok', () {
      const vfov = 1.0;
      expect(
        CameraGeometry.estimateRange(
          const NormalizedBox(0.3, 0.5, 0.7, 1.0),
          ObjectClass.car,
          vfov,
        ),
        isNull,
      );
      expect(
        CameraGeometry.estimateRange(
          const NormalizedBox(0.3, 0.0, 0.7, 0.5),
          ObjectClass.car,
          vfov,
        ),
        isNull,
      );
      expect(
        CameraGeometry.estimateRange(
          const NormalizedBox(0.3, 0.5, 0.7, 0.52),
          ObjectClass.car,
          vfov,
        ),
        isNull,
      );
      expect(
        CameraGeometry.estimateRange(
          const NormalizedBox(0.3, 0.3, 0.7, 0.6),
          ObjectClass.animal,
          vfov,
        ),
        isNull,
      );
    });
  });

  group('parseDetectionOutputs', () {
    const labels = ['person', 'bicycle', 'car', '???', 'bus'];
    final boxes = OutputTensor(
      [1, 3, 4],
      Float32List.fromList([
        // ymin, xmin, ymax, xmax
        0.1, 0.2, 0.5, 0.6,
        0.0, 0.0, 1.2, 1.0,
        0.3, 0.3, 0.4, 0.4,
      ]),
    );
    final classes = OutputTensor([1, 3], Float32List.fromList([2, 0, 4]));
    final scores = OutputTensor([1, 3], Float32List.fromList([0.9, 0.6, 0.3]));
    final count = OutputTensor([1], Float32List.fromList([2]));

    test('çıktı sırasından bağımsız çözülür, adet sınırına uyar', () {
      for (final order in [
        [boxes, classes, scores, count],
        [scores, boxes, count, classes],
        [count, scores, classes, boxes],
      ]) {
        final d = parseDetectionOutputs(order, labels);
        expect(d.length, 2);
        expect(d[0].label, 'car');
        expect(d[0].score, closeTo(0.9, 1e-6));
        expect(d[0].box.left, closeTo(0.2, 1e-6));
        expect(d[0].box.top, closeTo(0.1, 1e-6));
        expect(d[0].box.right, closeTo(0.6, 1e-6));
        expect(d[0].box.bottom, closeTo(0.5, 1e-6));
        // Görüntü dışına taşan kutu kırpılır.
        expect(d[1].label, 'person');
        expect(d[1].box.bottom, 1);
      }
    });

    test('hiç algılama yoksa boş liste', () {
      final zero = OutputTensor([1, 3], Float32List(3));
      final d = parseDetectionOutputs([
        boxes,
        zero,
        zero,
        OutputTensor([1], Float32List(1)),
      ], labels);
      expect(d, isEmpty);
    });

    test('tanınmayan çıktı düzeni hata verir', () {
      expect(
        () => parseDetectionOutputs([
          OutputTensor([1, 100, 90], Float32List(9000)),
        ], labels),
        throwsFormatException,
      );
    });
  });

  group('yuv420ToRgb', () {
    // 4×2 görüntü: sol yarı açık (Y=200), sağ yarı koyu (Y=40), renksiz.
    YuvPlane yPlane() => YuvPlane(
      bytes: Uint8List.fromList([200, 200, 40, 40, 200, 200, 40, 40]),
      rowStride: 4,
      pixelStride: 1,
    );
    // Yarı yarıya iç içe (pixelStride 2) renk düzlemi.
    YuvPlane chroma() => YuvPlane(
      bytes: Uint8List.fromList([128, 0, 128, 0]),
      rowStride: 4,
      pixelStride: 2,
    );

    Uint8List run(int rotation, int w, int h) => yuv420ToRgb(
      y: yPlane(),
      u: chroma(),
      v: chroma(),
      width: 4,
      height: 2,
      rotation: rotation,
      outWidth: w,
      outHeight: h,
    );

    test('gri tonlar korunur', () {
      final rgb = run(0, 4, 2);
      expect(rgb.sublist(0, 3), [200, 200, 200]);
      expect(rgb.sublist(9, 12), [40, 40, 40]);
    });

    test('90° dönüş: sensörün solu dik görüntünün üstüne gelir', () {
      final rgb = run(90, 2, 4);
      // Üst satır açık, alt satır koyu.
      expect(rgb[0], 200);
      expect(rgb[(3 * 2) * 3], 40);
    });

    test('270° dönüş: sensörün solu dik görüntünün altına gelir', () {
      final rgb = run(270, 2, 4);
      expect(rgb[0], 40);
      expect(rgb[(3 * 2) * 3], 200);
    });

    test('180° dönüş', () {
      final rgb = run(180, 4, 2);
      expect(rgb[0], 40);
      expect(rgb[9], 200);
    });
  });

  group('CameraSensorProvider', () {
    test('başlatılmadan kamera açılmaz, çerçeve üretilmez', () {
      final src = FakeCameraSource();
      final p = _provider(src);
      src.emit([_det('car', 0.9)]);
      expect(p.poll(1), isEmpty);
      expect(src.starts, 0);
    });

    test('nesne yoksa boş ölçümlü çerçeve yollar ("hedef yok")', () async {
      final src = FakeCameraSource();
      final p = _provider(src);
      await p.start();
      expect(p.poll(0.1), isEmpty, reason: 'kare gelmedi: veri yok');
      src.emit(const []);
      final f = p.poll(0.2).single;
      expect(f.sensorType, SensorType.camera);
      expect(f.source, DataSource.phone);
      expect(f.isSynthetic, isFalse);
      expect(f.measurements, isEmpty);
      expect(p.poll(0.3), isEmpty);
      await p.stop();
    });

    test('eşik altı ve ilgisiz algılamalar atılır; mesafe tahmindir', () async {
      final src = FakeCameraSource();
      final p = _provider(src);
      await p.start();
      src.emit([
        _det('car', 0.8, cx: 0.3),
        _det('car', 0.4),
        _det('chair', 0.95),
        _det('person', 0.7, top: 0.5, bottom: 1.0),
      ]);
      final f = p.poll(1.0).single;
      // Zaman damgası çıkarım gecikmesi kadar geridedir.
      expect(f.timestamp, lessThanOrEqualTo(1.0 - 0.05 + 1e-9));
      final m = f.measurements.cast<CameraDetection>();
      expect(m.map((d) => d.objectClass), [
        ObjectClass.car,
        ObjectClass.pedestrian,
      ]);
      expect(m[0].azimuth, greaterThan(0));
      expect(m[0].estimatedRange, isNotNull);
      expect(m[0].rawLabel, 'car');
      // Alt kenardan kesilmiş kutu: mesafe tahmini yapılmaz.
      expect(m[1].estimatedRange, isNull);
      expect(p.live.measurements.length, 2);
      await p.stop();
      expect(src.stops, 1);
    });

    test('izin reddedilirse çerçeve üretmez, hata vermez', () async {
      final src = FakeCameraSource(access: CameraAccess.denied);
      final p = _provider(src);
      await p.start();
      expect(p.live.access, CameraAccess.denied);
      expect(p.poll(1), isEmpty);
      final caps = await p.capabilities();
      expect(caps.single.available, isFalse);
      await p.stop();
    });
  });

  group('Oturumda kamera', () {
    ProviderContainer container(
      FakeCameraSource cam,
      FakePhoneSensorSource phone, {
      required OperatingMode mode,
      bool enabled = true,
    }) {
      final c = ProviderContainer(
        overrides: [
          appServicesProvider.overrideWithValue(
            AppServices.memory(
              settings: AppSettings(
                onboardingDone: true,
                operatingMode: mode,
                cameraEnabled: enabled,
              ),
              phoneSensors: phone,
              camera: cam,
            ),
          ),
        ],
      );
      addTearDown(c.dispose);
      final sub = c.listen(sessionProvider, (_, _) {});
      addTearDown(sub.close);
      return c;
    }

    test('varsayılan olarak kapalıdır: kamera hiç açılmaz', () async {
      final cam = FakeCameraSource();
      final c = container(
        cam,
        FakePhoneSensorSource(),
        mode: OperatingMode.phoneSensors,
        enabled: false,
      );
      expect(const AppSettings().cameraEnabled, isFalse);
      final ctrl = c.read(sessionProvider.notifier);
      await ctrl.start();
      ctrl.advance(0.1);
      ctrl.pause();
      expect(cam.starts, 0);
      expect(c.read(sessionProvider).camera, isNull);
    });

    test('tam simülasyonda kamera kullanılmaz', () async {
      final cam = FakeCameraSource();
      final c = container(
        cam,
        FakePhoneSensorSource(),
        mode: OperatingMode.fullSimulation,
      );
      final ctrl = c.read(sessionProvider.notifier);
      await ctrl.start();
      ctrl.pause();
      expect(cam.starts, 0);
    });

    test(
      'telefon modu: algılama takibe girer, mesafe tahmin olarak kalır',
      () async {
        final cam = FakeCameraSource();
        final phone = FakePhoneSensorSource();
        final c = container(cam, phone, mode: OperatingMode.phoneSensors);
        final ctrl = c.read(sessionProvider.notifier);
        expect(cam.starts, 0, reason: 'izin oturum başlamadan istenmez');
        await ctrl.start();
        expect(cam.starts, 1);

        for (var i = 0; i < 40; i++) {
          phone.accel.add((x: 0.0, y: 0.0, z: 9.81));
          phone.gyro.add((x: 0.0, y: 0.0, z: 0.0));
          if (i % 10 == 0) {
            phone.gps.add(
              const PhoneGpsFix(latitude: 41, longitude: 29, speed: 0),
            );
          }
          if (i.isEven) cam.emit([_det('car', 0.9)]);
          ctrl.advance(0.1);
        }
        final s = c.read(sessionProvider);
        final out = s.output!;
        expect(
          out.sensorStatus[CameraSensorProvider.cameraId]!.state,
          SensorConnectionState.active,
        );
        final tracks = out.tracks.where((t) => t.confirmed).toList();
        expect(tracks, isNotEmpty);
        for (final t in tracks) {
          expect(t.rangeIsEstimate, isTrue);
          expect(t.synthetic, isFalse);
          // Kamera aracın arkasına bakıyor varsayılır.
          expect(t.position.x, lessThan(0));
        }
        // Tahmini mesafeye dayanan risk "orta"yı aşamaz.
        for (final a in out.risk.assessments) {
          expect(a.level, isNot(RiskLevel.high));
          expect(a.level, isNot(RiskLevel.critical));
          expect(a.synthetic, isFalse);
        }
        expect(s.camera!.measurements.single.objectClass, ObjectClass.car);

        ctrl.pause();
        expect(
          cam.stops,
          greaterThan(0),
          reason: 'duraklatınca kamera kapanır',
        );
      },
    );

    test('hibrit: kamera algılamaları sanal takiplere karışmaz', () async {
      Future<List<String>> run(OperatingMode mode, bool feed) async {
        final cam = FakeCameraSource();
        final c = container(cam, FakePhoneSensorSource(), mode: mode);
        final ctrl = c.read(sessionProvider.notifier);
        await ctrl.start();
        final log = <String>[];
        for (var i = 0; i < 100; i++) {
          if (feed) cam.emit([_det('truck', 0.95), _det('person', 0.9)]);
          ctrl.advance(0.05);
          final o = c.read(sessionProvider).output!;
          log.add(
            '${o.tracks.length} ${o.confirmedTrackCount} '
            '${o.risk.overall.name}',
          );
          expect(
            o.tracks.every((t) => !t.rangeIsEstimate || t.synthetic),
            isTrue,
          );
        }
        if (feed) {
          final s = c.read(sessionProvider);
          expect(
            s.output!.sensorStatus[CameraSensorProvider.cameraId]!.state,
            SensorConnectionState.active,
          );
          expect(s.camera!.measurements.length, 2);
        }
        ctrl.pause();
        return log;
      }

      final sim = await run(OperatingMode.fullSimulation, false);
      final hybrid = await run(OperatingMode.hybrid, true);
      expect(hybrid, sim);
    });
  });

  testWidgets('kamera ekranı: mod uyarısı, açma, izin reddi', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1600);
    addTearDown(tester.view.reset);
    final cam = FakeCameraSource(access: CameraAccess.denied);
    final services = AppServices.memory(
      settings: const AppSettings(onboardingDone: true),
      phoneSensors: FakePhoneSensorSource(),
      camera: cam,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appServicesProvider.overrideWithValue(services)],
        child: const GTechApp(initialLocation: '/more/camera'),
      ),
    );
    await tester.pumpAndSettle();
    // Gizlilik notu her zaman görünür.
    expect(find.textContaining('Kaydedilmez'), findsOneWidget);
    // Tam simülasyonda kamera kullanılmaz.
    expect(find.byKey(const ValueKey('camera_enable')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('camera_choose_mode')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mode_phoneSensors')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('camera_enable')));
    await tester.pumpAndSettle();
    expect(cam.starts, 0);
    expect(find.textContaining('oturumu başlatın'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('camera_start')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(cam.starts, 1);
    expect(find.textContaining('Kamera izni verilmedi'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('camera_start')));
    await tester.pumpAndSettle();
  });
}

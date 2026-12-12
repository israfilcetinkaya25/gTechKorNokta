import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/app/app.dart';
import 'package:gtech_mobile/app/providers.dart';
import 'package:gtech_mobile/app/session_controller.dart';
import 'package:gtech_mobile/core/math/vec2.dart';
import 'package:gtech_mobile/domain/algorithms/sensor_layout.dart';
import 'package:gtech_mobile/domain/algorithms/vehicle_defaults.dart';
import 'package:gtech_mobile/domain/models/app_models.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/sensor.dart';
import 'package:gtech_mobile/domain/models/vehicle.dart';
import 'package:gtech_mobile/presentation/layout/sensor_layout_screen.dart';

VehicleProfile _car() => VehicleDefaults.builtInProfiles().firstWhere(
  (p) => p.id == VehicleDefaults.defaultProfileId,
);

void main() {
  group('SensorLayout', () {
    test('şablon: tür, konum ve tutarlı menzil', () {
      for (final type in SensorLayout.addableTypes) {
        final s = SensorLayout.template(
          type,
          id: 'x',
          name: 'X',
          x: -1,
          y: 0.5,
          yaw: math.pi,
        );
        expect(s.type, type);
        expect(s.isPerception, isTrue);
        expect((s.pose.x, s.pose.y, s.pose.yaw), (-1, 0.5, math.pi));
        expect(s.fov, greaterThan(0));
        expect(s.maxRange, greaterThan(s.minRange));
        expect(s.maxRange, lessThanOrEqualTo(SensorLayout.maxRangeLimit(type)));
        expect(SensorLayout.validate([s], _car().geometry), isEmpty);
      }
    });

    test('konum gövde + montaj payı içine sınırlanır', () {
      final g = _car().geometry;
      final p = SensorLayout.clampToVehicle(const Vec2(100, -100), g);
      expect(p.x, closeTo(g.frontX + SensorLayout.mountMargin, 1e-9));
      expect(p.y, closeTo(-g.halfWidth - SensorLayout.mountMargin, 1e-9));
      const inside = Vec2(1, 0.2);
      expect(SensorLayout.clampToVehicle(inside, g).x, 1);
      expect(SensorLayout.clampToVehicle(inside, g).y, 0.2);
    });

    test('doğrulama: hazır yerleşimler geçerli, hatalar kodla bildirilir', () {
      for (final p in VehicleDefaults.builtInProfiles()) {
        expect(
          SensorLayout.validate(p.sensors, p.geometry),
          isEmpty,
          reason: p.id,
        );
      }
      final g = _car().geometry;
      SensorConfiguration s(String id) =>
          SensorLayout.template(SensorType.radar, id: id, name: id, x: 0, y: 0);
      final errors = SensorLayout.validate([
        s('a'),
        s('a'),
        s('out').copyWith(pose: const SensorPose(x: 50, y: 0)),
        s('fov').copyWith(fov: 0),
        s('range').copyWith(maxRange: 0.1),
        s('high').copyWith(pose: const SensorPose(x: 0, y: 0, z: 9)),
        s('nan').copyWith(fov: double.nan),
        s('noname').copyWith(name: ' '),
      ], g);
      expect(
        errors,
        containsAll([
          'duplicateId:a',
          'outsideVehicle:out',
          'fovOutOfRange:fov',
          'rangeOutOfRange:range',
          'heightOutOfRange:high',
          'invalidNumber:nan',
          'emptyName:noname',
        ]),
      );
      expect(errors, hasLength(7));
    });

    test('bölge kapsaması: sensör yokken 0, her yönü gören sensörle 1', () {
      final car = _car();
      final base = SensorLayout.zoneCoverage(car);
      expect(base, isNotEmpty);
      for (final c in base) {
        expect(c.samples, greaterThan(0), reason: c.zone.id);
        expect(c.ratio, inInclusiveRange(0, 1));
      }
      // Hazır yerleşim kör nokta bölgelerinin çoğunu görür.
      for (final c in base.where((c) => c.zone.kind == ZoneKind.blindSpot)) {
        expect(c.ratio, greaterThan(0.5), reason: c.zone.id);
      }

      final none = SensorLayout.zoneCoverage(car.copyWith(sensors: const []));
      expect(none.every((c) => c.covered == 0), isTrue);

      final disabled = SensorLayout.zoneCoverage(
        car.copyWith(
          sensors: [for (final s in car.sensors) s.copyWith(enabled: false)],
        ),
      );
      expect(disabled.every((c) => c.covered == 0), isTrue);

      final all = SensorLayout.zoneCoverage(
        car.copyWith(
          sensors: [
            SensorLayout.template(
              SensorType.lidar,
              id: 'top',
              name: 'Top',
              x: 1,
              y: 0,
            ).copyWith(fov: 2 * math.pi, minRange: 0, maxRange: 100),
          ],
        ),
      );
      expect(all.every((c) => c.ratio == 1), isTrue);
    });

    test('treyler bölgeleri araç çerçevesinde değerlendirilir', () {
      final p = VehicleDefaults.builtInProfiles().firstWhere(
        (p) => p.geometry.trailer != null,
      );
      final trailerZones = SensorLayout.zoneCoverage(
        p,
      ).where((c) => c.zone.attachedToTrailer).toList();
      expect(trailerZones, isNotEmpty);
      for (final c in trailerZones) {
        expect(c.samples, greaterThan(0));
      }
      // Treylerin arkasına, geriye bakan sensör arka bölgeyi kapsar.
      final t = p.geometry.trailer!;
      final rearX = t.hitchX - (t.length - t.frontOverhang);
      final withRear = p.copyWith(
        sensors: [
          SensorLayout.template(
            SensorType.radar,
            id: 'tr',
            name: 'TR',
            x: rearX,
            y: 0,
            yaw: math.pi,
          ).copyWith(fov: math.pi, minRange: 0),
        ],
      );
      final rear = SensorLayout.zoneCoverage(
        withRear,
      ).firstWhere((c) => c.zone.id == 'trailer_rear');
      expect(rear.ratio, greaterThan(0.9));
    });
  });

  testWidgets('yerleşim düzenleyicisi: kopyala, ekle, taşı, kaydet, sıfırla', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 3200);
    addTearDown(tester.view.reset);
    final services = AppServices.memory(
      settings: const AppSettings(onboardingDone: true),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appServicesProvider.overrideWithValue(services)],
        child: const GTechApp(initialLocation: '/more/layout'),
      ),
    );
    await tester.pumpAndSettle();
    final c = ProviderScope.containerOf(tester.element(find.byType(GTechApp)));

    // Hazır profil düzenlenemez; kopya oluşturulur ve etkin olur.
    expect(find.byKey(const ValueKey('layout_builtin')), findsOneWidget);
    expect(find.byKey(const ValueKey('layout_save')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('layout_copy')));
    await tester.pumpAndSettle();
    final copy = c.read(activeProfileProvider);
    expect(copy.builtIn, isFalse);
    expect(copy.sensors.length, _car().sensors.length);
    expect(find.byKey(const ValueKey('layout_builtin')), findsNothing);
    expect(
      find.text('Yerleşim araç ölçülerinden otomatik türetiliyor'),
      findsOneWidget,
    );

    // Sensör ekle.
    await tester.tap(find.byKey(const ValueKey('layout_add')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PopupMenuItem<SensorType>, 'Radar'));
    await tester.pumpAndSettle();
    const newId = 'user_radar_1';
    expect(find.byKey(const ValueKey('layout_sensor_$newId')), findsOneWidget);
    expect(find.text('Kaydedilmemiş değişiklik var'), findsOneWidget);
    expect(find.byKey(const ValueKey('layout_editor_$newId')), findsOneWidget);
    // Henüz kaydedilmedi.
    expect(
      c.read(activeProfileProvider).sensors.any((s) => s.id == newId),
      isFalse,
    );

    // Çizimde sürükle: yukarı = ileri (+X).
    final g = copy.geometry;
    final before = tester
        .widget<Text>(find.byKey(const ValueKey('layout_value_x')))
        .data;
    // Yeni sensör aracın arkasında, ortadadır; tam üzerinden tutulur.
    final canvas = find.byKey(const ValueKey('layout_canvas'));
    final transform = LayoutTransform.fit(copy, tester.getSize(canvas));
    await tester.dragFrom(
      tester.getTopLeft(canvas) + transform.toScreen(Vec2(g.rearX, 0)),
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    final after = tester
        .widget<Text>(find.byKey(const ValueKey('layout_value_x')))
        .data;
    expect(after, isNot(before));

    await tester.tap(find.byKey(const ValueKey('layout_save')));
    await tester.pumpAndSettle();
    final saved = c.read(activeProfileProvider);
    expect(saved.autoSensors, isFalse);
    final added = saved.sensors.firstWhere((s) => s.id == newId);
    expect(added.type, SensorType.radar);
    expect(added.pose.x, greaterThan(g.rearX + 0.1));
    expect(added.pose.y, closeTo(0, 1e-9));
    expect(added.pose.x, lessThanOrEqualTo(g.frontX + 0.5));
    expect(find.text('Yerleşim elle düzenlendi'), findsOneWidget);
    // Kalıcı depoya yazıldı ve çalışan oturum yeni yerleşimi kullanıyor.
    final stored = (await services.profiles.getAll()).single;
    expect(stored.sensors.any((s) => s.id == newId), isTrue);
    expect(
      c.read(sessionProvider).profile.sensors.any((s) => s.id == newId),
      isTrue,
    );

    // Sil ve kaydet.
    await tester.tap(find.byKey(const ValueKey('layout_delete')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('layout_sensor_$newId')), findsNothing);
    expect(find.text('Düzenlemek için bir sensör seçin.'), findsOneWidget);

    // Otomatik yerleşime dön.
    await tester.tap(find.byKey(const ValueKey('layout_reset')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sıfırla').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('layout_save')));
    await tester.pumpAndSettle();
    final reset = c.read(activeProfileProvider);
    expect(reset.autoSensors, isTrue);
    expect(reset.sensors.map((s) => s.id), _car().sensors.map((s) => s.id));
  });

  testWidgets('geçersiz yerleşim kaydedilmez', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 3200);
    addTearDown(tester.view.reset);
    final car = _car();
    final custom = car.copyWith(id: 'user_1', name: 'Benim', builtIn: false);
    final services = AppServices.memory(
      settings: const AppSettings(
        onboardingDone: true,
        activeProfileId: 'user_1',
      ),
    );
    await services.profiles.save(custom);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appServicesProvider.overrideWithValue(services)],
        child: const GTechApp(initialLocation: '/more/layout'),
      ),
    );
    await tester.pumpAndSettle();
    final c = ProviderScope.containerOf(tester.element(find.byType(GTechApp)));
    await c.read(customProfilesProvider.notifier).save(custom);
    await tester.pumpAndSettle();
    final first = custom.sensors.firstWhere((s) => s.isPerception);
    await tester.tap(find.byKey(ValueKey('layout_sensor_${first.id}')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('layout_name')), ' ');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('layout_save')));
    await tester.pumpAndSettle();
    expect(find.text('Adı boş olan sensör var'), findsOneWidget);
    expect(
      c
          .read(activeProfileProvider)
          .sensors
          .firstWhere((s) => s.id == first.id)
          .name,
      first.name,
    );
  });

  test('LayoutTransform: +X yukarı, +Y sol', () {
    final t = LayoutTransform.fit(_car(), const Size(400, 300));
    final o = t.toScreen(Vec2.zero);
    expect(t.toScreen(const Vec2(1, 0)).dy, lessThan(o.dy));
    expect(t.toScreen(const Vec2(0, 1)).dx, lessThan(o.dx));
  });
}

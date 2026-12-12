import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/app/app.dart';
import 'package:gtech_mobile/app/providers.dart';
import 'package:gtech_mobile/domain/algorithms/mounting_guide.dart';
import 'package:gtech_mobile/domain/algorithms/vehicle_defaults.dart';
import 'package:gtech_mobile/domain/models/app_models.dart';
import 'package:gtech_mobile/domain/models/enums.dart';

void main() {
  test('bakış yönü sekiz dilime ayrılır', () {
    double d(double deg) => deg * math.pi / 180;
    expect(MountingGuide.facingOf(0), FacingDirection.forward);
    expect(MountingGuide.facingOf(d(20)), FacingDirection.forward);
    expect(MountingGuide.facingOf(d(45)), FacingDirection.forwardLeft);
    expect(MountingGuide.facingOf(d(90)), FacingDirection.left);
    expect(MountingGuide.facingOf(d(105)), FacingDirection.left);
    expect(MountingGuide.facingOf(d(150)), FacingDirection.rearLeft);
    expect(MountingGuide.facingOf(d(180)), FacingDirection.rear);
    expect(MountingGuide.facingOf(d(-180)), FacingDirection.rear);
    expect(MountingGuide.facingOf(d(-150)), FacingDirection.rearRight);
    expect(MountingGuide.facingOf(d(-90)), FacingDirection.right);
    expect(MountingGuide.facingOf(d(-45)), FacingDirection.forwardRight);
    expect(MountingGuide.facingOf(d(-10)), FacingDirection.forward);
    expect(MountingGuide.facingOf(d(350)), FacingDirection.forward);
  });

  test('her hazır profil için tutarlı montaj önerisi üretilir', () {
    for (final p in VehicleDefaults.builtInProfiles()) {
      final g = p.geometry;
      final items = MountingGuide.recommendations(p);
      expect(items, isNotEmpty, reason: p.id);
      expect(items.map((r) => r.sensor.id), [
        for (final s in VehicleDefaults.sensors(p.type, g))
          if (s.isPerception) s.id,
      ], reason: p.id);
      for (final r in items) {
        final s = r.sensor;
        // Ön ve arka uca uzaklıkların toplamı araç boyudur.
        expect(
          r.fromRearEnd + r.fromFrontEnd,
          closeTo(g.frontX - g.rearX, 1e-9),
          reason: '${p.id}/${s.id}',
        );
        expect(r.fromCenterline, s.pose.y);
        expect(r.outsideBody, greaterThanOrEqualTo(0));
        expect(
          r.outsideBody,
          closeTo(math.max(0, s.pose.y.abs() - g.halfWidth), 1e-9),
        );
        expect(r.facing, MountingGuide.facingOf(s.pose.yaw));
        for (final c in r.zones) {
          expect(c.ratio, greaterThanOrEqualTo(MountingGuide.minZoneRatio));
        }
      }
      // Her kör nokta bölgesini en az bir önerilen sensör görür.
      final seen = {
        for (final r in items)
          for (final c in r.zones) c.zone.id,
      };
      for (final z in p.zones.where((z) => z.kind == ZoneKind.blindSpot)) {
        expect(seen, contains(z.id), reason: '${p.id}/${z.id}');
      }
      expect(MountingGuide.sensorTypes(p), isNotEmpty);
      expect(MountingGuide.recommendedCoverage(p), isNotEmpty);
    }
  });

  test('öneri profilin elle düzenlenmiş yerleşiminden bağımsızdır', () {
    final car = VehicleDefaults.builtInProfiles().first;
    final edited = car.copyWith(sensors: const [], autoSensors: false);
    expect(
      MountingGuide.recommendations(edited).map((r) => r.sensor.id),
      MountingGuide.recommendations(car).map((r) => r.sensor.id),
    );
  });

  testWidgets('montaj rehberi ekranı: uyarı, öneriler, düzenleyiciye geçiş', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 9000);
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
        child: const GTechApp(initialLocation: '/more/mounting'),
      ),
    );
    await tester.pumpAndSettle();
    final car = VehicleDefaults.builtInProfiles().firstWhere(
      (p) => p.id == VehicleDefaults.defaultProfileId,
    );
    expect(find.text('Teknik montaj rehberi'), findsOneWidget);
    expect(find.text('ÖRNEK'), findsOneWidget);
    expect(find.byKey(const ValueKey('mount_disclaimer')), findsOneWidget);
    expect(
      find.textContaining('doğrulanmış montaj talimatı değildir'),
      findsOneWidget,
    );
    for (final r in MountingGuide.recommendations(car)) {
      expect(
        find.byKey(ValueKey('mount_sensor_${r.sensor.id}')),
        findsOneWidget,
      );
    }
    expect(find.byKey(const ValueKey('mount_coverage')), findsOneWidget);
    expect(find.byKey(const ValueKey('mount_phone')), findsOneWidget);
    expect(find.byKey(const ValueKey('mount_safety')), findsOneWidget);
    expect(
      find.textContaining('fren, gaz veya direksiyona müdahale etmez'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('mount_open_editor')));
    await tester.pumpAndSettle();
    expect(find.text('Sensör yerleşimi'), findsOneWidget);
    expect(find.byKey(const ValueKey('layout_builtin')), findsOneWidget);
  });
}

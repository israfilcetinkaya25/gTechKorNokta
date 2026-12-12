import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/app/app.dart';
import 'package:gtech_mobile/app/providers.dart';
import 'package:gtech_mobile/app/session_controller.dart';
import 'package:gtech_mobile/domain/models/app_models.dart';
import 'package:gtech_mobile/domain/models/enums.dart';

Future<ProviderContainer> _pump(WidgetTester tester, String location) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(420, 4000);
  addTearDown(tester.view.reset);
  final services = AppServices.memory(
    settings: const AppSettings(onboardingDone: true),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appServicesProvider.overrideWithValue(services)],
      child: GTechApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(GTechApp)));
}

/// Varsayılan senaryoyu (sağ kör noktada motosiklet) tehlike uyarısı
/// çıkana kadar ilerletir.
void _advanceUntilHazard(ProviderContainer c) {
  final ctrl = c.read(sessionProvider.notifier);
  for (var i = 0; i < 400; i++) {
    ctrl.advance(0.05);
    if (c.read(sessionProvider).output!.risk.overall.isHazard) return;
  }
  fail('senaryo tehlike üretmedi');
}

void main() {
  test('hat çıktısı füzyon sayaçlarını taşır', () {
    final c = ProviderContainer(
      overrides: [
        appServicesProvider.overrideWithValue(
          AppServices.memory(settings: const AppSettings(onboardingDone: true)),
        ),
      ],
    );
    addTearDown(c.dispose);
    final sub = c.listen(sessionProvider, (_, _) {});
    addTearDown(sub.close);
    final ctrl = c.read(sessionProvider.notifier);
    for (var i = 0; i < 60; i++) {
      ctrl.advance(0.05);
    }
    final f = c.read(sessionProvider).output!.fusion;
    expect(f.framesProcessed, greaterThan(0));
    expect(f.detections, greaterThan(0));
    expect(
      f.detectionsBySensor.values.fold<int>(0, (a, b) => a + b),
      f.detections,
    );
    expect(f.framesDroppedUnknownSensor, 0);
    // Anlık kopya değiştirilemez.
    expect(() => f.detectionsBySensor['x'] = 1, throwsUnsupportedError);
  });

  testWidgets('füzyon ekranı: oturum yokken not, sonra sayaçlar', (
    tester,
  ) async {
    final c = await _pump(tester, '/more/fusion');
    expect(find.text('Sensör füzyonu analizi'), findsOneWidget);
    expect(find.byKey(const ValueKey('analysis_empty')), findsOneWidget);

    _advanceUntilHazard(c);
    await tester.pump();
    expect(find.byKey(const ValueKey('analysis_empty')), findsNothing);
    expect(find.text('SENTETİK'), findsWidgets);
    expect(find.text('İşlenen sensör çerçevesi'), findsOneWidget);
    expect(find.text('Araç hareket kestirimi'), findsOneWidget);
    final f = c.read(sessionProvider).output!.fusion;
    expect(find.text('${f.framesProcessed}'), findsWidgets);
    // Her sensör kendi satırında listelenir.
    final sensors = c.read(sessionProvider).profile.sensors;
    expect(find.text(sensors.first.name), findsOneWidget);
  });

  testWidgets('takip ekranı: takip kartı ve ayrıntı', (tester) async {
    final c = await _pump(tester, '/more/tracking');
    expect(find.byKey(const ValueKey('analysis_empty')), findsOneWidget);
    _advanceUntilHazard(c);
    await tester.pump();
    final tracks = c.read(sessionProvider).output!.tracks;
    final confirmed = tracks.firstWhere((t) => t.confirmed);
    final card = find.byKey(ValueKey('track_${confirmed.trackId}'));
    expect(card, findsOneWidget);
    expect(find.text('Doğrulandı'), findsWidgets);
    expect(find.text('Konum (x ileri, y sol)'), findsWidgets);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.text('Katkı veren sensörler'), findsWidgets);
  });

  testWidgets('risk ekranı: taraflar, nedenler ve deneysel etiketi', (
    tester,
  ) async {
    final c = await _pump(tester, '/more/risk');
    _advanceUntilHazard(c);
    await tester.pump();
    final risk = c.read(sessionProvider).output!.risk;
    expect(risk.levelFor(ZoneSide.right).isHazard, isTrue);
    expect(find.text('DENEYSEL'), findsOneWidget);
    expect(find.text('Taraflara göre'), findsOneWidget);
    for (final s in ['Sol', 'Sağ', 'Ön', 'Arka']) {
      expect(find.text(s), findsOneWidget);
    }
    expect(find.text('Şu anki mesafe (gövdeler arası)'), findsWidgets);
    expect(
      find.textContaining('saha verisiyle doğrulanmamıştır'),
      findsOneWidget,
    );
  });
}

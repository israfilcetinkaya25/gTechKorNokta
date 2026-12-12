import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/app/app.dart';
import 'package:gtech_mobile/app/providers.dart';
import 'package:gtech_mobile/app/session_controller.dart';
import 'package:gtech_mobile/domain/models/app_models.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/infrastructure/alerts/alert_output.dart';
import 'package:gtech_mobile/infrastructure/memory/memory_repositories.dart';
import 'package:gtech_mobile/infrastructure/simulation/scenario_library.dart';
import 'package:gtech_mobile/presentation/radar/radar_view.dart';

AppServices _services({
  bool onboardingDone = true,
  String locale = 'tr',
  SilentAlertOutput? output,
}) => AppServices.memory(
  settings: AppSettings(onboardingDone: onboardingDone, localeCode: locale),
  alertOutput: output,
);

Future<void> _pumpApp(
  WidgetTester tester,
  AppServices services, {
  String location = '/dashboard',
  Size size = const Size(390, 800),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appServicesProvider.overrideWithValue(services)],
      child: GTechApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('SessionController', () {
    test('senaryoyu çalıştırır, uyarı üretir ve kaydeder', () async {
      final output = SilentAlertOutput();
      final services = _services(output: output);
      final container = ProviderContainer(
        overrides: [appServicesProvider.overrideWithValue(services)],
      );
      addTearDown(container.dispose);
      final sub = container.listen(sessionProvider, (_, _) {});
      addTearDown(sub.close);
      final ctrl = container.read(sessionProvider.notifier);

      expect(container.read(sessionProvider).status, SessionStatus.idle);
      expect(
        container.read(sessionProvider).scenario.id,
        ScenarioLibrary.defaultScenarioId,
      );

      var maxLevel = RiskLevel.none;
      for (var i = 0; i < 2000; i++) {
        ctrl.advance(0.05);
        final s = container.read(sessionProvider);
        final level = s.output!.risk.overall;
        if (level.priority > maxLevel.priority) maxLevel = level;
        if (s.status == SessionStatus.finished) break;
      }
      await Future<void>.delayed(Duration.zero);

      final s = container.read(sessionProvider);
      expect(s.status, SessionStatus.finished);
      expect(maxLevel.isHazard, isTrue);
      expect(s.alertCount, greaterThan(0));
      final saved = services.alerts as MemoryAlertRepository;
      expect(saved.items.length, s.alertCount);
      expect(saved.items.every((e) => e.synthetic), isTrue);
      expect(saved.items.any((e) => e.side == ZoneSide.right), isTrue);
      expect(output.emitted, isNotEmpty);
    });

    test(
      'senaryo değişince oturum sıfırlanır ve profil senaryoya uyar',
      () async {
        final container = ProviderContainer(
          overrides: [appServicesProvider.overrideWithValue(_services())],
        );
        addTearDown(container.dispose);
        final sub = container.listen(sessionProvider, (_, _) {});
        addTearDown(sub.close);
        final ctrl = container.read(sessionProvider.notifier);
        ctrl.advance(1);
        expect(container.read(sessionProvider).time, greaterThan(0.5));

        await ctrl.loadScenario(ScenarioLibrary.byId('truck_cyclist')!);
        final s = container.read(sessionProvider);
        expect(s.time, 0);
        expect(s.output, isNull);
        expect(s.profile.type, VehicleType.truck);
      },
    );

    test('etkin profil değişince oturum profili de değişir', () {
      final container = ProviderContainer(
        overrides: [appServicesProvider.overrideWithValue(_services())],
      );
      addTearDown(container.dispose);
      final sub = container.listen(sessionProvider, (_, _) {});
      addTearDown(sub.close);
      expect(container.read(sessionProvider).profile.type, VehicleType.car);
      final bus = container
          .read(allProfilesProvider)
          .firstWhere((p) => p.type == VehicleType.bus);
      container
          .read(settingsProvider.notifier)
          .change((x) => x.copyWith(activeProfileId: bus.id));
      expect(container.read(sessionProvider).profile.id, bus.id);
      // Yeni profille çalışmaya devam eder.
      container.read(sessionProvider.notifier).advance(0.5);
      expect(container.read(sessionProvider).output, isNotNull);
    });

    test('sahne düzenleme: nesne ekle, taşı, senaryo olarak kaydet', () async {
      final container = ProviderContainer(
        overrides: [appServicesProvider.overrideWithValue(_services())],
      );
      addTearDown(container.dispose);
      final sub = container.listen(sessionProvider, (_, _) {});
      addTearDown(sub.close);
      final ctrl = container.read(sessionProvider.notifier);
      final before = ctrl.sceneObjects.length;
      final id = ctrl.addObject(ObjectClass.pedestrian);
      expect(ctrl.sceneObjects.length, before + 1);
      final saved = await ctrl.saveSceneAsScenario('Deneme');
      expect(saved.builtIn, isFalse);
      expect(saved.objects.any((o) => o.id == id), isTrue);
      expect(container.read(customScenariosProvider).single.name, 'Deneme');
    });
  });

  group('Arayüz', () {
    testWidgets('ilk kurulum akışı ana panele götürür', (tester) async {
      final services = _services(onboardingDone: false);
      await _pumpApp(tester, services, location: '/');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text("G-TECH'e hoş geldiniz"), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('İleri'));
        await tester.pumpAndSettle();
      }
      // Güvenlik uyarısı kabul edilmeden devam edilemez.
      await tester.tap(find.text('Başla'));
      await tester.pumpAndSettle();
      expect(find.text('Güvenlik uyarısı'), findsOneWidget);
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Başla'));
      await tester.pumpAndSettle();
      expect(find.text('Risk seviyesi'), findsOneWidget);
      expect((await services.settings.load()).onboardingDone, isTrue);
    });

    testWidgets('alt gezinme ile ekranlar arasında geçilir', (tester) async {
      await _pumpApp(tester, _services());
      expect(find.text('Risk seviyesi'), findsOneWidget);
      expect(find.text('SENTETİK'), findsWidgets);

      await tester.tap(find.text('Radar'));
      await tester.pumpAndSettle();
      expect(find.text('Canlı radar'), findsOneWidget);
      expect(find.byType(RadarView), findsOneWidget);

      await tester.tap(find.text('Simülasyon'));
      await tester.pumpAndSettle();
      expect(find.text('Simülasyon laboratuvarı'), findsOneWidget);

      await tester.tap(find.text('Araçlar'));
      await tester.pumpAndSettle();
      expect(find.text('Araç profilleri'), findsOneWidget);
      expect(find.text('Etkin profil'), findsOneWidget);

      await tester.tap(find.text('Diğer'));
      await tester.pumpAndSettle();
      expect(find.text('Sensör yönetim merkezi'), findsOneWidget);
    });

    testWidgets('simülasyon başlatılıp duraklatılır', (tester) async {
      await _pumpApp(tester, _services(), location: '/simulation');
      await tester.tap(find.text('Başlat'));
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Duraklat'), findsOneWidget);
      await tester.tap(find.text('Duraklat'));
      await tester.pump();
      expect(find.text('Devam et'), findsOneWidget);
      // Tek adım, senaryo zamanını ilerletir ve radar çizimi hata vermez.
      await tester.tap(find.text('Adım at'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('profil seçmek etkin profili değiştirir', (tester) async {
      final services = _services();
      await _pumpApp(tester, services, location: '/vehicles');
      final bus = find.byKey(const ValueKey('profile_builtin_bus'));
      await tester.scrollUntilVisible(bus, 200);
      await tester.tap(bus);
      await tester.pumpAndSettle();
      final saved = await services.settings.load();
      expect(saved.activeProfileId, 'builtin_bus');
    });

    testWidgets('İngilizce dil ve geniş ekran düzeni', (tester) async {
      await _pumpApp(
        tester,
        _services(locale: 'en'),
        size: const Size(1100, 700),
      );
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Risk level'), findsOneWidget);
    });

    testWidgets('ayarlar: tema ve sensör merkezi açılır', (tester) async {
      final services = _services();
      await _pumpApp(tester, services, location: '/more/settings');
      await tester.tap(find.text('Koyu'));
      await tester.pumpAndSettle();
      expect((await services.settings.load()).themeMode, 'dark');
      expect(
        Theme.of(tester.element(find.text('Koyu'))).brightness,
        Brightness.dark,
      );
    });
  });
}

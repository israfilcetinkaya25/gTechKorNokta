import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gtech_mobile/app/app.dart';
import 'package:gtech_mobile/app/providers.dart';
import 'package:gtech_mobile/app/session_controller.dart';
import 'package:gtech_mobile/app/test_center_controller.dart';
import 'package:gtech_mobile/domain/algorithms/session_export.dart';
import 'package:gtech_mobile/domain/algorithms/test_statistics.dart';
import 'package:gtech_mobile/domain/algorithms/vehicle_defaults.dart';
import 'package:gtech_mobile/domain/models/app_models.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/risk.dart';
import 'package:gtech_mobile/infrastructure/export/export_service.dart';
import 'package:gtech_mobile/infrastructure/memory/memory_repositories.dart';
import 'package:gtech_mobile/infrastructure/simulation/scenario_library.dart';

TestResult _result(
  String scenario, {
  String profile = 'car',
  int minute = 0,
  bool? passed = true,
  Map<String, dynamic> metrics = const {},
}) => TestResult(
  id: '$scenario-$profile-$minute',
  time: DateTime(2026, 1, 1, 12, minute),
  scenarioId: scenario,
  profileId: profile,
  vehicleType: VehicleType.car,
  mode: OperatingMode.fullSimulation,
  passed: passed,
  metrics: metrics,
);

AlertEvent _alert(String id, RiskLevel level, {required bool synthetic}) =>
    AlertEvent(
      id: id,
      wallTime: DateTime(2026),
      sessionTime: 1,
      level: level,
      side: ZoneSide.right,
      reason: RiskReason.inBlindSpot,
      objectClass: ObjectClass.car,
      channels: const {AlertChannelType.visual},
      synthetic: synthetic,
    );

/// Koşucuyu çağıranın yalıtkanında çalıştırır (widget testlerinde gerçek
/// yalıtkan beklenemez). Ölçümler gerçek koşucudan gelir.
final _inline = scenarioExecutorProvider.overrideWithValue(
  (s, p, c) async => runScenarioNow(s, p, c),
);

(ProviderContainer, AppServices) _container({ScenarioExecutor? executor}) {
  final services = AppServices.memory(
    settings: const AppSettings(onboardingDone: true),
  );
  final c = ProviderContainer(
    overrides: [
      appServicesProvider.overrideWithValue(services),
      executor == null
          ? _inline
          : scenarioExecutorProvider.overrideWithValue(executor),
    ],
  );
  addTearDown(c.dispose);
  final sub = c.listen(testCenterProvider, (_, _) {});
  addTearDown(sub.close);
  return (c, services);
}

void main() {
  group('TestStatistics', () {
    test('sonuç yokken bütün ölçütler null', () {
      final s = TestStatistics.summarize(const []);
      expect(s.totalRuns, 0);
      expect(s.precision, isNull);
      expect(s.recall, isNull);
      expect(s.meanPositionMae, isNull);
      expect(s.meanAlertDelay, isNull);
    });

    test('yinelenen koşular toplamı şişirmez; en yeni koşu sayılır', () {
      final s = TestStatistics.summarize([
        _result(
          'a',
          minute: 1,
          passed: false,
          metrics: const {
            'truePositives': 1,
            'falsePositives': 9,
            'falseNegatives': 9,
            'positionMae': 5.0,
          },
        ),
        _result(
          'a',
          minute: 2,
          metrics: const {
            'truePositives': 8,
            'falsePositives': 2,
            'falseNegatives': 0,
            'positionMae': 0.2,
            'alertDelay': 0.4,
          },
        ),
        _result(
          'b',
          minute: 3,
          passed: null,
          metrics: const {
            'truePositives': 2,
            'falsePositives': 0,
            'falseNegatives': 2,
            'positionMae': 0.4,
            'alertDelay': null,
          },
        ),
        // Aynı senaryo, başka araç: ayrı durumdur.
        _result('a', profile: 'truck', minute: 4, passed: false),
      ]);
      expect(s.totalRuns, 4);
      expect(s.latest.map((r) => r.id), ['a-truck-4', 'b-car-3', 'a-car-2']);
      expect((s.passed, s.failed, s.noExpectation), (1, 1, 1));
      expect(s.truePositives, 10);
      expect(s.falsePositives, 2);
      expect(s.falseNegatives, 2);
      expect(s.precision, closeTo(10 / 12, 1e-9));
      expect(s.recall, closeTo(10 / 12, 1e-9));
      // Ölçülmeyen değerler ortalamaya 0 olarak girmez.
      expect(s.meanPositionMae, closeTo(0.3, 1e-9));
      expect(s.meanAlertDelay, closeTo(0.4, 1e-9));
      expect(s.meanFalseAlarmRate, isNull);
    });

    test('gerçek ve sentetik uyarılar ayrı sayılır', () {
      final c = TestStatistics.countAlerts([
        _alert('1', RiskLevel.critical, synthetic: true),
        _alert('2', RiskLevel.critical, synthetic: true),
        _alert('3', RiskLevel.medium, synthetic: false),
      ]);
      expect(c.synthetic, {RiskLevel.critical: 2});
      expect(c.real, {RiskLevel.medium: 1});
      expect((c.realTotal, c.syntheticTotal), (1, 2));
      expect(c.levels, [RiskLevel.critical, RiskLevel.medium]);
    });

    test('oturumlar veri türüne göre ayrılır', () {
      SimulationSession s(String id, bool synthetic, double d) =>
          SimulationSession(
            id: id,
            startedAt: DateTime(2026),
            mode: synthetic
                ? OperatingMode.fullSimulation
                : OperatingMode.phoneSensors,
            profileId: 'car',
            synthetic: synthetic,
            duration: d,
          );
      final c = TestStatistics.countSessions([
        s('1', true, 10),
        s('2', true, 5),
        s('3', false, 60),
      ]);
      expect((c.synthetic, c.real), (2, 1));
      expect((c.syntheticDuration, c.realDuration), (15, 60));
    });
  });

  group('TestCenterController', () {
    test('senaryoyu koşar, sonucu saklar ve günlüğe yazar', () async {
      final (c, services) = _container();
      final ctrl = c.read(testCenterProvider.notifier);
      final scenario = ScenarioLibrary.byId(ScenarioLibrary.defaultScenarioId)!;
      expect(await ctrl.run([scenario]), 1);

      final results = await services.sessions.getTestResults();
      final r = results.single;
      expect(r.scenarioId, scenario.id);
      expect(r.synthetic, isTrue);
      expect(r.mode, OperatingMode.fullSimulation);
      expect(r.passed, isTrue);
      expect(r.metric('precision'), greaterThan(0.5));
      expect(r.metric('recall'), greaterThan(0.5));
      expect(r.metrics['scenarioName'], scenario.name);
      // Saklanan sonuç JSON'a çevrilip geri okunabilir.
      final back = TestResult.fromJson(
        jsonDecode(jsonEncode(r.toJson())) as Map<String, dynamic>,
      );
      expect(back.metric('recall'), r.metric('recall'));

      final state = c.read(testCenterProvider);
      expect(state.running, isFalse);
      expect((state.done, state.total), (1, 1));
      expect(state.errors, isEmpty);
      final logs = await services.logs.recent();
      expect(logs.single.tag, 'test');
      expect(logs.single.message, contains('done=1/1'));
      expect(await c.read(testResultsProvider.future), hasLength(1));
    });

    test('etkin profil seçilince senaryo o araçla koşulur', () async {
      final (c, services) = _container();
      final ctrl = c.read(testCenterProvider.notifier);
      final truck = VehicleDefaults.builtInProfiles().firstWhere(
        (p) => p.type == VehicleType.truck,
      );
      c
          .read(settingsProvider.notifier)
          .change((s) => s.copyWith(activeProfileId: truck.id));
      final scenario = ScenarioLibrary.byId(ScenarioLibrary.defaultScenarioId)!;
      expect(ctrl.profileFor(scenario).id, isNot(truck.id));
      ctrl.setUseActiveProfile(true);
      expect(ctrl.profileFor(scenario).id, truck.id);
      await ctrl.run([scenario]);
      final r = (await services.sessions.getTestResults()).single;
      expect(r.profileId, truck.id);
      expect(r.vehicleType, VehicleType.truck);
    });

    test(
      'koşulamayan senaryo hata olarak bildirilir, sonuç uydurulmaz',
      () async {
        final (c, services) = _container(
          executor: (s, p, r) async => throw StateError('bozuk'),
        );
        final ctrl = c.read(testCenterProvider.notifier);
        final scenario = ScenarioLibrary.all().first;
        expect(await ctrl.run([scenario]), 0);
        expect(await services.sessions.getTestResults(), isEmpty);
        expect(
          c.read(testCenterProvider).errors[scenario.id],
          contains('bozuk'),
        );
        final logs = await services.logs.recent();
        expect(logs.any((e) => e.level == 'error'), isTrue);
      },
    );

    test('durdurma isteği o anki senaryodan sonra koşuyu keser', () async {
      late TestCenterController ctrl;
      var calls = 0;
      final (c, services) = _container(
        executor: (s, p, r) async {
          calls++;
          ctrl.cancel();
          return runScenarioNow(s, p, r);
        },
      );
      ctrl = c.read(testCenterProvider.notifier);
      final n = await ctrl.run(ScenarioLibrary.all().take(3).toList());
      expect(n, 1);
      expect(calls, 1);
      expect(await services.sessions.getTestResults(), hasLength(1));
      expect(c.read(testCenterProvider).running, isFalse);
      expect(c.read(testCenterProvider).cancelRequested, isFalse);
    });

    test(
      'ayrı yalıtkandaki koşu, aynı girdiyle aynı ölçümleri verir',
      () async {
        final scenario = ScenarioLibrary.all().first;
        final profile = VehicleDefaults.builtInProfiles().firstWhere(
          (p) =>
              p.id ==
              (scenario.vehicleProfileId ?? VehicleDefaults.defaultProfileId),
        );
        final a = await runScenarioInIsolate(
          scenario,
          profile,
          const RiskConfig(),
        );
        final b = runScenarioNow(scenario, profile, const RiskConfig());
        a.remove('computeMicros');
        b.remove('computeMicros');
        expect(jsonEncode(a), jsonEncode(b));
      },
    );
  });

  test('test sonucu CSV ve JSON dışa aktarma', () {
    final results = [
      _result(
        'a',
        passed: false,
        metrics: const {
          'truePositives': 3,
          'precision': 0.75,
          'alertDelay': null,
          'failureReasons': ['expectedHazardNotRaised'],
          'computeMicros': 12000,
        },
      ),
    ];
    final csv = SessionExport.testResultsCsv(results);
    final lines = csv.trim().split('\n');
    expect(lines, hasLength(2));
    final header = lines[0].replaceFirst('﻿', '').split(',');
    final row = lines[1].split(',');
    expect(row.length, header.length);
    String cell(String name) => row[header.indexOf(name)];
    expect(cell('data'), 'synthetic');
    expect(cell('passed'), 'false');
    expect(cell('precision'), '0.75');
    expect(cell('failure_reasons'), 'expectedHazardNotRaised');
    expect(cell('compute_ms'), '12');
    // Ölçülmeyen değer boş hücredir, 0 değil.
    expect(cell('alert_delay_s'), '');
    expect(cell('recall'), '');

    final j =
        jsonDecode(
              SessionExport.testResultsJson(
                results,
                exportedAt: DateTime.utc(2026),
                appVersion: 'x',
              ),
            )
            as Map<String, dynamic>;
    expect(j['format'], 'gtech-test-results');
    expect((j['results'] as List).single['scenarioId'], 'a');
  });

  test('oturum başlangıcı ve bitişi olay günlüğüne yazılır', () async {
    final services = AppServices.memory(
      settings: const AppSettings(onboardingDone: true),
    );
    final c = ProviderContainer(
      overrides: [appServicesProvider.overrideWithValue(services)],
    );
    addTearDown(c.dispose);
    final sub = c.listen(sessionProvider, (_, _) {});
    addTearDown(sub.close);
    final ctrl = c.read(sessionProvider.notifier);
    await ctrl.start();
    ctrl.pause();
    for (var i = 0; i < 2000; i++) {
      ctrl.advance(0.05);
      if (c.read(sessionProvider).status == SessionStatus.finished) break;
    }
    expect(c.read(sessionProvider).status, SessionStatus.finished);
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    final messages = (services.logs as MemoryLogRepository).items
        .where((e) => e.tag == 'session')
        .map((e) => e.message)
        .toList();
    expect(messages.first, startsWith('start mode=fullSimulation'));
    expect(messages.last, startsWith('end mode=fullSimulation'));
    expect(messages.last, contains('alerts='));
  });

  testWidgets('test merkezi → istatistik → sistem sağlığı', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 6000);
    addTearDown(tester.view.reset);
    final exporter = MemoryExportService();
    final services = AppServices.memory(
      settings: const AppSettings(onboardingDone: true),
      exporter: exporter,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appServicesProvider.overrideWithValue(services), _inline],
        child: const GTechApp(initialLocation: '/more/tests'),
      ),
    );
    await tester.pumpAndSettle();
    final scenarios = ScenarioLibrary.all();
    final first = scenarios.first;
    expect(find.text('Test ve doğrulama merkezi'), findsOneWidget);
    expect(find.text('SENTETİK'), findsWidgets);
    expect(find.text('Henüz koşulmadı'), findsNWidgets(scenarios.length));

    await tester.tap(find.byKey(ValueKey('test_run_${first.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Henüz koşulmadı'), findsNWidgets(scenarios.length - 1));
    final saved = services.sessions as MemorySessionRepository;
    expect(saved.results.single.scenarioId, first.id);
    expect(find.textContaining('Kesinlik'), findsOneWidget);

    // Ayrıntılar: ölçütler gerçek koşudan gelir.
    await tester.tap(find.text(first.name));
    await tester.pumpAndSettle();
    expect(find.text('Doğru / yanlış / kaçan'), findsOneWidget);
    final m = saved.results.single.metrics;
    expect(
      find.text(
        '${m['truePositives']} / ${m['falsePositives']} / '
        '${m['falseNegatives']}',
      ),
      findsOneWidget,
    );

    // CSV dışa aktarma.
    await tester.tap(find.byKey(const ValueKey('tests_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sonuçları CSV dışa aktar'));
    await tester.pumpAndSettle();
    expect(exporter.files.keys.single, endsWith('.csv'));
    expect(exporter.files.values.single, contains(first.id));

    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));

    router.go('/more/statistics');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('stat_tests')), findsOneWidget);
    expect(find.byKey(const ValueKey('stat_no_tests')), findsNothing);
    expect(find.byKey(const ValueKey('stat_real_note')), findsOneWidget);
    expect(find.text('Uyarı kaydı yok.'), findsOneWidget);

    router.go('/more/health');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('health_db')), findsOneWidget);
    expect(find.text('Çalışıyor'), findsOneWidget);
    expect(find.byKey(const ValueKey('health_records')), findsOneWidget);
    expect(find.textContaining('batch done=1/1'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('health_clear_logs')));
    await tester.pumpAndSettle();
    expect(find.text('Günlük kaydı yok.'), findsOneWidget);
  });

  testWidgets('istatistik: test yokken ölçüt gösterilmez', (tester) async {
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
        child: const GTechApp(initialLocation: '/more/statistics'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('stat_no_tests')), findsOneWidget);
    expect(find.byKey(const ValueKey('stat_tests')), findsNothing);
    expect(find.text('Kesinlik'), findsNothing);
    expect(find.byKey(const ValueKey('stat_real_note')), findsOneWidget);
  });
}

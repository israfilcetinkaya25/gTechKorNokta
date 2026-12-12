import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/algorithms/vehicle_defaults.dart';
import '../domain/models/app_models.dart';
import '../domain/models/enums.dart';
import '../domain/models/risk.dart';
import '../domain/models/scenario.dart';
import '../domain/models/vehicle.dart';
import '../infrastructure/simulation/scenario_runner.dart';
import 'providers.dart';

/// Bir senaryoyu arayüzsüz çalıştırıp ölçümlerini (JSON) döndüren işlev.
typedef ScenarioExecutor =
    Future<Map<String, dynamic>> Function(
      SimulationScenario scenario,
      VehicleProfile profile,
      RiskConfig riskConfig,
    );

/// Senaryoyu ayrı bir yalıtkanda çalıştırır; arayüz donmaz.
Future<Map<String, dynamic>> runScenarioInIsolate(
  SimulationScenario scenario,
  VehicleProfile profile,
  RiskConfig riskConfig,
) => Isolate.run(() => runScenarioNow(scenario, profile, riskConfig));

/// Senaryoyu çağıranın yalıtkanında çalıştırır (testler için).
Map<String, dynamic> runScenarioNow(
  SimulationScenario scenario,
  VehicleProfile profile,
  RiskConfig riskConfig,
) => ScenarioRunner(riskConfig: riskConfig).run(scenario, profile).toJson();

final scenarioExecutorProvider = Provider<ScenarioExecutor>(
  (ref) => runScenarioInIsolate,
);

/// Test merkezinin anlık durumu.
class TestCenterState {
  const TestCenterState({
    this.running = false,
    this.done = 0,
    this.total = 0,
    this.currentScenarioId,
    this.useActiveProfile = false,
    this.errors = const {},
    this.cancelRequested = false,
  });

  final bool running;
  final int done;
  final int total;
  final String? currentScenarioId;

  /// true: bütün senaryolar etkin araç profiliyle koşulur.
  /// false: her senaryo kendi tanımlı aracıyla koşulur.
  final bool useActiveProfile;

  /// Koşulamayan senaryolar: senaryo kimliği → hata metni.
  final Map<String, String> errors;
  final bool cancelRequested;

  TestCenterState copyWith({
    bool? running,
    int? done,
    int? total,
    String? Function()? currentScenarioId,
    bool? useActiveProfile,
    Map<String, String>? errors,
    bool? cancelRequested,
  }) => TestCenterState(
    running: running ?? this.running,
    done: done ?? this.done,
    total: total ?? this.total,
    currentScenarioId: currentScenarioId == null
        ? this.currentScenarioId
        : currentScenarioId(),
    useActiveProfile: useActiveProfile ?? this.useActiveProfile,
    errors: errors ?? this.errors,
    cancelRequested: cancelRequested ?? this.cancelRequested,
  );
}

/// Senaryoları arayüzsüz koşar ve sonuçları saklar.
///
/// Ölçütler yalnızca simülasyonun referans (gerçek durum) verisinden
/// hesaplanır; sonuçlar SENTETİK olarak işaretlenir. Koşular, ayarlardaki
/// güncel (deneysel) risk eşikleriyle yapılır.
class TestCenterController extends Notifier<TestCenterState> {
  @override
  TestCenterState build() => const TestCenterState();

  void setUseActiveProfile(bool value) {
    if (state.running) return;
    state = state.copyWith(useActiveProfile: value);
  }

  /// Senaryonun koşulacağı araç profili.
  VehicleProfile profileFor(SimulationScenario scenario) {
    final active = ref.read(activeProfileProvider);
    if (state.useActiveProfile) return active;
    final all = ref.read(allProfilesProvider);
    final wanted =
        scenario.vehicleProfileId ?? VehicleDefaults.defaultProfileId;
    for (final p in all) {
      if (p.id == wanted) return p;
    }
    return active;
  }

  /// Çalışan koşunun, o anki senaryo bittikten sonra durmasını ister.
  void cancel() {
    if (state.running) state = state.copyWith(cancelRequested: true);
  }

  /// Verilen senaryoları sırayla koşar. Zaten koşu varsa hiçbir şey yapmaz.
  /// Tamamlanan koşu sayısını döndürür.
  Future<int> run(List<SimulationScenario> scenarios) async {
    if (state.running || scenarios.isEmpty) return 0;
    final services = ref.read(appServicesProvider);
    final execute = ref.read(scenarioExecutorProvider);
    final riskConfig = ref.read(settingsProvider).riskConfig;
    final errors = <String, String>{...state.errors};
    state = state.copyWith(
      running: true,
      done: 0,
      total: scenarios.length,
      cancelRequested: false,
    );
    var completed = 0;
    var failed = 0;
    for (final scenario in scenarios) {
      if (!ref.mounted || state.cancelRequested) break;
      state = state.copyWith(currentScenarioId: () => scenario.id);
      final profile = profileFor(scenario);
      try {
        final metrics = await execute(scenario, profile, riskConfig);
        final now = DateTime.now();
        final result = TestResult(
          id: 't${now.microsecondsSinceEpoch}_${scenario.id}',
          time: now,
          scenarioId: scenario.id,
          profileId: profile.id,
          vehicleType: profile.type,
          mode: OperatingMode.fullSimulation,
          passed: metrics['passed'] as bool?,
          metrics: {
            ...metrics,
            'scenarioName': scenario.name,
            'profileName': profile.name,
          },
        );
        await services.sessions.saveTestResult(result);
        errors.remove(scenario.id);
        completed++;
        if (result.passed == false) failed++;
      } catch (e) {
        errors[scenario.id] = '$e';
        services.log(
          'test',
          'run_error scenario=${scenario.id} error=$e',
          level: 'error',
        );
      }
      if (!ref.mounted) return completed;
      state = state.copyWith(done: state.done + 1, errors: {...errors});
      ref.read(testResultsRevisionProvider.notifier).bump();
    }
    if (!ref.mounted) return completed;
    services.log(
      'test',
      'batch done=$completed/${scenarios.length} failed=$failed '
          'errors=${errors.length}'
          '${state.cancelRequested ? ' cancelled' : ''}',
      level: failed > 0 || errors.isNotEmpty ? 'warning' : 'info',
    );
    state = state.copyWith(
      running: false,
      currentScenarioId: () => null,
      cancelRequested: false,
    );
    return completed;
  }

  /// Saklanan bütün test sonuçlarını siler.
  Future<void> clearResults() async {
    if (state.running) return;
    await ref.read(appServicesProvider).sessions.clearTestResults();
    state = state.copyWith(errors: const {}, done: 0, total: 0);
    ref.read(testResultsRevisionProvider.notifier).bump();
  }
}

final testCenterProvider =
    NotifierProvider<TestCenterController, TestCenterState>(
      TestCenterController.new,
    );

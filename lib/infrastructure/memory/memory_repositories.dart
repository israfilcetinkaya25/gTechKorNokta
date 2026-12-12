import '../../domain/models/app_models.dart';
import '../../domain/models/measurements.dart';
import '../../domain/models/risk.dart';
import '../../domain/models/scenario.dart';
import '../../domain/models/vehicle.dart';
import '../../domain/repositories/repositories.dart';

/// Bellek içi depolar. Testlerde ve veri tabanı açılamadığında (uygulama
/// kalıcı kayıt olmadan çalışmaya devam eder) kullanılır.
class MemoryVehicleProfileRepository implements VehicleProfileRepository {
  final Map<String, VehicleProfile> _items = {};

  @override
  Future<List<VehicleProfile>> getAll() async => _items.values.toList();

  @override
  Future<void> save(VehicleProfile profile) async =>
      _items[profile.id] = profile;

  @override
  Future<void> delete(String id) async => _items.remove(id);
}

class MemorySettingsRepository implements SettingsRepository {
  MemorySettingsRepository([this._settings = const AppSettings()]);

  AppSettings _settings;
  CalibrationProfile _calibration = const CalibrationProfile();

  @override
  Future<AppSettings> load() async => _settings;

  @override
  Future<void> save(AppSettings settings) async => _settings = settings;

  @override
  Future<CalibrationProfile> loadCalibration() async => _calibration;

  @override
  Future<void> saveCalibration(CalibrationProfile calibration) async =>
      _calibration = calibration;
}

class MemoryScenarioRepository implements ScenarioRepository {
  final Map<String, SimulationScenario> _items = {};

  @override
  Future<List<SimulationScenario>> getAll() async => _items.values.toList();

  @override
  Future<void> save(SimulationScenario scenario) async =>
      _items[scenario.id] = scenario;

  @override
  Future<void> delete(String id) async => _items.remove(id);
}

class MemoryAlertRepository implements AlertRepository {
  final List<AlertEvent> items = [];

  @override
  Future<void> add(AlertEvent event) async => items.add(event);

  @override
  Future<List<AlertEvent>> query({
    int limit = 200,
    bool? synthetic,
    DateTime? since,
    String? sessionId,
  }) async {
    final out = items.reversed.where(
      (e) =>
          (synthetic == null || e.synthetic == synthetic) &&
          (since == null || !e.wallTime.isBefore(since)) &&
          (sessionId == null || e.sessionId == sessionId),
    );
    return out.take(limit).toList();
  }

  @override
  Future<int> count() async => items.length;

  @override
  Future<int> clear({DateTime? before}) async {
    final n = items.length;
    if (before == null) {
      items.clear();
    } else {
      items.removeWhere((e) => e.wallTime.isBefore(before));
    }
    return n - items.length;
  }
}

class MemorySessionRepository implements SessionRepository {
  final Map<String, SimulationSession> sessions = {};
  final Map<String, List<SensorFrame>> frames = {};
  final List<TestResult> results = [];

  @override
  Future<void> saveSession(SimulationSession session) async =>
      sessions[session.id] = session;

  @override
  Future<List<SimulationSession>> getSessions({int limit = 100}) async {
    final list = sessions.values.toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return list.take(limit).toList();
  }

  @override
  Future<void> deleteSession(String id) async {
    sessions.remove(id);
    frames.remove(id);
  }

  @override
  Future<void> addFrames(String sessionId, List<SensorFrame> f) async =>
      frames.putIfAbsent(sessionId, () => []).addAll(f);

  @override
  Future<List<SensorFrame>> getFrames(String sessionId) async =>
      List.of(frames[sessionId] ?? const []);

  @override
  Future<int> frameCount({String? sessionId}) async => sessionId == null
      ? frames.values.fold<int>(0, (a, b) => a + b.length)
      : frames[sessionId]?.length ?? 0;

  @override
  Future<void> saveTestResult(TestResult result) async => results.add(result);

  @override
  Future<List<TestResult>> getTestResults({int limit = 500}) async =>
      results.reversed.take(limit).toList();

  @override
  Future<int> clearTestResults() async {
    final n = results.length;
    results.clear();
    return n;
  }
}

class MemoryLogRepository implements LogRepository {
  final List<LogEntry> items = [];

  @override
  Future<void> add(LogEntry entry) async => items.add(entry);

  @override
  Future<List<LogEntry>> recent({int limit = 200}) async =>
      items.reversed.take(limit).toList();

  @override
  Future<int> clear({DateTime? before}) async {
    final n = items.length;
    if (before == null) {
      items.clear();
    } else {
      items.removeWhere((e) => e.time.isBefore(before));
    }
    return n - items.length;
  }
}

class MemoryStorageMaintenance implements StorageMaintenance {
  MemoryStorageMaintenance(this._alerts, this._sessions, this._logs);

  final MemoryAlertRepository _alerts;
  final MemorySessionRepository _sessions;
  final MemoryLogRepository _logs;

  @override
  Future<int?> databaseSizeBytes() async => null;

  @override
  Future<int> purgeOlderThan(DateTime before) async =>
      await _alerts.clear(before: before) + await _logs.clear(before: before);

  @override
  Future<void> clearHistory() async {
    _alerts.items.clear();
    _logs.items.clear();
    _sessions.sessions.clear();
    _sessions.frames.clear();
    _sessions.results.clear();
  }
}

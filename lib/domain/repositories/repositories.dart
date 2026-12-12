import '../models/app_models.dart';
import '../models/measurements.dart';
import '../models/risk.dart';
import '../models/scenario.dart';
import '../models/vehicle.dart';

/// Araç profillerinin kalıcı deposu. Hazır (builtIn) profiller kodda
/// tanımlıdır; depo yalnızca kullanıcının oluşturduğu profilleri tutar.
abstract interface class VehicleProfileRepository {
  Future<List<VehicleProfile>> getAll();
  Future<void> save(VehicleProfile profile);
  Future<void> delete(String id);
}

abstract interface class SettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
  Future<CalibrationProfile> loadCalibration();
  Future<void> saveCalibration(CalibrationProfile calibration);
}

/// Kullanıcının oluşturduğu senaryolar.
abstract interface class ScenarioRepository {
  Future<List<SimulationScenario>> getAll();
  Future<void> save(SimulationScenario scenario);
  Future<void> delete(String id);
}

abstract interface class AlertRepository {
  Future<void> add(AlertEvent event);

  /// En yeni kayıt başta olacak şekilde uyarı geçmişi.
  Future<List<AlertEvent>> query({
    int limit = 200,
    bool? synthetic,
    DateTime? since,
    String? sessionId,
  });

  Future<int> count();

  /// [before] verilirse yalnızca o tarihten eski kayıtlar silinir.
  Future<int> clear({DateTime? before});
}

abstract interface class SessionRepository {
  Future<void> saveSession(SimulationSession session);
  Future<List<SimulationSession>> getSessions({int limit = 100});
  Future<void> deleteSession(String id);

  /// Sensör çerçevelerini toplu olarak (tek işlemde) yazar.
  Future<void> addFrames(String sessionId, List<SensorFrame> frames);
  Future<List<SensorFrame>> getFrames(String sessionId);
  Future<int> frameCount({String? sessionId});

  Future<void> saveTestResult(TestResult result);
  Future<List<TestResult>> getTestResults({int limit = 500});
  Future<int> clearTestResults();
}

abstract interface class LogRepository {
  Future<void> add(LogEntry entry);
  Future<List<LogEntry>> recent({int limit = 200});
  Future<int> clear({DateTime? before});
}

/// Depolama kullanımı ve saklama süresi yönetimi.
abstract interface class StorageMaintenance {
  /// Veri tabanı dosyasının boyutu (bayt); ölçülemiyorsa null.
  Future<int?> databaseSizeBytes();

  /// [before] tarihinden eski uyarı, oturum, çerçeve ve günlük kayıtlarını
  /// siler; silinen satır sayısını döndürür.
  Future<int> purgeOlderThan(DateTime before);

  /// Kullanıcı verilerinin tamamını siler (ayarlar ve profiller hariç).
  Future<void> clearHistory();
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../domain/algorithms/vehicle_defaults.dart';
import '../domain/models/app_models.dart';
import '../domain/models/risk.dart';
import '../domain/models/scenario.dart';
import '../domain/models/vehicle.dart';
import '../domain/repositories/repositories.dart';
import '../infrastructure/alerts/alert_output.dart';
import '../infrastructure/camera/camera_detection_source.dart';
import '../infrastructure/database/app_database.dart';
import '../infrastructure/export/export_service.dart';
import '../infrastructure/database/sqlite_repositories.dart';
import '../infrastructure/memory/memory_repositories.dart';
import '../infrastructure/sensors/phone_sensor_provider.dart';
import '../infrastructure/simulation/scenario_library.dart';

/// Uygulamanın dış dünyaya bağlı servisleri ve açılışta yüklenen veriler.
/// Bağımlılıklar tek noktadan verilir; testlerde bellek içi sürümlerle
/// değiştirilir.
class AppServices {
  AppServices({
    required this.profiles,
    required this.settings,
    required this.scenarios,
    required this.alerts,
    required this.sessions,
    required this.logs,
    required this.storage,
    required this.alertOutput,
    required this.phoneSensors,
    required this.camera,
    required this.exporter,
    required this.initialSettings,
    required this.initialProfiles,
    required this.initialScenarios,
    this.initialCalibration = const CalibrationProfile(),
    this.databaseError,
  });

  /// Bellek içi servisler (testler ve veri tabanı açılamadığında).
  factory AppServices.memory({
    AppSettings settings = const AppSettings(),
    AlertOutput? alertOutput,
    PhoneSensorSource phoneSensors = const NoPhoneSensorSource(),
    CameraDetectionSource camera = const NoCameraDetectionSource(),
    ExportService? exporter,
    String? databaseError,
  }) {
    final alerts = MemoryAlertRepository();
    final sessions = MemorySessionRepository();
    final logs = MemoryLogRepository();
    return AppServices(
      profiles: MemoryVehicleProfileRepository(),
      settings: MemorySettingsRepository(settings),
      scenarios: MemoryScenarioRepository(),
      alerts: alerts,
      sessions: sessions,
      logs: logs,
      storage: MemoryStorageMaintenance(alerts, sessions, logs),
      alertOutput: alertOutput ?? SilentAlertOutput(),
      phoneSensors: phoneSensors,
      camera: camera,
      exporter: exporter ?? MemoryExportService(),
      initialSettings: settings,
      initialProfiles: const [],
      initialScenarios: const [],
      databaseError: databaseError,
    );
  }

  /// Yerel SQLite veri tabanını açar ve başlangıç verilerini yükler. Veri
  /// tabanı açılamazsa uygulama bellek içi depolarla çalışır ve hata
  /// [databaseError] alanında bildirilir.
  static Future<AppServices> open({
    required AlertOutput alertOutput,
    PhoneSensorSource phoneSensors = const NoPhoneSensorSource(),
    CameraDetectionSource camera = const NoCameraDetectionSource(),
    ExportService? exporter,
    DatabaseFactory? factory,
    String? path,
  }) async {
    try {
      final db = await AppDatabase.open(factory: factory, path: path);
      final settingsRepo = SqliteSettingsRepository(db);
      final profileRepo = SqliteVehicleProfileRepository(db);
      final scenarioRepo = SqliteScenarioRepository(db);
      final storage = SqliteStorageMaintenance(db);
      final settings = await settingsRepo.load();
      if (settings.retentionDays > 0) {
        await storage.purgeOlderThan(
          DateTime.now().subtract(Duration(days: settings.retentionDays)),
        );
      }
      return AppServices(
        profiles: profileRepo,
        settings: settingsRepo,
        scenarios: scenarioRepo,
        alerts: SqliteAlertRepository(db),
        sessions: SqliteSessionRepository(db),
        logs: SqliteLogRepository(db),
        storage: storage,
        alertOutput: alertOutput,
        phoneSensors: phoneSensors,
        camera: camera,
        exporter: exporter ?? MemoryExportService(),
        initialSettings: settings,
        initialProfiles: await profileRepo.getAll(),
        initialScenarios: await scenarioRepo.getAll(),
        initialCalibration: await settingsRepo.loadCalibration(),
      );
    } catch (e) {
      return AppServices.memory(
        alertOutput: alertOutput,
        phoneSensors: phoneSensors,
        camera: camera,
        exporter: exporter,
        databaseError: e.toString(),
      );
    }
  }

  final VehicleProfileRepository profiles;
  final SettingsRepository settings;
  final ScenarioRepository scenarios;
  final AlertRepository alerts;
  final SessionRepository sessions;
  final LogRepository logs;
  final StorageMaintenance storage;
  final AlertOutput alertOutput;

  /// Telefonun fiziksel sensörlerine erişim.
  final PhoneSensorSource phoneSensors;

  /// Telefon kamerası ve cihaz üstü nesne algılama.
  final CameraDetectionSource camera;

  /// CSV / JSON dışa aktarma (dosya + paylaşım).
  final ExportService exporter;

  final AppSettings initialSettings;
  final List<VehicleProfile> initialProfiles;
  final List<SimulationScenario> initialScenarios;
  final CalibrationProfile initialCalibration;

  /// Veri tabanı açılamadıysa hata metni; aksi halde null.
  final String? databaseError;
}

/// Olay günlüğü. Kayıtlar tanılama içindir; dile bağlı olmayan kısa teknik
/// iletiler yazılır (`anahtar=değer`). Günlük yazılamaması uygulamayı
/// etkilemez.
extension AppLogging on AppServices {
  void log(String tag, String message, {String level = 'info'}) {
    logs
        .add(
          LogEntry(
            time: DateTime.now(),
            level: level,
            tag: tag,
            message: message,
          ),
        )
        .then((_) {}, onError: (Object _) {});
  }
}

/// Açılışta `ProviderScope` içinde gerçek servislerle değiştirilir.
final appServicesProvider = Provider<AppServices>(
  (ref) => throw StateError('appServicesProvider override edilmedi'),
);

// ---------------------------------------------------------------- Ayarlar

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(appServicesProvider).initialSettings;

  void change(AppSettings Function(AppSettings s) update) {
    state = update(state);
    ref.read(appServicesProvider).settings.save(state);
  }

  void setRisk(RiskConfig Function(RiskConfig c) update) =>
      change((s) => s.copyWith(riskConfig: update(s.riskConfig)));
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

/// Telefon montajı ve kamera konumu kalibrasyonu.
class CalibrationController extends Notifier<CalibrationProfile> {
  @override
  CalibrationProfile build() =>
      ref.read(appServicesProvider).initialCalibration;

  void set(CalibrationProfile next) {
    state = next;
    ref.read(appServicesProvider).settings.saveCalibration(next);
  }
}

final calibrationProvider =
    NotifierProvider<CalibrationController, CalibrationProfile>(
      CalibrationController.new,
    );

// ---------------------------------------------------------- Araç profilleri

/// Kullanıcının oluşturduğu profiller (hazır profiller kodda tanımlıdır).
class CustomProfilesController extends Notifier<List<VehicleProfile>> {
  @override
  List<VehicleProfile> build() => ref.read(appServicesProvider).initialProfiles;

  Future<void> save(VehicleProfile profile) async {
    final p = profile.copyWith(builtIn: false);
    state = [
      for (final e in state)
        if (e.id != p.id) e,
      p,
    ];
    await ref.read(appServicesProvider).profiles.save(p);
  }

  Future<void> delete(String id) async {
    state = [
      for (final e in state)
        if (e.id != id) e,
    ];
    await ref.read(appServicesProvider).profiles.delete(id);
  }
}

final customProfilesProvider =
    NotifierProvider<CustomProfilesController, List<VehicleProfile>>(
      CustomProfilesController.new,
    );

final builtInProfilesProvider = Provider<List<VehicleProfile>>(
  (ref) => VehicleDefaults.builtInProfiles(),
);

final allProfilesProvider = Provider<List<VehicleProfile>>(
  (ref) => [
    ...ref.watch(builtInProfilesProvider),
    ...ref.watch(customProfilesProvider),
  ],
);

/// Etkin araç profili. Kayıtlı kimlik bulunamazsa varsayılan hazır profil.
final activeProfileProvider = Provider<VehicleProfile>((ref) {
  final all = ref.watch(allProfilesProvider);
  final id =
      ref.watch(settingsProvider.select((s) => s.activeProfileId)) ??
      VehicleDefaults.defaultProfileId;
  return all.firstWhere((p) => p.id == id, orElse: () => all.first);
});

// --------------------------------------------------------------- Senaryolar

class CustomScenariosController extends Notifier<List<SimulationScenario>> {
  @override
  List<SimulationScenario> build() =>
      ref.read(appServicesProvider).initialScenarios;

  Future<void> save(SimulationScenario scenario) async {
    final s = scenario.copyWith(builtIn: false);
    state = [
      for (final e in state)
        if (e.id != s.id) e,
      s,
    ];
    await ref.read(appServicesProvider).scenarios.save(s);
  }

  Future<void> delete(String id) async {
    state = [
      for (final e in state)
        if (e.id != id) e,
    ];
    await ref.read(appServicesProvider).scenarios.delete(id);
  }
}

final customScenariosProvider =
    NotifierProvider<CustomScenariosController, List<SimulationScenario>>(
      CustomScenariosController.new,
    );

final builtInScenariosProvider = Provider<List<SimulationScenario>>(
  (ref) => ScenarioLibrary.all(),
);

// ------------------------------------------------------------ Uyarı geçmişi

/// Uyarı geçmişi değiştiğinde artırılan sayaç; listeler bunu izleyerek
/// yenilenir.
class AlertLogRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final alertLogRevisionProvider = NotifierProvider<AlertLogRevision, int>(
  AlertLogRevision.new,
);

final alertHistoryProvider = FutureProvider.family<List<AlertEvent>, bool?>((
  ref,
  synthetic,
) {
  ref.watch(alertLogRevisionProvider);
  return ref.read(appServicesProvider).alerts.query(synthetic: synthetic);
});

/// Kayıtlı oturumlar (en yeni başta). Oturum eklendiğinde veya silindiğinde
/// [sessionListRevisionProvider] artırılır.
class SessionListRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final sessionListRevisionProvider = NotifierProvider<SessionListRevision, int>(
  SessionListRevision.new,
);

/// Saklanan test sonuçları değiştiğinde artırılır.
class TestResultsRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final testResultsRevisionProvider = NotifierProvider<TestResultsRevision, int>(
  TestResultsRevision.new,
);

/// Saklanan test sonuçları (en yeni başta).
final testResultsProvider = FutureProvider<List<TestResult>>((ref) {
  ref.watch(testResultsRevisionProvider);
  return ref.read(appServicesProvider).sessions.getTestResults(limit: 2000);
});

final sessionListProvider = FutureProvider<List<SimulationSession>>((ref) {
  ref.watch(sessionListRevisionProvider);
  return ref.read(appServicesProvider).sessions.getSessions(limit: 200);
});

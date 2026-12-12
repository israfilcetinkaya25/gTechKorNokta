import 'package:flutter_test/flutter_test.dart';
import 'package:gtech_mobile/domain/algorithms/vehicle_defaults.dart';
import 'package:gtech_mobile/domain/models/app_models.dart';
import 'package:gtech_mobile/domain/models/enums.dart';
import 'package:gtech_mobile/domain/models/measurements.dart';
import 'package:gtech_mobile/domain/models/risk.dart';
import 'package:gtech_mobile/infrastructure/database/app_database.dart';
import 'package:gtech_mobile/infrastructure/database/sqlite_repositories.dart';
import 'package:gtech_mobile/infrastructure/simulation/scenario_library.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

AlertEvent alert(String id, DateTime time, {bool synthetic = true}) =>
    AlertEvent(
      id: id,
      wallTime: time,
      sessionTime: 1,
      level: RiskLevel.high,
      side: ZoneSide.right,
      reason: RiskReason.inBlindSpot,
      synthetic: synthetic,
      channels: const {AlertChannelType.visual},
      sessionId: 's1',
    );

void main() {
  sqfliteFfiInit();
  late Database db;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  test('şema güncel sürümde oluşturulur', () async {
    expect(await db.getVersion(), AppDatabase.schemaVersion);
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    expect(
      tables.map((t) => t['name']),
      containsAll([
        'profiles',
        'settings',
        'scenarios',
        'alerts',
        'logs',
        'sessions',
        'frames',
        'test_results',
      ]),
    );
  });

  test('sürüm 1 veri tabanı veri kaybı olmadan sürüm 2ye yükseltilir', () async {
    final path =
        '${(await databaseFactoryFfi.getDatabasesPath())}/gtech_migration_test.db';
    await databaseFactoryFfi.deleteDatabase(path);
    final v1 = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: path,
      version: 1,
    );
    final profile = VehicleDefaults.builtInProfiles().first.copyWith(
      id: 'mine',
      builtIn: false,
    );
    await SqliteVehicleProfileRepository(v1).save(profile);
    await v1.close();

    final v2 = await AppDatabase.open(factory: databaseFactoryFfi, path: path);
    expect(await v2.getVersion(), 2);
    final profiles = await SqliteVehicleProfileRepository(v2).getAll();
    expect(profiles.single.id, 'mine');
    expect(await SqliteSessionRepository(v2).getSessions(), isEmpty);
    await v2.close();
    await databaseFactoryFfi.deleteDatabase(path);
  });

  test('araç profili kaydedilir, güncellenir ve silinir', () async {
    final repo = SqliteVehicleProfileRepository(db);
    final p = VehicleDefaults.builtInProfiles()[5].copyWith(
      id: 'custom1',
      name: 'Benim kamyonum',
      builtIn: false,
    );
    await repo.save(p);
    await repo.save(p.copyWith(name: 'Yeni ad'));
    final all = await repo.getAll();
    expect(all, hasLength(1));
    expect(all.single.name, 'Yeni ad');
    expect(all.single.sensors.length, p.sensors.length);
    await repo.delete('custom1');
    expect(await repo.getAll(), isEmpty);
  });

  test('ayarlar varsayılanla başlar ve kalıcı olur', () async {
    final repo = SqliteSettingsRepository(db);
    final initial = await repo.load();
    expect(initial.localeCode, 'tr');
    expect(initial.onboardingDone, isFalse);
    await repo.save(
      initial.copyWith(
        themeMode: 'dark',
        onboardingDone: true,
        riskConfig: const RiskConfig(ttcCritical: 1.1),
      ),
    );
    final loaded = await repo.load();
    expect(loaded.themeMode, 'dark');
    expect(loaded.onboardingDone, isTrue);
    expect(loaded.riskConfig.ttcCritical, 1.1);

    final empty = await repo.loadCalibration();
    expect(empty.mountStatus, CalibrationStatus.notCalibrated);
    expect(empty.gyroBias, isNull);
    expect(empty.hasCamera, isFalse);
    await repo.saveCalibration(
      const CalibrationProfile().withMount(
        up: (x: 0, y: 1, z: 0),
        gravity: 9.8,
        gyroBias: (x: 0, y: 0, z: 0.01),
        at: DateTime(2026),
      ),
    );
    final back = await repo.loadCalibration();
    expect(back.gyroBias!.z, 0.01);
    expect(back.mountUp!.y, 1);
    expect(back.mountStatus, CalibrationStatus.estimated);
    expect(back.mountCalibratedAt, DateTime(2026));
    expect(back.mountForward, isNull);
  });

  test('senaryolar kaydedilir ve silinir', () async {
    final repo = SqliteScenarioRepository(db);
    final s = ScenarioLibrary.customTemplate().copyWith(
      id: 'user1',
      name: 'Kendi senaryom',
      builtIn: false,
    );
    await repo.save(s);
    final all = await repo.getAll();
    expect(all.single.name, 'Kendi senaryom');
    expect(all.single.objects.length, s.objects.length);
    await repo.delete('user1');
    expect(await repo.getAll(), isEmpty);
  });

  test('uyarı geçmişi filtrelenir ve temizlenir', () async {
    final repo = SqliteAlertRepository(db);
    final t0 = DateTime(2026, 1, 1, 12);
    await repo.add(alert('a', t0));
    await repo.add(alert('b', t0.add(const Duration(minutes: 1))));
    await repo.add(
      alert('c', t0.add(const Duration(minutes: 2)), synthetic: false),
    );
    expect(await repo.count(), 3);
    final all = await repo.query();
    expect(all.map((e) => e.id), ['c', 'b', 'a']);
    expect((await repo.query(synthetic: false)).single.id, 'c');
    expect((await repo.query(synthetic: true)).length, 2);
    expect(
      (await repo.query(since: t0.add(const Duration(seconds: 90)))).single.id,
      'c',
    );
    expect(await repo.clear(before: t0.add(const Duration(seconds: 30))), 1);
    expect(await repo.clear(), 2);
  });

  test('sensör çerçeveleri toplu yazılır ve sırayla okunur', () async {
    final repo = SqliteSessionRepository(db);
    final session = SimulationSession(
      id: 's1',
      startedAt: DateTime(2026, 1, 1),
      mode: OperatingMode.fullSimulation,
      profileId: 'builtin_car',
      scenarioId: 'left_car',
      recorded: true,
    );
    await repo.saveSession(session);
    final frames = [
      for (var i = 0; i < 300; i++)
        SensorFrame(
          sensorId: 'radar_rl',
          sensorType: SensorType.radar,
          source: DataSource.simulated,
          timestamp: i * 0.066,
          seq: i,
          measurements: [RadarDetection(range: 10.0 + i, azimuth: 0.1)],
        ),
    ];
    await repo.addFrames('s1', frames);
    expect(await repo.frameCount(sessionId: 's1'), 300);
    final loaded = await repo.getFrames('s1');
    expect(loaded.length, 300);
    expect(loaded.first.seq, 0);
    expect(loaded.last.seq, 299);
    expect((loaded[5].measurements.single as RadarDetection).range, 15);
    await repo.saveSession(session.copyWith(frameCount: 300, duration: 19.8));
    expect((await repo.getSessions()).single.frameCount, 300);
    await repo.deleteSession('s1');
    expect(await repo.frameCount(), 0);
    expect(await repo.getSessions(), isEmpty);
  });

  test('test sonuçları saklanır', () async {
    final repo = SqliteSessionRepository(db);
    await repo.saveTestResult(
      TestResult(
        id: 't1',
        time: DateTime(2026, 1, 2),
        scenarioId: 'left_car',
        profileId: 'builtin_car',
        vehicleType: VehicleType.car,
        mode: OperatingMode.fullSimulation,
        passed: true,
        metrics: const {'precision': 0.97, 'recall': null},
      ),
    );
    final r = (await repo.getTestResults()).single;
    expect(r.passed, isTrue);
    expect(r.metric('precision'), 0.97);
    expect(r.metric('recall'), isNull);
    expect(await repo.clearTestResults(), 1);
  });

  test('saklama süresi dolan kayıtlar silinir', () async {
    final sessions = SqliteSessionRepository(db);
    final alerts = SqliteAlertRepository(db);
    final logs = SqliteLogRepository(db);
    final old = DateTime(2025, 1, 1);
    final recent = DateTime(2026, 6, 1);
    for (final (id, time) in [('old', old), ('new', recent)]) {
      await sessions.saveSession(
        SimulationSession(
          id: id,
          startedAt: time,
          mode: OperatingMode.fullSimulation,
          profileId: 'p',
        ),
      );
      await sessions.addFrames(id, const [
        SensorFrame(
          sensorId: 'imu',
          sensorType: SensorType.imu,
          source: DataSource.simulated,
          timestamp: 0,
          seq: 0,
          measurements: [],
        ),
      ]);
      await alerts.add(alert(id, time));
      await logs.add(
        LogEntry(time: time, level: 'info', tag: 'test', message: id),
      );
    }
    final maintenance = SqliteStorageMaintenance(db);
    final removed = await maintenance.purgeOlderThan(DateTime(2026, 1, 1));
    expect(removed, 4);
    expect((await sessions.getSessions()).single.id, 'new');
    expect(await sessions.frameCount(), 1);
    expect((await alerts.query()).single.id, 'new');
    expect((await logs.recent()).single.message, 'new');
    await maintenance.clearHistory();
    expect(await alerts.count(), 0);
  });
}

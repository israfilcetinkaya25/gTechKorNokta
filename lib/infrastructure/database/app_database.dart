import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Yerel SQLite veri tabanı: şema tanımı ve sürüm geçişleri (migration).
///
/// Şema sürümlüdür. Yeni sürüm eklerken [_migrations] listesine bir adım
/// eklenir ve [schemaVersion] artırılır; mevcut adımlar DEĞİŞTİRİLMEZ.
/// Ayrıntılar: docs/DATABASE_SCHEMA.md
abstract final class AppDatabase {
  static const int schemaVersion = 2;
  static const String fileName = 'gtech.db';

  /// Sürüm N → N+1 geçiş adımları. `_migrations[0]` sürüm 1'i oluşturur.
  static final List<List<String>> _migrations = [
    // v1: profiller, ayarlar, senaryolar, uyarı geçmişi, sistem günlüğü.
    [
      '''CREATE TABLE profiles (
        id TEXT PRIMARY KEY,
        json TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )''',
      '''CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )''',
      '''CREATE TABLE scenarios (
        id TEXT PRIMARY KEY,
        json TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )''',
      '''CREATE TABLE alerts (
        id TEXT PRIMARY KEY,
        wall_time INTEGER NOT NULL,
        session_id TEXT,
        synthetic INTEGER NOT NULL,
        level TEXT NOT NULL,
        json TEXT NOT NULL
      )''',
      'CREATE INDEX idx_alerts_time ON alerts(wall_time)',
      '''CREATE TABLE logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        time INTEGER NOT NULL,
        level TEXT NOT NULL,
        tag TEXT NOT NULL,
        message TEXT NOT NULL
      )''',
      'CREATE INDEX idx_logs_time ON logs(time)',
    ],
    // v2: oturumlar, kaydedilen sensör çerçeveleri, test sonuçları.
    [
      '''CREATE TABLE sessions (
        id TEXT PRIMARY KEY,
        started_at INTEGER NOT NULL,
        json TEXT NOT NULL
      )''',
      'CREATE INDEX idx_sessions_time ON sessions(started_at)',
      '''CREATE TABLE frames (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id TEXT NOT NULL,
        t REAL NOT NULL,
        sensor_id TEXT NOT NULL,
        json TEXT NOT NULL
      )''',
      'CREATE INDEX idx_frames_session ON frames(session_id, t)',
      '''CREATE TABLE test_results (
        id TEXT PRIMARY KEY,
        time INTEGER NOT NULL,
        scenario_id TEXT NOT NULL,
        profile_id TEXT NOT NULL,
        json TEXT NOT NULL
      )''',
      'CREATE INDEX idx_test_results_time ON test_results(time)',
    ],
  ];

  static Future<void> _migrate(Database db, int from, int to) async {
    final batch = db.batch();
    for (var v = from; v < to; v++) {
      for (final sql in _migrations[v]) {
        batch.execute(sql);
      }
    }
    await batch.commit(noResult: true);
  }

  /// Veri tabanını açar. Testlerde [factory] ve [path] ile bellek içi veri
  /// tabanı verilebilir; [version] eski şemayı denemek içindir.
  static Future<Database> open({
    DatabaseFactory? factory,
    String? path,
    int version = schemaVersion,
  }) async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await f.getDatabasesPath(), fileName);
    return f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: (db, v) => _migrate(db, 0, v),
        onUpgrade: _migrate,
      ),
    );
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:sqflite/sqflite.dart';

import '../../domain/models/app_models.dart';
import '../../domain/models/measurements.dart';
import '../../domain/models/risk.dart';
import '../../domain/models/scenario.dart';
import '../../domain/models/vehicle.dart';
import '../../domain/repositories/repositories.dart';

Map<String, dynamic> _decode(Object? json) =>
    jsonDecode(json! as String) as Map<String, dynamic>;

int _now() => DateTime.now().millisecondsSinceEpoch;

class SqliteVehicleProfileRepository implements VehicleProfileRepository {
  SqliteVehicleProfileRepository(this._db);

  final Database _db;

  @override
  Future<List<VehicleProfile>> getAll() async {
    final rows = await _db.query('profiles', orderBy: 'updated_at');
    return [for (final r in rows) VehicleProfile.fromJson(_decode(r['json']))];
  }

  @override
  Future<void> save(VehicleProfile profile) => _db.insert('profiles', {
    'id': profile.id,
    'json': jsonEncode(profile.toJson()),
    'updated_at': _now(),
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> delete(String id) =>
      _db.delete('profiles', where: 'id = ?', whereArgs: [id]);
}

class SqliteSettingsRepository implements SettingsRepository {
  SqliteSettingsRepository(this._db);

  final Database _db;

  Future<Map<String, dynamic>?> _get(String key) async {
    final rows = await _db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : _decode(rows.first['value']);
  }

  Future<void> _put(String key, Map<String, dynamic> value) => _db.insert(
    'settings',
    {'key': key, 'value': jsonEncode(value)},
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  @override
  Future<AppSettings> load() async {
    final json = await _get('app');
    return json == null ? const AppSettings() : AppSettings.fromJson(json);
  }

  @override
  Future<void> save(AppSettings settings) => _put('app', settings.toJson());

  @override
  Future<CalibrationProfile> loadCalibration() async {
    final json = await _get('calibration');
    return json == null
        ? const CalibrationProfile()
        : CalibrationProfile.fromJson(json);
  }

  @override
  Future<void> saveCalibration(CalibrationProfile calibration) =>
      _put('calibration', calibration.toJson());
}

class SqliteScenarioRepository implements ScenarioRepository {
  SqliteScenarioRepository(this._db);

  final Database _db;

  @override
  Future<List<SimulationScenario>> getAll() async {
    final rows = await _db.query('scenarios', orderBy: 'updated_at');
    return [
      for (final r in rows) SimulationScenario.fromJson(_decode(r['json'])),
    ];
  }

  @override
  Future<void> save(SimulationScenario scenario) => _db.insert('scenarios', {
    'id': scenario.id,
    'json': jsonEncode(scenario.toJson()),
    'updated_at': _now(),
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> delete(String id) =>
      _db.delete('scenarios', where: 'id = ?', whereArgs: [id]);
}

class SqliteAlertRepository implements AlertRepository {
  SqliteAlertRepository(this._db);

  final Database _db;

  @override
  Future<void> add(AlertEvent event) => _db.insert('alerts', {
    'id': event.id,
    'wall_time': event.wallTime.millisecondsSinceEpoch,
    'session_id': event.sessionId,
    'synthetic': event.synthetic ? 1 : 0,
    'level': event.level.name,
    'json': jsonEncode(event.toJson()),
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<List<AlertEvent>> query({
    int limit = 200,
    bool? synthetic,
    DateTime? since,
    String? sessionId,
  }) async {
    final where = <String>[];
    final args = <Object?>[];
    if (synthetic != null) {
      where.add('synthetic = ?');
      args.add(synthetic ? 1 : 0);
    }
    if (since != null) {
      where.add('wall_time >= ?');
      args.add(since.millisecondsSinceEpoch);
    }
    if (sessionId != null) {
      where.add('session_id = ?');
      args.add(sessionId);
    }
    final rows = await _db.query(
      'alerts',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args,
      orderBy: 'wall_time DESC',
      limit: limit,
    );
    return [for (final r in rows) AlertEvent.fromJson(_decode(r['json']))];
  }

  @override
  Future<int> count() async =>
      Sqflite.firstIntValue(
        await _db.rawQuery('SELECT COUNT(*) FROM alerts'),
      ) ??
      0;

  @override
  Future<int> clear({DateTime? before}) => before == null
      ? _db.delete('alerts')
      : _db.delete(
          'alerts',
          where: 'wall_time < ?',
          whereArgs: [before.millisecondsSinceEpoch],
        );
}

class SqliteSessionRepository implements SessionRepository {
  SqliteSessionRepository(this._db);

  final Database _db;

  @override
  Future<void> saveSession(SimulationSession session) =>
      _db.insert('sessions', {
        'id': session.id,
        'started_at': session.startedAt.millisecondsSinceEpoch,
        'json': jsonEncode(session.toJson()),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<List<SimulationSession>> getSessions({int limit = 100}) async {
    final rows = await _db.query(
      'sessions',
      orderBy: 'started_at DESC',
      limit: limit,
    );
    return [
      for (final r in rows) SimulationSession.fromJson(_decode(r['json'])),
    ];
  }

  @override
  Future<void> deleteSession(String id) async {
    await _db.transaction((txn) async {
      await txn.delete('frames', where: 'session_id = ?', whereArgs: [id]);
      await txn.delete('sessions', where: 'id = ?', whereArgs: [id]);
    });
  }

  @override
  Future<void> addFrames(String sessionId, List<SensorFrame> frames) async {
    if (frames.isEmpty) return;
    // Yüksek frekanslı veriler tek tek değil, tek işlemde toplu yazılır.
    final batch = _db.batch();
    for (final f in frames) {
      batch.insert('frames', {
        'session_id': sessionId,
        't': f.timestamp,
        'sensor_id': f.sensorId,
        'json': jsonEncode(f.toJson()),
      });
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<List<SensorFrame>> getFrames(String sessionId) async {
    final rows = await _db.query(
      'frames',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'id',
    );
    return [for (final r in rows) SensorFrame.fromJson(_decode(r['json']))];
  }

  @override
  Future<int> frameCount({String? sessionId}) async =>
      Sqflite.firstIntValue(
        sessionId == null
            ? await _db.rawQuery('SELECT COUNT(*) FROM frames')
            : await _db.rawQuery(
                'SELECT COUNT(*) FROM frames WHERE session_id = ?',
                [sessionId],
              ),
      ) ??
      0;

  @override
  Future<void> saveTestResult(TestResult result) => _db.insert('test_results', {
    'id': result.id,
    'time': result.time.millisecondsSinceEpoch,
    'scenario_id': result.scenarioId,
    'profile_id': result.profileId,
    'json': jsonEncode(result.toJson()),
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<List<TestResult>> getTestResults({int limit = 500}) async {
    final rows = await _db.query(
      'test_results',
      orderBy: 'time DESC',
      limit: limit,
    );
    return [for (final r in rows) TestResult.fromJson(_decode(r['json']))];
  }

  @override
  Future<int> clearTestResults() => _db.delete('test_results');
}

class SqliteLogRepository implements LogRepository {
  SqliteLogRepository(this._db);

  final Database _db;

  @override
  Future<void> add(LogEntry entry) => _db.insert('logs', {
    'time': entry.time.millisecondsSinceEpoch,
    'level': entry.level,
    'tag': entry.tag,
    'message': entry.message,
  });

  @override
  Future<List<LogEntry>> recent({int limit = 200}) async {
    final rows = await _db.query('logs', orderBy: 'id DESC', limit: limit);
    return [
      for (final r in rows)
        LogEntry(
          time: DateTime.fromMillisecondsSinceEpoch(r['time']! as int),
          level: r['level']! as String,
          tag: r['tag']! as String,
          message: r['message']! as String,
        ),
    ];
  }

  @override
  Future<int> clear({DateTime? before}) => before == null
      ? _db.delete('logs')
      : _db.delete(
          'logs',
          where: 'time < ?',
          whereArgs: [before.millisecondsSinceEpoch],
        );
}

class SqliteStorageMaintenance implements StorageMaintenance {
  SqliteStorageMaintenance(this._db);

  final Database _db;

  @override
  Future<int?> databaseSizeBytes() async {
    try {
      final file = File(_db.path);
      return await file.exists() ? await file.length() : null;
    } on Object {
      return null;
    }
  }

  @override
  Future<int> purgeOlderThan(DateTime before) async {
    final ms = before.millisecondsSinceEpoch;
    var total = 0;
    await _db.transaction((txn) async {
      total += await txn.delete(
        'frames',
        where: 'session_id IN (SELECT id FROM sessions WHERE started_at < ?)',
        whereArgs: [ms],
      );
      total += await txn.delete(
        'sessions',
        where: 'started_at < ?',
        whereArgs: [ms],
      );
      total += await txn.delete(
        'alerts',
        where: 'wall_time < ?',
        whereArgs: [ms],
      );
      total += await txn.delete('logs', where: 'time < ?', whereArgs: [ms]);
    });
    return total;
  }

  @override
  Future<void> clearHistory() async {
    await _db.transaction((txn) async {
      for (final table in [
        'frames',
        'sessions',
        'alerts',
        'logs',
        'test_results',
      ]) {
        await txn.delete(table);
      }
    });
    await _db.execute('VACUUM');
  }
}

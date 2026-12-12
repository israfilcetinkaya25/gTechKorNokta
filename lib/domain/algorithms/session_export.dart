import 'dart:convert';

import '../models/app_models.dart';
import '../models/measurements.dart';
import '../models/risk.dart';

/// Oturum, uyarı ve sensör verisini CSV / JSON metnine çeviren saf
/// işlevler. Dosya yazma ve paylaşma bu katmanın işi değildir.
///
/// Kurallar: birimler SI'dır ve sütun adında belirtilir; bilinmeyen değer
/// boş hücre (CSV) veya null (JSON) olur; her satır verinin gerçek mi
/// sentetik mi olduğunu taşır.
abstract final class SessionExport {
  static const int schemaVersion = 1;

  /// Excel'in UTF-8'i tanıması için bayt sırası işareti.
  static const String _bom = '﻿';

  static String _cell(Object? v) {
    if (v == null) return '';
    final s = v is double ? _num(v) : '$v';
    if (s.contains(',') ||
        s.contains('"') ||
        s.contains('\n') ||
        s.contains('\r')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }

  static String _num(double v) {
    if (!v.isFinite) return '';
    final s = v.toStringAsFixed(4);
    // Sondaki gereksiz sıfırlar atılır; ondalık ayırıcı her zaman noktadır.
    return s.contains('.')
        ? s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
        : s;
  }

  static String _csv(List<String> header, Iterable<List<Object?>> rows) {
    final b = StringBuffer(_bom)..writeln(header.join(','));
    for (final r in rows) {
      b.writeln(r.map(_cell).join(','));
    }
    return b.toString();
  }

  static String _iso(DateTime t) => t.toUtc().toIso8601String();

  /// Uyarı geçmişi (bir oturumun veya bütün geçmişin).
  static String alertsCsv(Iterable<AlertEvent> alerts) => _csv(
    const [
      'alert_id',
      'session_id',
      'wall_time_utc',
      'session_time_s',
      'data',
      'level',
      'side',
      'reason',
      'object_class',
      'track_id',
      'ttc_s',
      'distance_m',
      'channels',
    ],
    [
      for (final a in alerts)
        [
          a.id,
          a.sessionId,
          _iso(a.wallTime),
          a.sessionTime,
          a.synthetic ? 'synthetic' : 'real',
          a.level.name,
          a.side.name,
          a.reason.name,
          a.objectClass.name,
          a.trackId,
          a.ttc,
          a.distance,
          (a.channels.map((c) => c.name).toList()..sort()).join(' '),
        ],
    ],
  );

  /// Oturum özetleri.
  static String sessionsCsv(Iterable<SimulationSession> sessions) => _csv(
    const [
      'session_id',
      'started_utc',
      'ended_utc',
      'mode',
      'data',
      'profile_id',
      'scenario_id',
      'seed',
      'duration_s',
      'frame_count',
      'alert_count',
      'max_level',
      'recorded',
    ],
    [
      for (final s in sessions)
        [
          s.id,
          _iso(s.startedAt),
          s.endedAt == null ? null : _iso(s.endedAt!),
          s.mode.name,
          s.synthetic ? 'synthetic' : 'real_or_mixed',
          s.profileId,
          s.scenarioId,
          s.seed,
          s.duration,
          s.frameCount,
          s.alertCount,
          s.maxLevel.name,
          s.recorded,
        ],
    ],
  );

  /// Sensör çerçeveleri: ölçüm başına bir satır. Ölçümü olmayan ("hedef
  /// yok") çerçeveler, ölçüm sütunları boş tek satırla yazılır; böylece
  /// "hedef yok" ile "veri yok" dışa aktarımda da ayrı kalır.
  static String framesCsv(Iterable<SensorFrame> frames) {
    const header = [
      'timestamp_s',
      'sensor_id',
      'sensor_type',
      'source',
      'data',
      'seq',
      'status',
      'kind',
      'valid',
      'range_m',
      'azimuth_rad',
      'radial_velocity_mps',
      'object_class',
      'confidence',
      'range_is_estimate',
      'speed_mps',
      'yaw_rate_radps',
      'latitude_deg',
      'longitude_deg',
      'value',
      'unit',
    ];
    Iterable<List<Object?>> rows() sync* {
      for (final f in frames) {
        final base = <Object?>[
          f.timestamp,
          f.sensorId,
          f.sensorType.name,
          (f.originalSource ?? f.source).name,
          f.isSynthetic ? 'synthetic' : 'real',
          f.seq,
          f.status.name,
        ];
        if (f.measurements.isEmpty) {
          yield [...base, 'none', ...List<Object?>.filled(13, null)];
          continue;
        }
        for (final m in f.measurements) {
          final cols = List<Object?>.filled(12, null);
          switch (m) {
            case RadarDetection():
              cols[0] = m.range;
              cols[1] = m.azimuth;
              cols[2] = m.radialVelocity;
            case UltrasonicMeasurement():
              cols[0] = m.range;
            case LidarDetection():
              // Tarama tek satıra sığmaz: en yakın geçerli dönüş yazılır.
              double? best;
              int? at;
              for (var i = 0; i < m.ranges.length; i++) {
                final r = m.ranges[i];
                if (r != null && (best == null || r < best)) {
                  best = r;
                  at = i;
                }
              }
              cols[0] = best;
              cols[1] = at == null ? null : m.angleMin + at * m.angleStep;
            case CameraDetection():
              cols[0] = m.estimatedRange;
              cols[1] = m.azimuth;
              cols[3] = m.objectClass.name;
              cols[4] = m.confidence;
              cols[5] = m.estimatedRange == null ? null : true;
            case ImuMeasurement():
              cols[7] = m.yawRate;
            case GpsMeasurement():
              cols[6] = m.speed;
              cols[8] = m.latitude;
              cols[9] = m.longitude;
            case ScalarMeasurement():
              cols[10] = m.value;
              cols[11] = m.unit;
          }
          yield [...base, m.kind, m.valid, ...cols];
        }
      }
    }

    return _csv(header, rows());
  }

  /// Senaryo test sonuçları. Bütün ölçütler simülasyonun referans verisine
  /// karşı hesaplanmıştır; `data` sütunu bunu her satırda belirtir.
  static String testResultsCsv(Iterable<TestResult> results) => _csv(
    const [
      'result_id',
      'time_utc',
      'data',
      'scenario_id',
      'profile_id',
      'vehicle_type',
      'mode',
      'passed',
      'failure_reasons',
      'true_positives',
      'false_positives',
      'false_negatives',
      'precision',
      'recall',
      'f1',
      'position_mae_m',
      'position_rmse_m',
      'velocity_mae_mps',
      'first_hazard_time_s',
      'reference_hazard_time_s',
      'alert_delay_s',
      'false_alarm_rate',
      'id_switches',
      'alert_count',
      'frame_count',
      'seed',
      'duration_s',
      'compute_ms',
    ],
    [
      for (final r in results)
        [
          r.id,
          _iso(r.time),
          r.synthetic ? 'synthetic' : 'real',
          r.scenarioId,
          r.profileId,
          r.vehicleType.name,
          r.mode.name,
          r.passed,
          ((r.metrics['failureReasons'] as List?) ?? const []).join(' '),
          r.metrics['truePositives'],
          r.metrics['falsePositives'],
          r.metrics['falseNegatives'],
          r.metric('precision'),
          r.metric('recall'),
          r.metric('f1'),
          r.metric('positionMae'),
          r.metric('positionRmse'),
          r.metric('velocityMae'),
          r.metric('firstHazardTime'),
          r.metric('referenceHazardTime'),
          r.metric('alertDelay'),
          r.metric('falseAlarmRate'),
          r.metrics['idSwitches'],
          r.metrics['alertCount'],
          r.metrics['frameCount'],
          r.metrics['seed'],
          r.metric('duration'),
          r.metric('computeMicros') == null
              ? null
              : r.metric('computeMicros')! / 1000,
        ],
    ],
  );

  static String testResultsJson(
    List<TestResult> results, {
    required DateTime exportedAt,
    required String appVersion,
  }) => const JsonEncoder.withIndent(' ').convert({
    'format': 'gtech-test-results',
    'schemaVersion': schemaVersion,
    'exportedAtUtc': _iso(exportedAt),
    'appVersion': appVersion,
    'units': 'SI (m, s, m/s, rad)',
    'notice':
        'Metrics are computed against simulation ground truth (synthetic '
        'data). They do not represent real-world performance.',
    'results': [for (final r in results) r.toJson()],
  });

  /// Bir oturumun tamamı (özet, uyarılar, isteğe bağlı çerçeveler) tek JSON
  /// belgesinde.
  static String sessionJson(
    SimulationSession session, {
    required List<AlertEvent> alerts,
    List<SensorFrame>? frames,
    required DateTime exportedAt,
    required String appVersion,
  }) => const JsonEncoder.withIndent(' ').convert({
    'format': 'gtech-session',
    'schemaVersion': schemaVersion,
    'exportedAtUtc': _iso(exportedAt),
    'appVersion': appVersion,
    'units': 'SI (m, s, m/s, rad)',
    'notice':
        'Research prototype data. Synthetic data does not represent '
        'real-world performance.',
    'session': session.toJson(),
    'alerts': [for (final a in alerts) a.toJson()],
    if (frames != null) 'frames': [for (final f in frames) f.toJson()],
  });
}

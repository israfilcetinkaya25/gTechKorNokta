import 'dart:math' as math;

import '../models/enums.dart';
import '../models/measurements.dart';
import '../models/sensor.dart';

class _Health {
  _Health(this.config, this.startTime);

  final SensorConfiguration config;
  final double startTime;
  double? lastArrival;
  int lastSeq = -1;
  int received = 0;
  int missedBySeq = 0;
  FrameStatus frameStatus = FrameStatus.ok;
}

/// Sensörlerin veri akışını izler.
///
/// "Sensör çalışıyor ama hedef görmüyor" (boş çerçeve geliyor) ile "sensörden
/// veri gelmiyor" (çerçeve yok) durumlarını ayırır. İkincisi belirli bir
/// süreyi aşınca sensör önce bayat (stale), sonra arızalı (fault) sayılır.
class SensorHealthMonitor {
  final Map<String, _Health> _health = {};

  void configure(Iterable<SensorConfiguration> sensors, double now) {
    final next = <String, _Health>{};
    for (final s in sensors) {
      if (!s.enabled) continue;
      final existing = _health[s.id];
      next[s.id] = (existing != null && existing.config.rateHz == s.rateHz)
          ? (_Health(s, existing.startTime)
              ..lastArrival = existing.lastArrival
              ..lastSeq = existing.lastSeq
              ..received = existing.received
              ..missedBySeq = existing.missedBySeq
              ..frameStatus = existing.frameStatus)
          : _Health(s, now);
    }
    _health
      ..clear()
      ..addAll(next);
  }

  void reset(double now) {
    final sensors = [for (final h in _health.values) h.config];
    _health.clear();
    configure(sensors, now);
  }

  /// Sisteme ulaşan bir çerçeveyi kaydeder. [now] çerçevenin ulaştığı andır.
  void onFrame(SensorFrame frame, double now) {
    final h = _health[frame.sensorId];
    if (h == null) return;
    if (h.lastSeq >= 0 && frame.seq > h.lastSeq + 1) {
      h.missedBySeq += frame.seq - h.lastSeq - 1;
    }
    h.lastSeq = math.max(h.lastSeq, frame.seq);
    h.lastArrival = now;
    h.received++;
    h.frameStatus = frame.status;
  }

  Map<String, SensorStatus> statusAt(double now) {
    final out = <String, SensorStatus>{};
    for (final h in _health.values) {
      final cfg = h.config;
      final period = cfg.period.isFinite ? cfg.period : 1.0;
      final staleAfter = math.max(3 * period, 0.4) + cfg.latency;
      final faultAfter = math.max(10 * period, 1.5) + cfg.latency;
      final last = h.lastArrival;
      final SensorConnectionState state;
      var message = '';
      if (last == null) {
        final waited = now - h.startTime;
        if (waited > faultAfter) {
          state = SensorConnectionState.fault;
          message = 'noData';
        } else {
          state = SensorConnectionState.connecting;
        }
      } else {
        final idle = now - last;
        if (idle > faultAfter) {
          state = SensorConnectionState.fault;
          message = 'noData';
        } else if (idle > staleAfter) {
          state = SensorConnectionState.stale;
          message = 'dataDelayed';
        } else {
          state = SensorConnectionState.active;
          if (h.frameStatus == FrameStatus.blocked) message = 'viewBlocked';
          if (h.frameStatus == FrameStatus.degraded) message = 'degraded';
        }
      }
      final elapsed = math.max(0.0, now - h.startTime - cfg.latency);
      out[cfg.id] = SensorStatus(
        sensorId: cfg.id,
        type: cfg.type,
        source: cfg.source,
        state: state,
        lastFrameTime: last,
        framesReceived: h.received,
        framesExpected: cfg.rateHz > 0 ? (elapsed * cfg.rateHz).floor() : 0,
        frameStatus: h.frameStatus,
        message: message,
      );
    }
    return out;
  }
}

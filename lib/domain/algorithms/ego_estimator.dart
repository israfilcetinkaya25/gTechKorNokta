import 'dart:collection';
import 'dart:math' as math;

import '../../core/geometry/pose2.dart';
import '../../core/math/vec2.dart';
import '../models/enums.dart';
import '../models/measurements.dart';
import '../models/vehicle.dart';

class _StampedPose {
  const _StampedPose(this.time, this.pose);

  final double time;
  final Pose2 pose;
}

/// Aracın kendi hareketini sensör ölçümlerinden kestirir.
///
/// Hız için tekerlek hız sensörü (yoksa GPS yer hızı), dönüş için IMU
/// jiroskobu kullanılır ve bunlardan yerel bir odometri çerçevesinde poz
/// bütünlenir. Simülasyonun gerçek araç durumuna erişmez.
///
/// Odometri çerçevesi zamanla kayar; yalnızca kısa süreli hedef takibi için
/// kullanılır, mutlak konum iddiası taşımaz.
class EgoEstimator {
  EgoEstimator({this.historySeconds = 2.0});

  final double historySeconds;

  Pose2 _pose = Pose2.identity;
  double _time = 0;
  double _speed = 0;
  double _acceleration = 0;
  double _yawRate = 0;
  double _steer = 0;
  double _articulation = 0;
  double? _lastWheelTime;
  double? _lastGpsSpeedTime;
  double? _lastYawTime;
  double? _lastWheelSpeed;
  final Queue<_StampedPose> _history = Queue();

  /// Sürücü arayüzünden gelen bilgiler (sinyal, vites).
  TurnIndicator indicator = TurnIndicator.none;
  Gear gear = Gear.forward;

  void reset() {
    _pose = Pose2.identity;
    _time = 0;
    _speed = 0;
    _acceleration = 0;
    _yawRate = 0;
    _steer = 0;
    _articulation = 0;
    _lastWheelTime = null;
    _lastGpsSpeedTime = null;
    _lastYawTime = null;
    _lastWheelSpeed = null;
    _history.clear();
    indicator = TurnIndicator.none;
    gear = Gear.forward;
  }

  /// Araç hareketiyle ilgili bir çerçeveyi işler. İlgisiz çerçeveler yok
  /// sayılır.
  void addFrame(SensorFrame frame) {
    if (frame.status == FrameStatus.blocked) return;
    for (final m in frame.measurements) {
      if (!m.valid) continue;
      switch (m) {
        case ScalarMeasurement(:final value?):
          switch (frame.sensorType) {
            case SensorType.wheelSpeed:
              _advanceTo(frame.timestamp);
              final last = _lastWheelTime;
              final lastV = _lastWheelSpeed;
              if (last != null && lastV != null && frame.timestamp > last) {
                final a = (value - lastV) / (frame.timestamp - last);
                _acceleration += 0.2 * (a - _acceleration);
              }
              _speed = value;
              _lastWheelSpeed = value;
              _lastWheelTime = frame.timestamp;
            case SensorType.steeringAngle:
              _steer = value;
            case SensorType.articulationAngle:
              _articulation = value;
            default:
              break;
          }
        case ImuMeasurement(:final yawRate?):
          _advanceTo(frame.timestamp);
          _yawRate = yawRate;
          _lastYawTime = frame.timestamp;
        case GpsMeasurement(:final speed?):
          // Tekerlek hızı yakın zamanda geldiyse o tercih edilir; GPS yer
          // hızı işaretsizdir, yön vitesten alınır.
          final wheel = _lastWheelTime;
          if (wheel == null || frame.timestamp - wheel > 0.5) {
            _advanceTo(frame.timestamp);
            _speed = gear == Gear.reverse ? -speed : speed;
          }
          _lastGpsSpeedTime = frame.timestamp;
        default:
          break;
      }
    }
  }

  void _advanceTo(double t) {
    final dt = t - _time;
    if (dt <= 0) return;
    // Uzun veri boşluğunda körlemesine bütünleme yapılmaz.
    final step = math.min(dt, 0.5);
    final midTheta = _pose.theta + _yawRate * step / 2;
    _pose = Pose2(
      _pose.x + _speed * math.cos(midTheta) * step,
      _pose.y + _speed * math.sin(midTheta) * step,
      normalizeAngle(_pose.theta + _yawRate * step),
    );
    _time = t;
    _history.addLast(_StampedPose(t, _pose));
    while (_history.isNotEmpty && _history.first.time < t - historySeconds) {
      _history.removeFirst();
    }
  }

  /// [t] anındaki odometri pozu (geçmiş kayıtlar arasında ara değer).
  /// Gecikmeli sensör ölçümlerinin zaman eşlemesi için kullanılır.
  Pose2 poseAt(double t) {
    if (_history.isEmpty || t >= _history.last.time) {
      // Son bilinen durumdan ileriye kısa süreli öngörü.
      final dt = clampDouble(t - _time, 0, 0.3);
      final midTheta = _pose.theta + _yawRate * dt / 2;
      return Pose2(
        _pose.x + _speed * math.cos(midTheta) * dt,
        _pose.y + _speed * math.sin(midTheta) * dt,
        normalizeAngle(_pose.theta + _yawRate * dt),
      );
    }
    _StampedPose? before;
    for (final h in _history) {
      if (h.time <= t) {
        before = h;
      } else {
        if (before == null) return h.pose;
        final f = (t - before.time) / (h.time - before.time);
        return before.pose.lerp(h.pose, f);
      }
    }
    return _pose;
  }

  /// [now] anındaki kestirim. Kaynakların tazeliğine göre güven hesaplanır.
  VehicleState stateAt(double now) {
    final speedAge = _age(now, _lastWheelTime) ?? _age(now, _lastGpsSpeedTime);
    final wheelAge = _age(now, _lastWheelTime);
    final gpsAge = _age(now, _lastGpsSpeedTime);
    final yawAge = _age(now, _lastYawTime);

    double freshness(double? age, double limit) =>
        age == null ? 0 : (age <= limit ? 1 : (age <= limit * 4 ? 0.5 : 0));

    final speedConf = math.max(
      freshness(wheelAge, 0.3),
      0.8 * freshness(gpsAge, 1.0),
    );
    final yawConf = freshness(yawAge, 0.3);
    final confidence = speedAge == null
        ? 0.0
        : clampDouble(0.6 * speedConf + 0.4 * yawConf, 0, 1);

    return VehicleState(
      timestamp: now,
      pose: poseAt(now),
      speed: _speed,
      acceleration: _acceleration,
      yawRate: _yawRate,
      steerAngle: _steer,
      articulation: _articulation,
      indicator: indicator,
      gear: gear,
      isEstimate: true,
      confidence: confidence,
    );
  }

  static double? _age(double now, double? t) =>
      t == null ? null : math.max(0, now - t);

  /// Araç çerçevesindeki bir noktanın yere göre hızı (odometri çerçevesi
  /// eksenlerinde): araç hızı + dönüşten gelen bileşen.
  Vec2 pointVelocity(Vec2 pointVehicle, Pose2 pose) {
    final r = pointVehicle.rotated(pose.theta);
    return Vec2.polar(_speed, pose.theta) + r.perpendicular * _yawRate;
  }
}

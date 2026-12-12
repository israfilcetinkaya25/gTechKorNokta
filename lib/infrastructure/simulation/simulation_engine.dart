import 'dart:math' as math;

import '../../core/geometry/pose2.dart';
import '../../core/math/deterministic_rng.dart';
import '../../core/math/vec2.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/measurements.dart';
import '../../domain/models/objects.dart';
import '../../domain/models/scenario.dart';
import '../../domain/models/sensor.dart';
import '../../domain/models/vehicle.dart';
import 'virtual_sensors.dart';

/// Kullanıcının simülasyon sırasında aracı elle sürmesi için komut.
class ManualControl {
  const ManualControl({
    this.targetSpeed = 0,
    this.steerAngle = 0,
    this.indicator = TurnIndicator.none,
  });

  final double targetSpeed;
  final double steerAngle;
  final TurnIndicator indicator;
}

class _SensorRuntime {
  _SensorRuntime(this.config, int seed)
    : rng = DeterministicRng.forStream(seed, config.id);

  final SensorConfiguration config;
  final DeterministicRng rng;
  int sampleIndex = 1;
  int seq = 0;

  double get nextSampleTime => sampleIndex * config.period;
}

class _PendingFrame {
  _PendingFrame(this.deliverAt, this.frame);

  final double deliverAt;
  final SensorFrame frame;
}

/// Sanal sensör simülasyon motoru.
///
/// Arayüz animasyonlarından bağımsız, sabit zaman adımlı bir fizik ve ölçüm
/// döngüsüdür. Aynı senaryo, aynı araç profili ve aynı tohumla her zaman
/// aynı sensör çerçevelerini üretir.
///
/// Motorun gerçek durumu ([world]) yalnızca sensör modelleri, çizim
/// katmanındaki "gerçek konum" katmanı ve test/doğrulama modülü içindir.
/// Algılama hattı (füzyon, takip, risk) yalnızca [step] çıktısı olan sensör
/// çerçevelerini kullanır.
class SimulationEngine {
  SimulationEngine({
    required SimulationScenario scenario,
    required VehicleProfile profile,
    this.dt = 0.02,
  }) : _scenario = scenario,
       _profile = profile {
    reset();
  }

  /// Sabit zaman adımı (s).
  final double dt;

  SimulationScenario _scenario;
  VehicleProfile _profile;

  int _stepCount = 0;
  late VehicleState _ego;
  late List<SimulationObject> _objects;
  late List<_SensorRuntime> _sensors;
  final List<_PendingFrame> _pending = [];

  double _targetSpeed = 0;
  double _targetSteer = 0;
  double _accelLimit = 2.0;
  TurnIndicator _indicator = TurnIndicator.none;
  int _commandIndex = 0;
  ManualControl? _manual;

  /// Direksiyonun dönebileceği en yüksek hız (rad/s).
  static const double _steerRate = 0.6;

  SimulationScenario get scenario => _scenario;
  VehicleProfile get profile => _profile;

  /// Senaryo zamanı (s).
  double get time => _stepCount * dt;
  int get stepCount => _stepCount;
  bool get finished => time >= _scenario.duration;
  ManualControl? get manualControl => _manual;

  /// Aracın sürücü arayüzünden bilinen durumu (sinyal ve vites). Bu veri
  /// gerçek araçta da araç veri yolundan okunur; gizli gerçek konum değildir.
  TurnIndicator get indicator => _ego.indicator;
  Gear get gear => _ego.gear;

  /// Simülasyonun GERÇEK durumu.
  SimWorldView get world => SimWorldView(
    time: time,
    ego: _ego,
    geometry: _profile.geometry,
    objects: [
      for (final o in _objects)
        if (o.isActiveAt(time)) o,
    ],
    environment: _scenario.environment,
  );

  /// Senaryodaki bütün nesneler (henüz etkin olmayanlar dahil).
  List<SimulationObject> get allObjects => List.unmodifiable(_objects);

  /// Simülasyonu senaryonun başlangıç durumuna döndürür.
  void reset() {
    _stepCount = 0;
    _pending.clear();
    _commandIndex = 0;
    _manual = null;
    _targetSpeed = _scenario.egoInitialSpeed;
    _targetSteer = 0;
    _accelLimit = 2.0;
    _indicator = TurnIndicator.none;
    _ego = VehicleState(
      timestamp: 0,
      pose: _scenario.egoStart,
      speed: _scenario.egoInitialSpeed,
      gear: _scenario.egoInitialSpeed < 0 ? Gear.reverse : Gear.forward,
    );
    _objects = List.of(_scenario.objects);
    _buildSensors();
  }

  void _buildSensors() {
    _sensors = [
      for (final s in _profile.sensors)
        if (s.enabled && s.source == DataSource.simulated && s.rateHz > 0)
          _SensorRuntime(s, _scenario.seed),
    ];
    for (final s in _sensors) {
      s.sampleIndex = (time / s.config.period).floor() + 1;
    }
  }

  /// Çalışma sırasında araç profilini değiştirir (sensör yerleşimi ve
  /// geometri güncellenir, senaryo zamanı korunur).
  void updateProfile(VehicleProfile profile) {
    final previous = {for (final s in _sensors) s.config.id: s};
    _profile = profile;
    _buildSensors();
    for (final s in _sensors) {
      final old = previous[s.config.id];
      if (old != null) s.seq = old.seq;
    }
  }

  /// Senaryoyu değiştirir ve baştan başlatır.
  void loadScenario(SimulationScenario scenario) {
    _scenario = scenario;
    reset();
  }

  void setManualControl(ManualControl? control) => _manual = control;

  /// Nesneyi dünya çerçevesinde yeni konuma taşır (sürükle-bırak).
  void moveObject(String id, Vec2 worldPosition) {
    final i = _objects.indexWhere((o) => o.id == id);
    if (i < 0) return;
    final o = _objects[i];
    _objects[i] = o.copyWith(
      pose: Pose2(worldPosition.x, worldPosition.y, o.pose.theta),
    );
  }

  void addObject(SimulationObject object) => _objects.add(object);

  void replaceObject(SimulationObject object) {
    final i = _objects.indexWhere((o) => o.id == object.id);
    if (i >= 0) _objects[i] = object;
  }

  void removeObject(String id) => _objects.removeWhere((o) => o.id == id);

  /// Düzenlemelerle birlikte mevcut sahneyi yeni bir senaryo olarak verir.
  SimulationScenario snapshotScenario({
    required String id,
    required String name,
  }) => _scenario.copyWith(
    id: id,
    name: name,
    objects: List.of(_objects),
    builtIn: false,
  );

  /// Simülasyonu bir zaman adımı ilerletir ve bu adımda sisteme ulaşan
  /// sensör çerçevelerini döndürür.
  List<SensorFrame> step() {
    _applyCommands();
    _stepEgo();
    _stepObjects();
    _stepCount++;
    _ego = _ego.copyWith(timestamp: time);
    _sampleSensors();
    return _collectDelivered();
  }

  void _applyCommands() {
    final manual = _manual;
    if (manual != null) {
      _targetSpeed = manual.targetSpeed;
      _targetSteer = manual.steerAngle;
      _indicator = manual.indicator;
      _accelLimit = 2.5;
      return;
    }
    final cmds = _scenario.egoCommands;
    while (_commandIndex < cmds.length &&
        cmds[_commandIndex].time <= time + 1e-9) {
      final c = cmds[_commandIndex++];
      if (c.targetSpeed != null) _targetSpeed = c.targetSpeed!;
      if (c.steerAngle != null) _targetSteer = c.steerAngle!;
      if (c.indicator != null) _indicator = c.indicator!;
      _accelLimit = c.acceleration.abs();
    }
  }

  void _stepEgo() {
    final g = _profile.geometry;
    final maxSteer = g.maxSteerAngle;
    final wantSteer = clampDouble(_targetSteer, -maxSteer, maxSteer);
    final steer =
        _ego.steerAngle +
        clampDouble(
          wantSteer - _ego.steerAngle,
          -_steerRate * dt,
          _steerRate * dt,
        );

    final dv = clampDouble(
      _targetSpeed - _ego.speed,
      -_accelLimit * dt,
      _accelLimit * dt,
    );
    final speed = _ego.speed + dv;
    final accel = dv / dt;
    final yawRate = speed * math.tan(steer) / g.wheelbase;

    // Orta nokta yöntemiyle bütünleme.
    final midTheta = _ego.pose.theta + yawRate * dt / 2;
    final pose = Pose2(
      _ego.pose.x + speed * math.cos(midTheta) * dt,
      _ego.pose.y + speed * math.sin(midTheta) * dt,
      normalizeAngle(_ego.pose.theta + yawRate * dt),
    );

    var articulation = _ego.articulation;
    final trailer = g.trailer;
    if (trailer != null) {
      // Mafsal noktasının hızı: araç hızı + dönüşten gelen yanal bileşen.
      final lateral =
          speed * math.sin(articulation) +
          trailer.hitchX * yawRate * math.cos(articulation);
      final trailerYawRate = lateral / trailer.kingpinToAxle;
      articulation = clampDouble(
        articulation + (yawRate - trailerYawRate) * dt,
        -1.4,
        1.4,
      );
    }

    final Gear gear;
    if (speed < -0.01 || (speed.abs() <= 0.01 && _targetSpeed < 0)) {
      gear = Gear.reverse;
    } else if (speed > 0.01 || _targetSpeed > 0) {
      gear = Gear.forward;
    } else {
      gear = _ego.gear;
    }

    _ego = VehicleState(
      timestamp: time,
      pose: pose,
      speed: speed,
      acceleration: accel,
      yawRate: yawRate,
      steerAngle: steer,
      articulation: articulation,
      indicator: _indicator,
      gear: gear,
    );
  }

  static double _maxYawRate(SimulationObject o) =>
      (o.objectClass == ObjectClass.pedestrian ||
          o.objectClass == ObjectClass.animal)
      ? 3.0
      : math.max(0.3, o.speed.abs() / 4.0);

  void _stepObjects() {
    final t = time;
    for (var i = 0; i < _objects.length; i++) {
      final o = _objects[i];
      if (!o.isActiveAt(t) || o.motion == SimMotionType.stationary) continue;

      var speed = o.speed;
      var heading = o.pose.theta;
      var wpIndex = o.waypointIndex;
      var target = o.targetSpeed;

      if (o.motion == SimMotionType.waypoints && wpIndex < o.waypoints.length) {
        final wp = o.waypoints[wpIndex];
        if (wp.speed != null) target = wp.speed;
        final toWp = wp.position - o.pose.position;
        final reach = math.max(0.4, speed.abs() * dt * 2);
        if (toWp.length <= reach) {
          wpIndex++;
        } else {
          final want = angleDiff(toWp.angle, heading);
          final maxTurn = _maxYawRate(o) * dt;
          heading = normalizeAngle(
            heading + clampDouble(want, -maxTurn, maxTurn),
          );
        }
      }

      if (target != null) {
        final a = o.acceleration.abs() < 1e-6 ? 2.0 : o.acceleration.abs();
        speed += clampDouble(target - speed, -a * dt, a * dt);
      } else if (o.acceleration != 0) {
        speed += o.acceleration * dt;
        if (o.acceleration < 0 && speed < 0) speed = 0;
      }

      _objects[i] = o.copyWith(
        pose: Pose2(
          o.pose.x + speed * math.cos(heading) * dt,
          o.pose.y + speed * math.sin(heading) * dt,
          heading,
        ),
        speed: speed,
        waypointIndex: wpIndex,
      );
    }
  }

  void _sampleSensors() {
    final t = time;
    SimWorldView? view;
    for (final s in _sensors) {
      while (t + 1e-9 >= s.nextSampleTime) {
        final sampleTime = s.nextSampleTime;
        s.sampleIndex++;

        var disconnected = false;
        var blocked = false;
        var noiseFactor = 1.0;
        for (final f in _scenario.faults) {
          if (!f.appliesTo(s.config.id, s.config.type, sampleTime)) continue;
          switch (f.kind) {
            case FaultKind.disconnect:
              disconnected = true;
            case FaultKind.blocked:
              blocked = true;
            case FaultKind.noiseBoost:
              noiseFactor = math.max(noiseFactor, f.factor);
          }
        }
        // Bağlantısı kesik sensör hiç çerçeve göndermez.
        if (disconnected) continue;

        view ??= world;
        final measurements = blocked
            ? const <SensorMeasurement>[]
            : VirtualSensorModels.sample(
                s.config,
                view,
                s.rng,
                noiseFactor: noiseFactor,
              );
        final frame = SensorFrame(
          sensorId: s.config.id,
          sensorType: s.config.type,
          source: DataSource.simulated,
          timestamp: sampleTime,
          seq: s.seq++,
          measurements: measurements,
          status: blocked
              ? FrameStatus.blocked
              : (noiseFactor > 1.0 ? FrameStatus.degraded : FrameStatus.ok),
        );
        _pending.add(_PendingFrame(sampleTime + s.config.latency, frame));
      }
    }
  }

  List<SensorFrame> _collectDelivered() {
    if (_pending.isEmpty) return const [];
    final t = time + 1e-9;
    final out = <SensorFrame>[];
    _pending.removeWhere((p) {
      if (p.deliverAt <= t) {
        out.add(p.frame);
        return true;
      }
      return false;
    });
    return out;
  }
}

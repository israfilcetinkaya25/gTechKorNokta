import '../models/enums.dart';
import '../models/measurements.dart';
import '../models/objects.dart';
import '../models/risk.dart';
import '../models/sensor.dart';
import '../models/vehicle.dart';
import 'ego_estimator.dart';
import 'risk_engine.dart';
import 'sensor_fusion_engine.dart';
import 'sensor_health_monitor.dart';
import 'tracking_engine.dart';

/// Algılama hattının bir döngüdeki çıktısı.
class PipelineOutput {
  const PipelineOutput({
    required this.time,
    required this.ego,
    required this.tracks,
    required this.risk,
    required this.sensorStatus,
    required this.rawPoints,
    this.fusion = const FusionSnapshot(),
  });

  final double time;

  /// Sensörlerden kestirilen araç durumu.
  final VehicleState ego;

  /// Araç çerçevesindeki takipler (doğrulanmamış adaylar dahil).
  final List<TrackedObject> tracks;
  final RiskSummary risk;
  final Map<String, SensorStatus> sensorStatus;
  final List<RawDetectionPoint> rawPoints;

  /// Füzyon sayaçları (oturum başından beri).
  final FusionSnapshot fusion;

  int get confirmedTrackCount => tracks.where((t) => t.confirmed).length;
}

/// Sensör çerçevelerinden risk özetine giden bütün hesap zinciri:
/// sağlık izleme → araç hareket kestirimi → füzyon → takip → risk.
///
/// Saf Dart'tır; arayüze, veri tabanına veya simülasyonun gerçek durumuna
/// bağımlı değildir. Aynı girdi dizisi her zaman aynı çıktıyı üretir.
class PerceptionPipeline {
  PerceptionPipeline({
    RiskConfig riskConfig = const RiskConfig(),
    TrackingConfig trackingConfig = const TrackingConfig(),
  }) : estimator = EgoEstimator(),
       tracker = ObjectTrackingEngine(config: trackingConfig),
       riskEngine = RiskEngine(config: riskConfig),
       health = SensorHealthMonitor() {
    fusion = SensorFusionEngine(estimator: estimator, tracker: tracker);
  }

  final EgoEstimator estimator;
  final ObjectTrackingEngine tracker;
  final RiskEngine riskEngine;
  final SensorHealthMonitor health;
  late final SensorFusionEngine fusion;

  VehicleProfile? _profile;

  VehicleProfile? get profile => _profile;

  /// Araç profilini (geometri, bölgeler, sensörler) uygular. Profilde
  /// tanımlı olmayan ek sensörler [extraSensors] ile verilebilir.
  void configure(
    VehicleProfile profile, {
    Iterable<SensorConfiguration> extraSensors = const [],
    double now = 0,
  }) {
    final sensors = [...profile.sensors, ...extraSensors];
    _profile = profile.copyWith(sensors: sensors);
    fusion.configure(sensors, geometry: profile.geometry);
    health.configure(sensors, now);
    riskEngine.setProfile(_profile!);
  }

  /// Sürücü arayüzünden gelen sinyal ve vites bilgisi.
  void setIntent({TurnIndicator? indicator, Gear? gear}) {
    if (indicator != null) estimator.indicator = indicator;
    if (gear != null) estimator.gear = gear;
  }

  void reset({double now = 0}) {
    fusion.reset();
    health.reset(now);
  }

  PipelineOutput process(double now, List<SensorFrame> frames) {
    for (final f in frames) {
      health.onFrame(f, now);
    }
    fusion.process(now, frames);
    final ego = estimator.stateAt(now);
    final tracks = fusion.tracksAt(now, ego, includeTentative: true);
    final status = health.statusAt(now);
    final risk = riskEngine.evaluate(
      now: now,
      ego: ego,
      tracks: tracks,
      sensorStatus: status,
    );
    return PipelineOutput(
      time: now,
      ego: ego,
      tracks: tracks,
      risk: risk,
      sensorStatus: status,
      rawPoints: fusion.recentPoints,
      fusion: fusion.stats.snapshot(),
    );
  }
}

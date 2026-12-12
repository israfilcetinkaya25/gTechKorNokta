import '../../domain/interfaces/sensor_provider.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/measurements.dart';
import '../../domain/models/sensor.dart';
import '../simulation/simulation_engine.dart';

/// Simülasyon motorunu ortak sensör sözleşmesine bağlayan veri kaynağı.
///
/// [poll] çağrısı, motoru istenen oturum zamanına kadar sabit adımlarla
/// ilerletir. Motor arayüz kare hızından bağımsızdır: aynı zaman dizisi her
/// zaman aynı çerçeveleri üretir.
class SimulatedSensorProvider implements SensorProvider {
  SimulatedSensorProvider(this.engine);

  final SimulationEngine engine;
  bool _running = false;

  /// Tek [poll] çağrısında atılabilecek en fazla adım; arayüz takılırsa
  /// simülasyonun sonsuz yetişme döngüsüne girmesini önler.
  static const int maxStepsPerPoll = 500;

  @override
  String get id => 'simulation';

  @override
  DataSource get source => DataSource.simulated;

  @override
  bool get isRunning => _running;

  @override
  String? get lastError => null;

  @override
  List<SensorConfiguration> get sensors => [
    for (final s in engine.profile.sensors)
      if (s.source == DataSource.simulated) s,
  ];

  @override
  Future<List<SensorCapability>> capabilities() async => [
    for (final s in sensors)
      SensorCapability(type: s.type, available: true, detail: 'simulated'),
  ];

  @override
  Future<void> start() async => _running = true;

  @override
  Future<void> stop() async => _running = false;

  @override
  List<SensorFrame> poll(double sessionTime) {
    final out = <SensorFrame>[];
    var steps = 0;
    while (engine.time + engine.dt <= sessionTime + 1e-9 &&
        steps < maxStepsPerPoll) {
      out.addAll(engine.step());
      steps++;
    }
    return out;
  }
}

import '../../domain/algorithms/hardware_protocol.dart';
import '../../domain/interfaces/hardware_transport.dart';
import '../../domain/interfaces/sensor_provider.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/measurements.dart';
import '../../domain/models/sensor.dart';

/// Harici sensör düğümünden gelen satırları ortak sensör sözleşmesine
/// çeviren sağlayıcı.
///
/// Sensörlerin araç üzerindeki konumu düğümden GELMEZ; araç profilindeki
/// yerleşim kullanılır. Düğüm yalnızca profildeki sensör kimlikleriyle
/// ölçüm yollar. Sahte taşımada veri `simulated` olarak etiketlenir; gerçek
/// donanım verisi gibi sunulmaz.
class ExternalSensorProvider implements SensorProvider {
  ExternalSensorProvider(
    this.transport, {
    required List<SensorConfiguration> sensors,
  }) : _sensors = List.unmodifiable(sensors),
       _decoder = HardwareLinkDecoder(
         sensors: {for (final s in sensors) s.id: s.type},
         source: transport.isSynthetic
             ? DataSource.simulated
             : DataSource.external,
       );

  final HardwareTransport transport;
  final List<SensorConfiguration> _sensors;
  final HardwareLinkDecoder _decoder;
  bool _running = false;
  String? _error;

  @override
  String get id => 'external';

  @override
  DataSource get source => _decoder.source;

  @override
  List<SensorConfiguration> get sensors => _sensors;

  @override
  bool get isRunning => _running;

  @override
  String? get lastError => _error ?? transport.lastError;

  HardwareLinkStatus get status => _decoder.status(
    transportName: transport.name,
    connected: transport.isConnected,
    transportError: lastError,
  );

  @override
  Future<List<SensorCapability>> capabilities() async => [
    for (final s in _sensors)
      SensorCapability(
        type: s.type,
        available: transport.isConnected,
        detail: transport.name,
      ),
  ];

  @override
  Future<void> start() async {
    _running = true;
    _error = null;
    try {
      await transport.connect();
    } catch (e) {
      _error = e.toString();
      _running = false;
    }
  }

  @override
  Future<void> stop() async {
    _running = false;
    await transport.disconnect();
  }

  @override
  List<SensorFrame> poll(double sessionTime) {
    if (!transport.isConnected) return const [];
    final out = <SensorFrame>[];
    for (final line in transport.readLines(sessionTime)) {
      final f = _decoder.accept(line, sessionTime);
      if (f != null) out.add(f);
    }
    return out;
  }
}

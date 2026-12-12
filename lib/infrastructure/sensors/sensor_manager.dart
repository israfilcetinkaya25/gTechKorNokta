import '../../domain/interfaces/sensor_provider.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/measurements.dart';
import '../../domain/models/sensor.dart';

/// Merkezi sensör yönetimi.
///
/// Etkin veri kaynaklarını ([SensorProvider]) tek noktadan başlatır,
/// durdurur ve çerçevelerini birleştirir. Tek tek sensörler çalışma anında
/// etkinleştirilip devre dışı bırakılabilir.
class SensorManager {
  final List<SensorProvider> _providers = [];
  final Set<String> _disabledSensors = {};

  List<SensorProvider> get providers => List.unmodifiable(_providers);

  bool get isRunning => _providers.any((p) => p.isRunning);

  /// Bütün kaynakların sunduğu sensörler.
  List<SensorConfiguration> get sensors => [
    for (final p in _providers) ...p.sensors,
  ];

  /// Kaynakları değiştirir. Yeni liste hemen (eşzamanlı olarak) geçerli
  /// olur; listede kalmayan çalışan eski kaynaklar durdurulur.
  Future<void> setProviders(List<SensorProvider> providers) {
    final removed = [
      for (final p in _providers)
        if (!providers.contains(p) && p.isRunning) p,
    ];
    _providers
      ..clear()
      ..addAll(providers);
    return Future.wait([for (final p in removed) p.stop()]);
  }

  SensorProvider? providerOf(DataSource source) {
    for (final p in _providers) {
      if (p.source == source) return p;
    }
    return null;
  }

  Future<void> start() async {
    for (final p in _providers) {
      if (!p.isRunning) await p.start();
    }
  }

  Future<void> stop() async {
    for (final p in _providers) {
      if (p.isRunning) await p.stop();
    }
  }

  void setSensorEnabled(String sensorId, bool enabled) {
    if (enabled) {
      _disabledSensors.remove(sensorId);
    } else {
      _disabledSensors.add(sensorId);
    }
  }

  bool isSensorEnabled(String sensorId) => !_disabledSensors.contains(sensorId);

  /// Bütün kaynaklardan hazır çerçeveleri toplar. Devre dışı bırakılan
  /// sensörlerin çerçeveleri atılır.
  List<SensorFrame> poll(double sessionTime) {
    final out = <SensorFrame>[];
    for (final p in _providers) {
      if (!p.isRunning) continue;
      for (final f in p.poll(sessionTime)) {
        if (!_disabledSensors.contains(f.sensorId)) out.add(f);
      }
    }
    return out;
  }

  Future<List<SensorCapability>> capabilities() async {
    final out = <SensorCapability>[];
    for (final p in _providers) {
      out.addAll(await p.capabilities());
    }
    return out;
  }

  /// Kaynakların bildirdiği hatalar (kaynak kimliği → hata).
  Map<String, String> get errors => {
    for (final p in _providers)
      if (p.lastError != null) p.id: p.lastError!,
  };
}

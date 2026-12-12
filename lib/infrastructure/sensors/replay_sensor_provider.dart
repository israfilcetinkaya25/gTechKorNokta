import '../../domain/interfaces/sensor_provider.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/measurements.dart';
import '../../domain/models/sensor.dart';

/// Kaydedilmiş bir oturumun sensör çerçevelerini özgün zamanlamasıyla
/// yeniden verir.
///
/// Çerçeveler `DataSource.replay` olarak işaretlenir; özgün kaynak
/// (`originalSource`) korunur, böylece gerçek ve sentetik veri oynatmada da
/// ayrı kalır. Her çerçeve, ölçüm anı + sensör gecikmesi geldiğinde teslim
/// edilir. Kayıtta olmayan hiçbir veri üretilmez.
class ReplaySensorProvider implements SensorProvider {
  ReplaySensorProvider(
    List<SensorFrame> frames, {
    required List<SensorConfiguration> sensors,
  }) : _sensors = List.unmodifiable(sensors) {
    final latency = {for (final s in sensors) s.id: s.latency};
    final items = [
      for (var i = 0; i < frames.length; i++)
        (
          due: frames[i].timestamp + (latency[frames[i].sensorId] ?? 0),
          order: i,
          frame: frames[i].asReplay(),
        ),
    ];
    // Teslim anına göre; eşitlikte kayıt sırası korunur.
    items.sort((a, b) {
      final c = a.due.compareTo(b.due);
      return c != 0 ? c : a.order.compareTo(b.order);
    });
    _due = [for (final i in items) i.due];
    _frames = [for (final i in items) i.frame];
  }

  final List<SensorConfiguration> _sensors;
  late final List<double> _due;
  late final List<SensorFrame> _frames;
  int _index = 0;
  bool _running = false;

  @override
  String get id => 'replay';

  @override
  DataSource get source => DataSource.replay;

  @override
  bool get isRunning => _running;

  @override
  String? get lastError => null;

  @override
  List<SensorConfiguration> get sensors => _sensors;

  int get frameCount => _frames.length;

  /// Bütün çerçeveler teslim edildi mi.
  bool get finished => _index >= _frames.length;

  @override
  Future<List<SensorCapability>> capabilities() async {
    final recorded = {for (final f in _frames) f.sensorId};
    return [
      for (final s in _sensors)
        SensorCapability(
          type: s.type,
          available: recorded.contains(s.id),
          detail: 'replay',
        ),
    ];
  }

  /// Oynatmayı baştan başlatır.
  @override
  Future<void> start() async {
    _index = 0;
    _running = true;
  }

  @override
  Future<void> stop() async => _running = false;

  @override
  List<SensorFrame> poll(double sessionTime) {
    if (!_running) return const [];
    final out = <SensorFrame>[];
    while (_index < _frames.length && _due[_index] <= sessionTime + 1e-9) {
      out.add(_frames[_index++]);
    }
    return out;
  }
}

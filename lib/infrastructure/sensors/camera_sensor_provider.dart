import 'dart:async';
import 'dart:math' as math;

import '../../domain/algorithms/camera_geometry.dart';
import '../../domain/interfaces/sensor_provider.dart';
import '../../domain/models/app_models.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/measurements.dart';
import '../../domain/models/sensor.dart';
import '../../domain/models/vehicle.dart';
import '../camera/camera_detection_source.dart';

/// Arayüzde gösterilmek üzere kameranın son durumu.
class CameraLiveData {
  const CameraLiveData({
    this.access,
    this.result,
    this.measurements = const [],
    this.fps,
    this.modelName,
    this.error,
    this.frames = 0,
  });

  /// Kamera erişimi; henüz sorulmadıysa null.
  final CameraAccess? access;

  /// Son işlenen kare; henüz kare işlenmediyse null.
  final CameraInferenceResult? result;

  /// Son karenin hatta giren (süzülmüş) algılamaları.
  final List<CameraDetection> measurements;

  /// Ölçülen çıkarım hızı (kare/s); ölçülmediyse null.
  final double? fps;
  final String? modelName;
  final String? error;
  final int frames;
}

/// Telefon kamerasının cihaz üstü nesne algılamalarını ortak sensör
/// sözleşmesine bağlar.
///
/// Kamera sınıf ve yön verir; mesafe ÖLÇMEZ. Mesafe yalnızca kutu
/// yüksekliğinden tahmin edilir ve bütün hat boyunca "tahmin" olarak
/// işaretli kalır. Kameranın araç üzerindeki konumu ve görüş açısı
/// kalibre edilmemiş varsayımlardır (bkz. [configFor]).
class CameraSensorProvider implements SensorProvider {
  CameraSensorProvider(
    this._source, {
    required this.config,
    this.minScore = 0.5,
    this.resolution = 'medium',
    this.maxFps = 8,
  });

  final CameraDetectionSource _source;
  final SensorConfiguration config;
  double minScore;
  final String resolution;
  final int maxFps;

  static const String cameraId = 'phone_camera';

  /// Tipik bir telefon arka kamerasının YAKLAŞIK yatay görüş açısı
  /// (telefon dik tutulurken). Cihazdan okunmamıştır.
  static const double assumedHorizontalFov = 0.87;

  /// Kameranın varsayılan yerden yüksekliği (m).
  static const double assumedHeight = 1.2;

  /// Kameranın araç üzerindeki konumu. Kullanıcı kalibrasyon merkezinde
  /// girdiyse o değerler, girmediyse VARSAYIM kullanılır: aracın
  /// arkasında, ortada, geriye bakıyor.
  static SensorConfiguration configFor(
    VehicleGeometry g, [
    CalibrationProfile calibration = const CalibrationProfile(),
  ]) => calibration.hasCamera
      ? SensorConfiguration(
          id: cameraId,
          name: 'Telefon kamerası',
          type: SensorType.camera,
          source: DataSource.phone,
          pose: SensorPose(
            x: calibration.cameraX!,
            y: calibration.cameraY!,
            z: calibration.cameraHeight!,
            yaw: calibration.cameraYaw!,
          ),
          fov: calibration.cameraHorizontalFov!,
          maxRange: 30,
          rateHz: 1,
          calibration: calibration.cameraStatus,
        )
      : SensorConfiguration(
          id: cameraId,
          name: 'Telefon kamerası',
          type: SensorType.camera,
          source: DataSource.phone,
          pose: SensorPose(x: g.rearX, y: 0, z: assumedHeight, yaw: math.pi),
          fov: assumedHorizontalFov,
          maxRange: 30,
          // Sağlık izleme için beklenen EN DÜŞÜK kare hızı; gerçek hız cihaza
          // göre değişir ve arayüzde ayrıca ölçülerek gösterilir.
          rateHz: 1,
          calibration: CalibrationStatus.notCalibrated,
        );

  bool _running = false;
  bool _starting = false;
  String? _error;
  CameraAccess? _access;
  StreamSubscription<CameraInferenceResult>? _sub;
  final List<(CameraInferenceResult, int)> _pending = [];
  final Stopwatch _clock = Stopwatch()..start();
  CameraInferenceResult? _last;
  List<CameraDetection> _lastMeasurements = const [];
  int _seq = 0;
  int _frames = 0;
  double _lastTimestamp = double.negativeInfinity;
  final List<int> _arrivals = [];

  @override
  String get id => 'phone_camera';

  @override
  DataSource get source => DataSource.phone;

  @override
  bool get isRunning => _running;

  @override
  String? get lastError => _error ?? _source.lastError;

  @override
  List<SensorConfiguration> get sensors => [config];

  CameraDetectionSource get detectionSource => _source;

  CameraLiveData get live => CameraLiveData(
    access: _access,
    result: _last,
    measurements: _lastMeasurements,
    fps: _fps(),
    modelName: _source.modelName,
    error: lastError,
    frames: _frames,
  );

  double? _fps() {
    final now = _clock.elapsedMicroseconds;
    _arrivals.removeWhere((t) => now - t > 10000000);
    if (_arrivals.length < 2) return null;
    final span = _arrivals.last - _arrivals.first;
    return span <= 0 ? null : (_arrivals.length - 1) * 1e6 / span;
  }

  @override
  Future<List<SensorCapability>> capabilities() async => [
    SensorCapability(
      type: SensorType.camera,
      available: _access == CameraAccess.granted,
      detail: _access?.name ?? 'not requested',
    ),
  ];

  @override
  Future<void> start() async {
    if (_running || _starting) return;
    _starting = true;
    _running = true;
    _error = null;
    _lastTimestamp = double.negativeInfinity;
    try {
      _sub = _source.results().listen((r) {
        final now = _clock.elapsedMicroseconds;
        _pending.add((r, now));
        _arrivals.add(now);
      }, onError: (Object e) => _error = e.toString());
      _access = await _source.start(resolution: resolution, maxFps: maxFps);
    } catch (e) {
      _access = CameraAccess.unavailable;
      _error = e.toString();
    } finally {
      _starting = false;
    }
    // İzin beklenirken durdurulduysa kamera açık kalmasın.
    if (!_running) await _source.stop();
  }

  @override
  Future<void> stop() async {
    _running = false;
    final sub = _sub;
    _sub = null;
    _pending.clear();
    _arrivals.clear();
    await Future.wait([?sub?.cancel(), if (!_starting) _source.stop()]);
  }

  @override
  List<SensorFrame> poll(double sessionTime) {
    if (!_running || _pending.isEmpty) return const [];
    final now = _clock.elapsedMicroseconds;
    final out = <SensorFrame>[];
    for (final (result, arrived) in _pending) {
      final measurements = CameraGeometry.toMeasurements(
        result.detections,
        horizontalFov: config.fov,
        aspect: result.aspect,
        minScore: minScore,
      );
      _last = result;
      _lastMeasurements = measurements;
      _frames++;
      // Zaman damgası karenin alındığı andır (çıkarım gecikmesi düşülür).
      final age = (now - arrived + result.latencyMicros) / 1e6;
      final stamp = math.max(_lastTimestamp, sessionTime - age);
      _lastTimestamp = stamp;
      // Nesne yoksa da (boş ölçümle) çerçeve yollanır: "hedef yok" ile
      // "veri yok" ayrıdır.
      out.add(
        SensorFrame(
          sensorId: cameraId,
          sensorType: SensorType.camera,
          source: DataSource.phone,
          timestamp: stamp,
          seq: _seq++,
          measurements: measurements,
        ),
      );
    }
    _pending.clear();
    return out;
  }
}

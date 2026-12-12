import 'dart:async';
import 'dart:math' as math;

import '../../core/math/vec2.dart';
import '../../core/math/vec3.dart';
import '../../domain/algorithms/mount_calibration.dart';
import '../../domain/interfaces/sensor_provider.dart';
import '../../domain/models/app_models.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/measurements.dart';
import '../../domain/models/sensor.dart';

export '../../core/math/vec3.dart' show Vec3;

/// Telefonun konum servisinden gelen tek ölçüm. Bilinmeyen alanlar null.
class PhoneGpsFix {
  const PhoneGpsFix({
    required this.latitude,
    required this.longitude,
    this.accuracy,
    this.speed,
    this.headingDegrees,
  });

  final double latitude;
  final double longitude;

  /// Yatay doğruluk (m).
  final double? accuracy;

  /// Yer hızı (m/s).
  final double? speed;

  /// Kuzeyden saat yönünde hareket yönü (derece).
  final double? headingDegrees;
}

enum LocationAccess { granted, denied, serviceDisabled }

/// Telefonun fiziksel sensörlerine erişim soyutlaması. Gerçek uygulama
/// eklentileri kullanır; testler sahte kaynak verir.
abstract interface class PhoneSensorSource {
  Stream<Vec3> accelerometer();
  Stream<Vec3> gyroscope();

  /// Konum iznini (gerekirse kullanıcıya sorarak) ve servisini denetler.
  Future<LocationAccess> ensureLocationAccess();
  Stream<PhoneGpsFix> positions();
}

/// Hiç sensörü olmayan kaynak (testler ve telefon sensörü kullanılmayan
/// kurulumlar). Sahte veri üretmez.
class NoPhoneSensorSource implements PhoneSensorSource {
  const NoPhoneSensorSource();

  @override
  Stream<Vec3> accelerometer() => const Stream.empty();

  @override
  Stream<Vec3> gyroscope() => const Stream.empty();

  @override
  Future<LocationAccess> ensureLocationAccess() async => LocationAccess.denied;

  @override
  Stream<PhoneGpsFix> positions() => const Stream.empty();
}

/// Arayüzde gösterilmek üzere son ham değerler. Ölçülmeyenler null.
class PhoneLiveData {
  const PhoneLiveData({
    this.accel,
    this.gyro,
    this.yawRate,
    this.longitudinalAccel,
    this.lateralAccel,
    this.fix,
    this.location,
  });

  final Vec3? accel;
  final Vec3? gyro;

  /// Düşey eksen etrafındaki dönüş hızı (rad/s, sola dönüş pozitif).
  final double? yawRate;

  /// Aracın boyuna (ileri +) ve yanal (sol +) ivmesi (m/s²). Yalnızca
  /// telefonun montajı ve ileri yönü kalibre edildiyse hesaplanır.
  final double? longitudinalAccel;
  final double? lateralAccel;
  final PhoneGpsFix? fix;

  /// Konum erişimi; henüz sorulmadıysa null.
  final LocationAccess? location;
}

/// Telefonun IMU ve GPS verisini ortak sensör sözleşmesine bağlar.
///
/// Telefonun araç içindeki montaj açısı bilinmediği için ivme ve dönüş
/// hızı cihaz eksenlerinde bildirilir. Yalnızca düşey eksen etrafındaki
/// dönüş hızı (sapma hızı) montajdan bağımsız hesaplanabilir: düşey yön,
/// ivmeölçerin süzülmüş (yerçekimi) vektöründen alınır.
class PhoneSensorProvider implements SensorProvider {
  PhoneSensorProvider(
    this._source, {
    this.calibration = const CalibrationProfile(),
  });

  final PhoneSensorSource _source;

  /// Montaj kalibrasyonu. Jiroskop sapması ölçüldüyse dönüş hızından
  /// çıkarılır; ileri yön ölçüldüyse boyuna / yanal ivme hesaplanır.
  CalibrationProfile calibration;

  static const String imuId = 'phone_imu';
  static const String gpsId = 'phone_gps';

  /// IMU çerçevelerinin gönderilme aralığı (s).
  static const double imuPeriod = 0.1;

  static const List<SensorConfiguration> configs = [
    SensorConfiguration(
      id: imuId,
      name: 'Telefon IMU',
      type: SensorType.imu,
      source: DataSource.phone,
      pose: SensorPose(x: 0, y: 0),
      rateHz: 1 / imuPeriod,
    ),
    SensorConfiguration(
      id: gpsId,
      name: 'Telefon GPS',
      type: SensorType.gps,
      source: DataSource.phone,
      pose: SensorPose(x: 0, y: 0),
      rateHz: 1,
    ),
  ];

  bool _running = false;
  String? _error;
  final List<StreamSubscription<Object?>> _subs = [];

  Vec3? _accel;
  Vec3? _gyro;
  Vec3? _gravity;
  PhoneGpsFix? _fix;
  LocationAccess? _location;
  bool _imuDirty = false;
  bool _fixDirty = false;
  double _lastImuTime = double.negativeInfinity;
  int _imuSeq = 0;
  int _gpsSeq = 0;

  @override
  String get id => 'phone';

  @override
  DataSource get source => DataSource.phone;

  @override
  bool get isRunning => _running;

  @override
  String? get lastError => _error;

  @override
  List<SensorConfiguration> get sensors => configs;

  PhoneLiveData get live => PhoneLiveData(
    accel: _accel,
    gyro: _gyro,
    yawRate: _yawRate(),
    longitudinalAccel: _vehicleAccel()?.longitudinal,
    lateralAccel: _vehicleAccel()?.lateral,
    fix: _fix,
    location: _location,
  );

  @override
  Future<List<SensorCapability>> capabilities() async => [
    SensorCapability(
      type: SensorType.imu,
      available: _gyro != null || _accel != null,
      detail: _running ? '' : 'not started',
    ),
    SensorCapability(
      type: SensorType.gps,
      available: _location == LocationAccess.granted,
      detail: _location?.name ?? 'not requested',
    ),
  ];

  @override
  Future<void> start() async {
    if (_running) return;
    _running = true;
    _error = null;
    _lastImuTime = double.negativeInfinity;
    void onError(Object e) => _error = e.toString();
    _subs
      ..add(
        _source.accelerometer().listen((a) {
          _accel = a;
          final g = _gravity;
          // Alçak geçiren süzgeç: araç ivmeleri ayıklanır, yerçekimi kalır.
          _gravity = g == null
              ? a
              : (
                  x: g.x + 0.1 * (a.x - g.x),
                  y: g.y + 0.1 * (a.y - g.y),
                  z: g.z + 0.1 * (a.z - g.z),
                );
          _imuDirty = true;
        }, onError: onError),
      )
      ..add(
        _source.gyroscope().listen((g) {
          _gyro = g;
          _imuDirty = true;
        }, onError: onError),
      );
    // Konum izni tam bu anda (kullanım anında) istenir. Reddedilirse GPS
    // sensörü veri üretmez; uygulama çalışmaya devam eder.
    try {
      _location = await _source.ensureLocationAccess();
    } catch (e) {
      _location = LocationAccess.denied;
      onError(e);
    }
    if (_running && _location == LocationAccess.granted) {
      _subs.add(
        _source.positions().listen((f) {
          _fix = f;
          _fixDirty = true;
        }, onError: onError),
      );
    }
  }

  @override
  Future<void> stop() async {
    _running = false;
    // Bütün dinleyiciler (konum dahil) beklemeden, aynı anda kapatılır.
    final pending = [for (final s in _subs) s.cancel()];
    _subs.clear();
    await Future.wait(pending);
  }

  /// Düşey eksen etrafındaki dönüş hızı; ivmeölçer veya jiroskop yoksa null.
  double? _yawRate() {
    final g = _gravity, raw = _gyro;
    if (g == null || raw == null) return null;
    final bias = calibration.gyroBias;
    final w = bias == null ? raw : raw.minus(bias);
    final n = math.sqrt(g.x * g.x + g.y * g.y + g.z * g.z);
    // Serbest düşüş veya bozuk ölçüm: düşey yön güvenilir değil.
    if (n < 5 || n > 15) return null;
    return (w.x * g.x + w.y * g.y + w.z * g.z) / n;
  }

  ({double longitudinal, double lateral})? _vehicleAccel() {
    final a = _accel;
    return a == null
        ? null
        : MountCalibration.vehicleAcceleration(a, calibration);
  }

  @override
  List<SensorFrame> poll(double sessionTime) {
    if (!_running) return const [];
    final out = <SensorFrame>[];
    if (_imuDirty && sessionTime - _lastImuTime >= imuPeriod - 1e-6) {
      _imuDirty = false;
      _lastImuTime = sessionTime;
      out.add(
        SensorFrame(
          sensorId: imuId,
          sensorType: SensorType.imu,
          source: DataSource.phone,
          timestamp: sessionTime,
          seq: _imuSeq++,
          measurements: [
            ImuMeasurement(
              accelX: _accel?.x,
              accelY: _accel?.y,
              accelZ: _accel?.z,
              gyroX: _gyro?.x,
              gyroY: _gyro?.y,
              gyroZ: _gyro?.z,
              yawRate: _yawRate(),
            ),
          ],
        ),
      );
    }
    if (_fixDirty) {
      _fixDirty = false;
      final f = _fix!;
      final h = f.headingDegrees;
      out.add(
        SensorFrame(
          sensorId: gpsId,
          sensorType: SensorType.gps,
          source: DataSource.phone,
          timestamp: sessionTime,
          seq: _gpsSeq++,
          measurements: [
            GpsMeasurement(
              latitude: f.latitude,
              longitude: f.longitude,
              accuracy: f.accuracy,
              speed: f.speed,
              // Pusula yönü (kuzeyden saat yönünde) → doğudan saat yönünün
              // tersine radyan.
              heading: h == null ? null : normalizeAngle(degToRad(90 - h)),
            ),
          ],
        ),
      );
    }
    return out;
  }
}

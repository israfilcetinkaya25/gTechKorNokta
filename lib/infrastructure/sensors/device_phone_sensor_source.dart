import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'phone_sensor_provider.dart';

/// Telefonun gerçek sensörleri (sensors_plus ve geolocator eklentileri).
///
/// Konum verisi yalnızca cihaz içinde işlenir; hiçbir sunucuya gönderilmez.
class DevicePhoneSensorSource implements PhoneSensorSource {
  const DevicePhoneSensorSource();

  static const Duration _period = Duration(milliseconds: 50);

  @override
  Stream<Vec3> accelerometer() => accelerometerEventStream(
    samplingPeriod: _period,
  ).map((e) => (x: e.x, y: e.y, z: e.z));

  @override
  Stream<Vec3> gyroscope() => gyroscopeEventStream(
    samplingPeriod: _period,
  ).map((e) => (x: e.x, y: e.y, z: e.z));

  @override
  Future<LocationAccess> ensureLocationAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceDisabled;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always
        ? LocationAccess.granted
        : LocationAccess.denied;
  }

  @override
  Stream<PhoneGpsFix> positions() =>
      Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      ).map(
        (p) => PhoneGpsFix(
          latitude: p.latitude,
          longitude: p.longitude,
          accuracy: p.accuracy > 0 ? p.accuracy : null,
          // Android hız ölçemediğinde 0 ve doğruluk 0 bildirir; bu durumda
          // hız "bilinmiyor" sayılır.
          speed: p.speedAccuracy > 0 || p.speed > 0 ? p.speed : null,
          headingDegrees: p.headingAccuracy > 0 && p.speed > 0.5
              ? p.heading
              : null,
        ),
      );
}

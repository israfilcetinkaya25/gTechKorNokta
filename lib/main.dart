import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'infrastructure/alerts/alert_output.dart';
import 'infrastructure/camera/device_camera_detection_source.dart';
import 'infrastructure/export/export_service.dart';
import 'infrastructure/sensors/device_phone_sensor_source.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.open(
    alertOutput: DeviceAlertOutput(),
    phoneSensors: const DevicePhoneSensorSource(),
    camera: DeviceCameraDetectionSource(),
    exporter: DeviceExportService(),
  );
  runApp(
    ProviderScope(
      overrides: [appServicesProvider.overrideWithValue(services)],
      child: const GTechApp(),
    ),
  );
}

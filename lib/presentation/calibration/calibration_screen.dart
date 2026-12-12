import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/calibration_capture.dart';
import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../core/math/vec2.dart';
import '../../core/math/vec3.dart';
import '../../domain/algorithms/mount_calibration.dart';
import '../../domain/algorithms/sensor_layout.dart';
import '../../domain/models/app_models.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/vehicle.dart';
import '../../infrastructure/sensors/camera_sensor_provider.dart';
import '../common/widgets.dart';

/// Kalibrasyon merkezi: telefonun montajı (eğim, jiroskop sapması, ileri
/// yön) ve kameranın araç üzerindeki konumu.
class CalibrationScreen extends ConsumerWidget {
  const CalibrationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final cal = ref.watch(calibrationProvider);
    final profile = ref.watch(activeProfileProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.titleCalibration)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(
            children: [
              TagChip(l.experimentalTag),
              const SizedBox(width: 8),
              TagChip(l.realTag),
            ],
          ),
          const SizedBox(height: 6),
          Text(l.calNote, style: theme.textTheme.bodySmall),
          _MountSection(cal),
          _CameraSection(
            // Kalibrasyon veya araç değişince alanlar yeniden kurulur.
            key: ValueKey('${cal.cameraSetAt}_${profile.id}'),
            calibration: cal,
            geometry: profile.geometry,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

String calibrationStatusText(BuildContext context, CalibrationStatus s) {
  final l = context.l10n;
  return switch (s) {
    CalibrationStatus.notCalibrated => l.calibrationNotCalibrated,
    CalibrationStatus.estimated => l.calibrationEstimated,
    CalibrationStatus.calibrated => l.calibrationCalibrated,
  };
}

class _MountSection extends ConsumerWidget {
  const _MountSection(this.cal);

  final CalibrationProfile cal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final capture = ref.watch(calibrationCaptureProvider);
    final ctrl = ref.read(calibrationCaptureProvider.notifier);
    final busy = capture.active != null;
    final up = cal.mountUp;
    final bias = cal.gyroBias;
    final roll = up == null ? null : MountCalibration.roll(up);

    Future<void> run(CaptureKind kind) async {
      final ok = await ctrl.capture(kind);
      if (ok && context.mounted) showSnack(context, l.calDone);
    }

    final failureText = switch (capture.failure) {
      CalibrationFailure.notEnoughSamples => l.calFailNoSamples,
      CalibrationFailure.moving => l.calFailMoving,
      CalibrationFailure.gravityOutOfRange => l.calFailGravity,
      CalibrationFailure.accelerationTooWeak => l.calFailWeak,
      null => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l.calMountTitle),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(
                  l.calStatus,
                  calibrationStatusText(context, cal.mountStatus),
                  key: const ValueKey('cal_mount_status'),
                ),
                InfoRow(
                  l.calTilt,
                  up == null
                      ? l.calibrationNotCalibrated
                      : Fmt.deg(MountCalibration.tilt(up)),
                ),
                InfoRow(
                  l.calRoll,
                  up == null
                      ? l.calibrationNotCalibrated
                      : roll == null
                      ? '–'
                      : Fmt.deg(roll),
                ),
                InfoRow(
                  l.calGravity,
                  cal.gravity == null
                      ? l.calibrationNotCalibrated
                      : l.calAccelValue(cal.gravity!.toStringAsFixed(2)),
                ),
                InfoRow(
                  l.calGyroBias,
                  bias == null
                      ? l.calibrationNotCalibrated
                      : l.calDegPerSec(
                          radToDeg(bias.length).toStringAsFixed(3),
                        ),
                  key: const ValueKey('cal_gyro_bias'),
                ),
                InfoRow(
                  l.calForwardState,
                  cal.hasForward ? l.calForwardKnown : l.calForwardUnknown,
                  key: const ValueKey('cal_forward'),
                ),
                if (cal.mountCalibratedAt != null)
                  InfoRow(l.calMeasuredAt, Fmt.time(cal.mountCalibratedAt!)),
                if (busy) ...[
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(),
                  const SizedBox(height: 4),
                  Text(l.calCapturing, key: const ValueKey('cal_capturing')),
                ],
                if (failureText != null && !busy) ...[
                  const SizedBox(height: 8),
                  Text(
                    failureText,
                    key: const ValueKey('cal_failure'),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 12),
                Text(l.calStationaryHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 6),
                FilledButton.icon(
                  key: const ValueKey('cal_stationary'),
                  onPressed: busy ? null : () => run(CaptureKind.stationary),
                  icon: const Icon(Icons.straighten),
                  label: Text(l.calStationary),
                ),
                const SizedBox(height: 12),
                Text(l.calForwardHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  key: const ValueKey('cal_forward_run'),
                  onPressed: busy || !cal.hasMount
                      ? null
                      : () => run(CaptureKind.forward),
                  icon: const Icon(Icons.navigation_outlined),
                  label: Text(l.calForward),
                ),
                const SizedBox(height: 4),
                TextButton.icon(
                  key: const ValueKey('cal_mount_reset'),
                  onPressed: busy || !cal.hasMount
                      ? null
                      : () => ref
                            .read(calibrationProvider.notifier)
                            .set(cal.withoutMount()),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l.calResetMount),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CameraSection extends ConsumerStatefulWidget {
  const _CameraSection({
    super.key,
    required this.calibration,
    required this.geometry,
  });

  final CalibrationProfile calibration;
  final VehicleGeometry geometry;

  @override
  ConsumerState<_CameraSection> createState() => _CameraSectionState();
}

class _CameraSectionState extends ConsumerState<_CameraSection> {
  late double _x, _y, _height, _yaw, _fov;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    // Girilmiş değer yoksa alanlar, kullanılmakta olan varsayımla başlar.
    final c = CameraSensorProvider.configFor(
      widget.geometry,
      widget.calibration,
    );
    _x = c.pose.x;
    _y = c.pose.y;
    _height = c.pose.z;
    _yaw = c.pose.yaw;
    _fov = c.fov;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final g = widget.geometry;
    final cal = widget.calibration;
    const m = SensorLayout.mountMargin;

    Widget slider(
      String id,
      String label,
      String valueText,
      double value,
      double min,
      double max,
      ValueChanged<double> onValue,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodySmall)),
            Text(
              valueText,
              key: ValueKey('cal_value_$id'),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Slider(
          key: ValueKey('cal_slider_$id'),
          value: value.clamp(min, max).toDouble(),
          min: min,
          max: max,
          onChanged: (v) => setState(() {
            onValue(v);
            _dirty = true;
          }),
        ),
      ],
    );

    final yawDeg = radToDeg(normalizeAngle(_yaw));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          l.calCameraTitle,
          trailing: TagChip(
            cal.hasCamera ? l.calUserEntered : l.calAssumed,
            key: const ValueKey('cal_camera_tag'),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.calCameraHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                slider(
                  'x',
                  l.layPosX,
                  Fmt.m(_x, digits: 2),
                  _x,
                  g.rearX - m,
                  g.frontX + m,
                  (v) => _x = v,
                ),
                slider(
                  'y',
                  l.layPosY,
                  Fmt.m(_y, digits: 2),
                  _y,
                  -g.halfWidth - m,
                  g.halfWidth + m,
                  (v) => _y = v,
                ),
                slider(
                  'height',
                  l.layHeight,
                  Fmt.m(_height, digits: 2),
                  _height,
                  0.2,
                  math.max(g.height, 1.5) + m,
                  (v) => _height = v,
                ),
                slider(
                  'yaw',
                  l.layYaw,
                  '${yawDeg.round()}°',
                  yawDeg,
                  -180,
                  180,
                  (v) => _yaw = degToRad(v.roundToDouble()),
                ),
                slider(
                  'fov',
                  l.calCameraFov,
                  '${radToDeg(_fov).round()}°',
                  radToDeg(_fov),
                  30,
                  120,
                  (v) => _fov = degToRad(v.roundToDouble()),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton.icon(
                      key: const ValueKey('cal_camera_save'),
                      onPressed: _dirty
                          ? () {
                              ref
                                  .read(calibrationProvider.notifier)
                                  .set(
                                    cal.withCamera(
                                      x: _x,
                                      y: _y,
                                      height: _height,
                                      yaw: _yaw,
                                      horizontalFov: _fov,
                                      at: DateTime.now(),
                                    ),
                                  );
                              showSnack(context, l.saved);
                            }
                          : null,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(l.calCameraSave),
                    ),
                    TextButton(
                      key: const ValueKey('cal_camera_reset'),
                      onPressed: cal.hasCamera
                          ? () => ref
                                .read(calibrationProvider.notifier)
                                .set(cal.withoutCamera())
                          : null,
                      child: Text(l.calCameraReset),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

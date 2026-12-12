import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/math/vec3.dart';
import '../domain/algorithms/mount_calibration.dart';
import 'providers.dart';

enum CaptureKind { stationary, forward }

/// Kalibrasyon ölçümünün anlık durumu.
class CaptureState {
  const CaptureState({this.active, this.failure, this.lastOk});

  /// Sürmekte olan ölçüm; yoksa null.
  final CaptureKind? active;

  /// Son ölçüm başarısız olduysa nedeni.
  final CalibrationFailure? failure;

  /// Son başarılı ölçümün türü (bu ekran açıkken).
  final CaptureKind? lastOk;
}

/// Ölçüm penceresi. Testlerde kısaltılır.
final captureWindowProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 3),
);

/// Telefonun sensörlerinden kısa süreli örnek toplayıp montaj
/// kalibrasyonunu hesaplar. Koşullar sağlanmazsa kalibrasyon DEĞİŞMEZ ve
/// neden bildirilir.
class CalibrationCaptureController extends Notifier<CaptureState> {
  @override
  CaptureState build() => const CaptureState();

  Future<bool> capture(CaptureKind kind) async {
    if (state.active != null) return false;
    final services = ref.read(appServicesProvider);
    final before = ref.read(calibrationProvider);
    if (kind == CaptureKind.forward && !before.hasMount) return false;
    state = CaptureState(active: kind);
    final accel = <Vec3>[];
    final gyro = <Vec3>[];
    final subs = [
      services.phoneSensors.accelerometer().listen(
        accel.add,
        onError: (Object _) {},
      ),
      services.phoneSensors.gyroscope().listen(
        gyro.add,
        onError: (Object _) {},
      ),
    ];
    await Future<void>.delayed(ref.read(captureWindowProvider));
    // İptalin bitmesi beklenmez; örnek toplama burada sona ermiştir.
    for (final s in subs) {
      unawaited(s.cancel());
    }
    if (!ref.mounted) return false;

    final now = DateTime.now();
    CalibrationFailure? failure;
    // Ölçüm sürerken kalibrasyon başka yerden değişmiş olabilir.
    final current = ref.read(calibrationProvider);
    switch (kind) {
      case CaptureKind.stationary:
        final (result, f) = MountCalibration.stationary(accel, gyro);
        failure = f;
        if (result != null) {
          ref
              .read(calibrationProvider.notifier)
              .set(
                current.withMount(
                  up: result.up,
                  gravity: result.gravity,
                  gyroBias: result.gyroBias,
                  at: now,
                ),
              );
        }
      case CaptureKind.forward:
        final up = current.mountUp, g = current.gravity;
        if (up == null || g == null) {
          failure = CalibrationFailure.notEnoughSamples;
        } else {
          final (forward, f) = MountCalibration.forward(
            accel,
            up: up,
            gravity: g,
          );
          failure = f;
          if (forward != null) {
            ref
                .read(calibrationProvider.notifier)
                .set(current.withForward(forward, now));
          }
        }
    }
    services.log(
      'calibration',
      '${kind.name} ${failure == null ? 'ok' : 'failed=${failure.name}'} '
          'accel=${accel.length} gyro=${gyro.length}',
      level: failure == null ? 'info' : 'warning',
    );
    state = CaptureState(
      failure: failure,
      lastOk: failure == null ? kind : null,
    );
    return failure == null;
  }
}

final calibrationCaptureProvider =
    NotifierProvider<CalibrationCaptureController, CaptureState>(
      CalibrationCaptureController.new,
    );

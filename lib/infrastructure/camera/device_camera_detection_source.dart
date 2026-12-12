import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../domain/algorithms/camera_geometry.dart';
import 'camera_detection_source.dart';
import 'image_preprocess.dart';
import 'object_detector_model.dart';

/// Telefonun arka kamerası + cihaz üstü EfficientDet-Lite0 modeli.
///
/// Gizlilik: kareler yalnızca bellekte işlenir; dosyaya yazılmaz, ağa
/// gönderilmez. Ses kaydı açılmaz. Uygulamanın internet izni yoktur.
class DeviceCameraDetectionSource implements CameraDetectionSource {
  CameraController? _controller;
  final ObjectDetectorModel _detector = ObjectDetectorModel();

  final StreamController<CameraInferenceResult> _results =
      StreamController.broadcast();
  final Stopwatch _clock = Stopwatch()..start();
  bool _busy = false;
  bool _running = false;
  int _minIntervalMicros = 0;
  int _lastStart = -1 << 40;
  String? _error;

  @override
  String? get modelName => _detector.isLoaded ? _detector.name : null;

  @override
  String? get lastError => _error;

  @override
  Stream<CameraInferenceResult> results() => _results.stream;

  @override
  Widget? buildPreview() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return null;
    return CameraPreview(c);
  }

  @override
  Future<CameraAccess> start({
    required String resolution,
    required int maxFps,
  }) async {
    if (_running) return CameraAccess.granted;
    _error = null;
    _minIntervalMicros = maxFps <= 0 ? 0 : 1000000 ~/ maxFps;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return CameraAccess.unavailable;
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        switch (resolution) {
          'low' => ResolutionPreset.low,
          'high' => ResolutionPreset.high,
          _ => ResolutionPreset.medium,
        },
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      try {
        // Kamera izni bu çağrıda (kullanım anında) istenir.
        await controller.initialize();
      } on CameraException catch (e) {
        await controller.dispose();
        if (e.code.contains('AccessDenied') ||
            e.code.contains('PermissionDenied') ||
            e.code == 'cameraPermission') {
          return CameraAccess.denied;
        }
        _error = '${e.code}: ${e.description ?? ''}';
        return CameraAccess.unavailable;
      }
      _controller = controller;
      await _detector.load();
      _running = true;
      await controller.startImageStream(_onImage);
      return CameraAccess.granted;
    } catch (e) {
      _error = e.toString();
      await stop();
      return CameraAccess.unavailable;
    }
  }

  int _rotationFor(CameraController c) {
    final device = switch (c.value.deviceOrientation) {
      DeviceOrientation.portraitUp => 0,
      DeviceOrientation.landscapeLeft => 90,
      DeviceOrientation.portraitDown => 180,
      DeviceOrientation.landscapeRight => 270,
    };
    final sensor = c.description.sensorOrientation;
    return c.description.lensDirection == CameraLensDirection.front
        ? (sensor + device) % 360
        : (sensor - device + 360) % 360;
  }

  void _onImage(CameraImage image) {
    if (!_running || _busy) return;
    final started = _clock.elapsedMicroseconds;
    if (started - _lastStart < _minIntervalMicros) return;
    final controller = _controller;
    if (controller == null || image.planes.length < 3) {
      return;
    }
    _busy = true;
    _lastStart = started;
    final rotation = _rotationFor(controller);
    YuvPlane plane(Plane p) => YuvPlane(
      bytes: p.bytes,
      rowStride: p.bytesPerRow,
      pixelStride: p.bytesPerPixel ?? 1,
    );
    final Uint8List rgb;
    try {
      rgb = yuv420ToRgb(
        y: plane(image.planes[0]),
        u: plane(image.planes[1]),
        v: plane(image.planes[2]),
        width: image.width,
        height: image.height,
        rotation: rotation,
        outWidth: _detector.inputWidth,
        outHeight: _detector.inputHeight,
      );
    } catch (e) {
      _error = e.toString();
      _busy = false;
      return;
    }
    final swapped = rotation == 90 || rotation == 270;
    final w = swapped ? image.height : image.width;
    final h = swapped ? image.width : image.height;
    _infer(rgb, w, h, started);
  }

  Future<void> _infer(Uint8List rgb, int width, int height, int started) async {
    try {
      final List<RawObjectDetection> detections = await _detector.detect(rgb);
      if (!_running) return;
      _error = null;
      _results.add(
        CameraInferenceResult(
          detections: detections,
          imageWidth: width,
          imageHeight: height,
          latencyMicros: _clock.elapsedMicroseconds - started,
        ),
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _busy = false;
    }
  }

  @override
  Future<void> stop() async {
    _running = false;
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      try {
        if (controller.value.isStreamingImages) {
          await controller.stopImageStream();
        }
      } catch (_) {
        // Kamera zaten kapanmış olabilir.
      }
      try {
        await controller.dispose();
      } catch (e) {
        _error = e.toString();
      }
    }
    // Model bellekte kalır; yeniden başlatma hızlı olur.
  }
}

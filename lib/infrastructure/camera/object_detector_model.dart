import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../../domain/algorithms/camera_geometry.dart';
import 'detection_postprocess.dart';

/// Cihaz üstü nesne algılama modeli (EfficientDet-Lite0, COCO).
///
/// Çıkarım ayrı bir yalıtkanda (isolate) çalışır; arayüz bloke olmaz.
/// Model uygulama paketindedir, internet gerektirmez.
class ObjectDetectorModel {
  static const String modelAsset = 'assets/models/efficientdet_lite0.tflite';
  static const String labelsAsset = 'assets/models/coco_labels.txt';

  Interpreter? _interpreter;
  IsolateInterpreter? _isolate;
  List<String> _labels = const [];
  List<List<int>> _outShapes = const [];
  List<Float32List> _outBuffers = const [];

  int inputWidth = 0;
  int inputHeight = 0;

  bool get isLoaded => _isolate != null;

  String get name =>
      'EfficientDet-Lite0 (COCO, ${inputWidth}x$inputHeight, uint8)';

  Future<void> load() async {
    if (isLoaded) return;
    final raw = await rootBundle.loadString(labelsAsset);
    _labels = [for (final l in raw.split('\n')) l.trim()];
    final interpreter = await Interpreter.fromAsset(
      modelAsset,
      options: InterpreterOptions()..threads = 2,
    );
    try {
      interpreter.allocateTensors();
      final input = interpreter.getInputTensor(0);
      if (input.type != TensorType.uint8 ||
          input.shape.length != 4 ||
          input.shape[3] != 3) {
        throw StateError(
          'Beklenmeyen model girdisi: ${input.shape} ${input.type}',
        );
      }
      inputHeight = input.shape[1];
      inputWidth = input.shape[2];
      final outs = interpreter.getOutputTensors();
      for (final t in outs) {
        if (t.type != TensorType.float32) {
          throw StateError('Beklenmeyen model çıktısı: ${t.shape} ${t.type}');
        }
      }
      _outShapes = [for (final t in outs) List.of(t.shape)];
      _outBuffers = [for (final t in outs) Float32List(t.numBytes() ~/ 4)];
    } catch (_) {
      interpreter.close();
      rethrow;
    }
    _interpreter = interpreter;
    _isolate = await IsolateInterpreter.create(address: interpreter.address);
  }

  /// [rgb]: inputWidth × inputHeight × 3 bayt, satır sıralı, dik görüntü.
  /// Aynı anda yalnızca bir çağrı yapılmalıdır.
  Future<List<RawObjectDetection>> detect(Uint8List rgb) async {
    final isolate = _isolate;
    if (isolate == null) throw StateError('Model yüklenmedi');
    await isolate.runForMultipleInputs(
      [rgb],
      {for (var i = 0; i < _outBuffers.length; i++) i: _outBuffers[i].buffer},
    );
    return parseDetectionOutputs([
      for (var i = 0; i < _outBuffers.length; i++)
        OutputTensor(_outShapes[i], _outBuffers[i]),
    ], _labels);
  }

  Future<void> close() async {
    await _isolate?.close();
    _isolate = null;
    _interpreter?.close();
    _interpreter = null;
  }
}

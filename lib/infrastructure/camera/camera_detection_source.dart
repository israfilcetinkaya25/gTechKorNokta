import 'package:flutter/widgets.dart';

import '../../domain/algorithms/camera_geometry.dart';

enum CameraAccess { granted, denied, unavailable }

/// Tek bir kamera karesinin cihaz üstü çıkarım sonucu. Görüntünün kendisi
/// taşınmaz ve saklanmaz; yalnızca algılamalar bulunur.
class CameraInferenceResult {
  const CameraInferenceResult({
    required this.detections,
    required this.imageWidth,
    required this.imageHeight,
    required this.latencyMicros,
  });

  /// Dik görüntüye göre kutular; hiç nesne yoksa boş liste.
  final List<RawObjectDetection> detections;

  /// Dik görüntünün boyutu (piksel).
  final int imageWidth;
  final int imageHeight;

  /// Karenin alınmasından sonucun çıkmasına kadar geçen süre (µs).
  final int latencyMicros;

  double get aspect => imageHeight == 0 ? 1 : imageWidth / imageHeight;
}

/// Kamera + nesne algılama modeline erişim soyutlaması. Gerçek uygulama
/// `camera` ve `tflite_flutter` eklentilerini kullanır; testler sahte kaynak
/// verir.
abstract interface class CameraDetectionSource {
  /// Kamerayı ve modeli açar. Kamera izni tam bu anda istenir.
  Future<CameraAccess> start({required String resolution, required int maxFps});

  Future<void> stop();

  /// Her işlenen kare için bir sonuç (nesne yoksa boş algılama listesiyle).
  Stream<CameraInferenceResult> results();

  /// Canlı önizleme; kamera açık değilse null.
  Widget? buildPreview();

  /// Kullanılan modelin adı; yüklenmediyse null.
  String? get modelName;

  String? get lastError;
}

/// Kamerası olmayan kaynak (testler ve kamera kullanılmayan kurulumlar).
/// Sahte algılama üretmez.
class NoCameraDetectionSource implements CameraDetectionSource {
  const NoCameraDetectionSource();

  @override
  Future<CameraAccess> start({
    required String resolution,
    required int maxFps,
  }) async => CameraAccess.unavailable;

  @override
  Future<void> stop() async {}

  @override
  Stream<CameraInferenceResult> results() => const Stream.empty();

  @override
  Widget? buildPreview() => null;

  @override
  String? get modelName => null;

  @override
  String? get lastError => null;
}

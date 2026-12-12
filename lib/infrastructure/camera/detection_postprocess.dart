import 'dart:typed_data';

import '../../domain/algorithms/camera_geometry.dart';
import '../../domain/models/measurements.dart';

/// Modelin bir çıktı tensörü (float32 olarak okunmuş).
class OutputTensor {
  const OutputTensor(this.shape, this.data);

  final List<int> shape;
  final Float32List data;
}

/// "Detection post-process" katmanı içeren SSD / EfficientDet-Lite
/// modellerinin dört çıktısını (kutular, sınıflar, puanlar, adet) ham
/// algılamalara çevirir.
///
/// Çıktıların sırası modele göre değiştiği için tensörler biçimlerinden ve
/// içeriklerinden tanınır. Tanınamayan çıktı düzeni [FormatException] verir;
/// sessizce boş sonuç dönülmez.
List<RawObjectDetection> parseDetectionOutputs(
  List<OutputTensor> outputs,
  List<String> labels, {
  double minScore = 0.05,
}) {
  OutputTensor? boxes, count;
  final flat = <OutputTensor>[];
  for (final t in outputs) {
    final dims = [
      for (final d in t.shape)
        if (d != 1) d,
    ];
    if (t.shape.length == 3 && t.shape.last == 4) {
      boxes = t;
    } else if (dims.isEmpty) {
      count = t;
    } else if (dims.length == 1) {
      flat.add(t);
    }
  }
  if (boxes == null || flat.length != 2) {
    throw FormatException(
      'Beklenmeyen model çıktısı: ${[for (final t in outputs) t.shape]}',
    );
  }
  final n = boxes.shape[1];
  // Puanlar 0–1 aralığındadır; sınıf numaraları tam sayıdır ve 1'i aşabilir.
  bool looksLikeClasses(OutputTensor t) {
    var allInt = true;
    for (final v in t.data) {
      if (v > 1.0001) return true;
      if (v != v.roundToDouble()) allInt = false;
    }
    return allInt;
  }

  final aIsClasses = looksLikeClasses(flat[0]);
  final bIsClasses = looksLikeClasses(flat[1]);
  final OutputTensor classes, scores;
  if (aIsClasses && !bIsClasses) {
    classes = flat[0];
    scores = flat[1];
  } else if (bIsClasses && !aIsClasses) {
    classes = flat[1];
    scores = flat[0];
  } else if (!aIsClasses && !bIsClasses) {
    throw const FormatException('Model çıktısında sınıf tensörü bulunamadı');
  } else {
    // İkisi de tam sayı (ör. hiç algılama yok, hepsi 0): sonuç boş.
    return const [];
  }

  var valid = n;
  if (count != null && count.data.isNotEmpty) {
    valid = count.data[0].round().clamp(0, n);
  }
  final out = <RawObjectDetection>[];
  for (var i = 0; i < valid; i++) {
    final score = scores.data[i];
    if (!(score >= minScore)) continue;
    final c = classes.data[i].round();
    if (c < 0 || c >= labels.length) continue;
    final label = labels[c];
    if (label.isEmpty || label == '???') continue;
    // Kutu sırası: [ymin, xmin, ymax, xmax], 0–1.
    double clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);
    final top = clamp01(boxes.data[i * 4]);
    final left = clamp01(boxes.data[i * 4 + 1]);
    final bottom = clamp01(boxes.data[i * 4 + 2]);
    final right = clamp01(boxes.data[i * 4 + 3]);
    if (right <= left || bottom <= top) continue;
    out.add(
      RawObjectDetection(
        label: label,
        score: score,
        box: NormalizedBox(left, top, right, bottom),
      ),
    );
  }
  return out;
}

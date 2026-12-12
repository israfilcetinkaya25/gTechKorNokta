import 'dart:typed_data';

/// YUV 4:2:0 görüntünün tek düzlemi (Android kamera biçimi).
class YuvPlane {
  const YuvPlane({
    required this.bytes,
    required this.rowStride,
    required this.pixelStride,
  });

  final Uint8List bytes;
  final int rowStride;
  final int pixelStride;
}

/// YUV 4:2:0 kareyi, modelin beklediği boyutta RGB (uint8, satır sıralı)
/// arabelleğe çevirir.
///
/// [rotation] (0, 90, 180, 270): karenin dik görünmesi için saat yönünde
/// uygulanması gereken dönüş. Çıktı her zaman dik görüntüdür. Görüntü en
/// yakın komşu örneklemeyle [outWidth]×[outHeight] boyutuna gerilir; hiçbir
/// yere kaydedilmez.
Uint8List yuv420ToRgb({
  required YuvPlane y,
  required YuvPlane u,
  required YuvPlane v,
  required int width,
  required int height,
  required int rotation,
  required int outWidth,
  required int outHeight,
}) {
  final out = Uint8List(outWidth * outHeight * 3);
  final yb = y.bytes, ub = u.bytes, vb = v.bytes;
  var o = 0;
  for (var oy = 0; oy < outHeight; oy++) {
    // Dik görüntüdeki normalleştirilmiş konum (piksel merkezi).
    final fy = (oy + 0.5) / outHeight;
    for (var ox = 0; ox < outWidth; ox++) {
      final fx = (ox + 0.5) / outWidth;
      // Dik görüntü → sensör görüntüsü.
      final double sx, sy;
      switch (rotation) {
        case 90:
          sx = fy;
          sy = 1 - fx;
        case 180:
          sx = 1 - fx;
          sy = 1 - fy;
        case 270:
          sx = 1 - fy;
          sy = fx;
        default:
          sx = fx;
          sy = fy;
      }
      var px = (sx * width).floor();
      var py = (sy * height).floor();
      if (px >= width) px = width - 1;
      if (py >= height) py = height - 1;
      final yi = py * y.rowStride + px * y.pixelStride;
      final ci = (py >> 1) * u.rowStride + (px >> 1) * u.pixelStride;
      final cj = (py >> 1) * v.rowStride + (px >> 1) * v.pixelStride;
      final yy = yi < yb.length ? yb[yi] : 0;
      final uu = (ci < ub.length ? ub[ci] : 128) - 128;
      final vv = (cj < vb.length ? vb[cj] : 128) - 128;
      // BT.601 tam aralık.
      final r = yy + ((1436 * vv) >> 10);
      final g = yy - ((352 * uu + 731 * vv) >> 10);
      final b = yy + ((1815 * uu) >> 10);
      out[o++] = r < 0 ? 0 : (r > 255 ? 255 : r);
      out[o++] = g < 0 ? 0 : (g > 255 ? 255 : g);
      out[o++] = b < 0 ? 0 : (b > 255 ? 255 : b);
    }
  }
  return out;
}

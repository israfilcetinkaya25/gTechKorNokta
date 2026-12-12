import 'dart:math' as math;

/// Test ve istatistik modülünün kullandığı temel istatistik işlevleri.
/// Boş veri kümelerinde uydurma değer yerine null döner.
abstract final class Stats {
  static double? mean(List<double> v) =>
      v.isEmpty ? null : v.reduce((a, b) => a + b) / v.length;

  /// Ortalama mutlak hata.
  static double? mae(List<double> errors) =>
      errors.isEmpty ? null : mean([for (final e in errors) e.abs()]);

  /// Kök ortalama kare hata.
  static double? rmse(List<double> errors) {
    if (errors.isEmpty) return null;
    var sum = 0.0;
    for (final e in errors) {
      sum += e * e;
    }
    return math.sqrt(sum / errors.length);
  }

  /// Doğrusal ara değerli yüzdelik (p: 0–100).
  static double? percentile(List<double> v, double p) {
    if (v.isEmpty) return null;
    final sorted = List.of(v)..sort();
    if (sorted.length == 1) return sorted.first;
    final rank = (p / 100) * (sorted.length - 1);
    final lo = rank.floor();
    final hi = rank.ceil();
    return sorted[lo] + (sorted[hi] - sorted[lo]) * (rank - lo);
  }

  static double? max(List<double> v) => v.isEmpty ? null : v.reduce(math.max);

  /// Precision = TP / (TP + FP). Payda sıfırsa null.
  static double? precision(int tp, int fp) =>
      tp + fp == 0 ? null : tp / (tp + fp);

  /// Recall = TP / (TP + FN). Payda sıfırsa null.
  static double? recall(int tp, int fn) => tp + fn == 0 ? null : tp / (tp + fn);

  static double? f1(int tp, int fp, int fn) {
    final p = precision(tp, fp);
    final r = recall(tp, fn);
    if (p == null || r == null || p + r == 0) return null;
    return 2 * p * r / (p + r);
  }
}

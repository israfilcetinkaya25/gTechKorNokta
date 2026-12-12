import 'dart:math' as math;

/// Tekrarlanabilir sözde rastgele sayı üreteci (xorshift32).
///
/// `dart:math` içindeki `Random(seed)` çıktısının Dart sürümleri arasında aynı
/// kalacağı garanti edilmez. Simülasyon senaryolarının aynı tohumla her zaman
/// aynı girdileri üretmesi gerektiği için algoritma burada açıkça tanımlıdır.
class DeterministicRng {
  DeterministicRng(int seed) : _state = _scramble(seed);

  int _state;
  double? _spareGaussian;

  static int _scramble(int seed) {
    // splitmix32 benzeri karıştırma; sıfır durumundan kaçınır.
    var z = (seed + 0x9E3779B9) & 0xFFFFFFFF;
    z = ((z ^ (z >> 16)) * 0x85EBCA6B) & 0xFFFFFFFF;
    z = ((z ^ (z >> 13)) * 0xC2B2AE35) & 0xFFFFFFFF;
    z = (z ^ (z >> 16)) & 0xFFFFFFFF;
    return z == 0 ? 0x6D2B79F5 : z;
  }

  /// Metinden kararlı (platformdan bağımsız) 32 bit özet üretir (FNV-1a).
  static int stableHash(String text) {
    var h = 0x811C9DC5;
    for (final unit in text.codeUnits) {
      h ^= unit;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h;
  }

  int _next() {
    var x = _state;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    _state = x & 0xFFFFFFFF;
    return _state;
  }

  /// [0, 1) aralığında düzgün dağılımlı sayı.
  double nextDouble() => _next() / 4294967296.0;

  /// [min, max) aralığında düzgün dağılımlı sayı.
  double nextRange(double min, double max) => min + (max - min) * nextDouble();

  /// [0, max) aralığında tam sayı.
  int nextInt(int max) => (nextDouble() * max).floor();

  /// [probability] olasılıkla true döner.
  bool nextBool(double probability) => nextDouble() < probability;

  /// Ortalaması 0, standart sapması [std] olan normal dağılımlı sayı
  /// (Box–Muller).
  double nextGaussian([double std = 1.0]) {
    final spare = _spareGaussian;
    if (spare != null) {
      _spareGaussian = null;
      return spare * std;
    }
    var u1 = nextDouble();
    if (u1 < 1e-12) u1 = 1e-12;
    final u2 = nextDouble();
    final mag = math.sqrt(-2.0 * math.log(u1));
    _spareGaussian = mag * math.sin(2 * math.pi * u2);
    return mag * math.cos(2 * math.pi * u2) * std;
  }

  /// Bu üreteçten bağımsız, [key] ile ayrışan yeni bir alt akış üretir.
  /// Bir sensörün açılıp kapanması diğer sensörlerin gürültü dizisini
  /// değiştirmesin diye her sensör kendi alt akışını kullanır.
  static DeterministicRng forStream(int seed, String key) =>
      DeterministicRng(seed ^ stableHash(key));
}

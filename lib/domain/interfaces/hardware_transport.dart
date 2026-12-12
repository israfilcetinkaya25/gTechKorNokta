/// Harici sensör düğümüne giden taşıma katmanı (BLE, Wi-Fi, USB seri...).
///
/// Taşıma yalnızca METİN SATIRLARI taşır; satırların anlamı
/// `HardwareProtocol` tarafından çözülür. Bu sürümde gerçek bir taşıma
/// uygulaması yoktur: yalnızca sahte (yazılımsal) düğüm vardır.
abstract interface class HardwareTransport {
  /// Arayüzde gösterilen kısa ad.
  String get name;

  /// Veri fiziksel bir donanımdan gelmiyorsa true (sahte düğüm).
  bool get isSynthetic;

  bool get isConnected;

  Future<void> connect();

  Future<void> disconnect();

  /// Son çağrıdan beri alınan tam satırlar (satır sonu olmadan). Veri
  /// gelmediyse boş liste döner; bu "hedef yok" anlamına gelmez.
  List<String> readLines(double sessionTime);

  String? get lastError;
}

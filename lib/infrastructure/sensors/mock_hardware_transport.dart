import 'dart:math' as math;

import '../../domain/algorithms/hardware_protocol.dart';
import '../../domain/interfaces/hardware_transport.dart';
import '../../domain/interfaces/sensor_provider.dart';

/// SAHTE DONANIM: gerçek bir kart yoktur.
///
/// Simülasyonun ürettiği sensör çerçevelerini harici donanım satır
/// protokolüne çevirip geri verir; böylece protokol, sağlama toplamı, saat
/// eşitleme ve hata sayaçları gerçek donanım olmadan uçtan uca denenir.
/// Düğüm saati oturum saatinden [bootTime] kadar ileridedir. [faultRate]
/// sıfırdan büyükse satırların o oranı kasıtlı olarak bozulur (tohumlu,
/// tekrarlanabilir).
class MockHardwareTransport implements HardwareTransport {
  MockHardwareTransport(
    this.inner, {
    this.faultRate = 0,
    int seed = 14,
    this.bootTime = 100,
  }) : _rng = math.Random(seed);

  static const String nodeName = 'mock-node';
  static const String firmwareName = '0.0.0-mock';

  /// Arayüzdeki "hat hatası" anahtarının kullandığı oran.
  static const double demoFaultRate = 0.05;

  final SensorProvider inner;
  final double faultRate;
  final double bootTime;
  final math.Random _rng;
  bool _connected = false;
  bool _helloSent = false;

  @override
  String get name => 'mock';

  @override
  bool get isSynthetic => true;

  @override
  bool get isConnected => _connected;

  @override
  String? get lastError => null;

  @override
  Future<void> connect() async {
    _connected = true;
    _helloSent = false;
    await inner.start();
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    await inner.stop();
  }

  @override
  List<String> readLines(double sessionTime) {
    if (!_connected) return const [];
    final out = <String>[];
    if (!_helloSent) {
      _helloSent = true;
      out.add(
        HardwareProtocol.encodeHello(
          HardwareHello(
            node: nodeName,
            firmware: firmwareName,
            nodeTime: sessionTime + bootTime,
            sensorIds: [for (final s in inner.sensors) s.id],
          ),
        ),
      );
    }
    for (final f in inner.poll(sessionTime)) {
      final line = HardwareProtocol.encodeFrame(
        f,
        nodeTime: f.timestamp + bootTime,
      );
      if (faultRate <= 0 || _rng.nextDouble() >= faultRate) {
        out.add(line);
        continue;
      }
      switch (_rng.nextInt(4)) {
        case 0: // bir karakter bozulur → sağlama toplamı tutmaz
          final i = line.length ~/ 2;
          final c = line[i] == '7' ? '8' : '7';
          out.add(line.replaceRange(i, i + 1, c));
        case 1: // satır kaybolur → sıra numarası boşluğu
          break;
        case 2: // satır yarıda kesilir
          out.add(line.substring(0, line.length ~/ 2));
        default: // satır iki kez gelir → ikincisi sıra dışı
          out
            ..add(line)
            ..add(line);
      }
    }
    return out;
  }
}

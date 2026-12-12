import 'dart:convert';

import '../models/enums.dart';
import '../models/measurements.dart';

/// Bir satırın reddedilme nedeni.
enum HardwareLineError {
  /// `$` ile başlamıyor, `*HH` ile bitmiyor veya alanları eksik.
  malformed,
  tooLong,
  badChecksum,
  badVersion,
  unknownType,

  /// JSON bozuk ya da zorunlu alan eksik / yanlış türde.
  badPayload,

  /// El sıkışma (H satırı) gelmeden çerçeve geldi; saat eşitlenemez.
  noHandshake,

  /// Çerçevenin sensör kimliği araç profilinde yok.
  unknownSensor,

  /// Sensör türü profildeki türle uyuşmuyor.
  typeMismatch,

  /// Sıra numarası bir öncekinden büyük değil (yinelenen ya da geç satır).
  outOfOrder,

  /// Zaman damgası sonlu değil, gelecekte ya da çok eski.
  badTimestamp,
}

sealed class HardwareMessage {
  const HardwareMessage();
}

/// El sıkışma: düğüm kendini tanıtır ve kendi saatini bildirir.
class HardwareHello extends HardwareMessage {
  const HardwareHello({
    required this.node,
    required this.nodeTime,
    this.firmware,
    this.sensorIds = const [],
  });

  final String node;
  final String? firmware;

  /// Satır gönderilirken düğümün saati (s, düğüm açılışından beri).
  final double nodeTime;
  final List<String> sensorIds;
}

/// Tek sensörün tek ölçüm anı. Zaman damgası DÜĞÜM saatindedir.
class HardwareFrame extends HardwareMessage {
  const HardwareFrame({
    required this.sensorId,
    required this.sensorType,
    required this.nodeTime,
    required this.seq,
    required this.measurements,
    this.status = FrameStatus.ok,
  });

  final String sensorId;
  final SensorType sensorType;
  final double nodeTime;
  final int seq;
  final FrameStatus status;
  final List<SensorMeasurement> measurements;
}

class HardwareParseResult {
  const HardwareParseResult.ok(HardwareMessage this.message) : error = null;
  const HardwareParseResult.fail(HardwareLineError this.error) : message = null;

  final HardwareMessage? message;
  final HardwareLineError? error;
}

/// G-TECH harici donanım satır protokolü, sürüm 1.
///
/// Her satır: `$GT1,<tür>,<JSON>*HH`
///  - `GT1`: protokol adı ve sürümü,
///  - tür: `H` (el sıkışma) veya `F` (sensör çerçevesi),
///  - `HH`: `$` ile son `*` arasındaki UTF-8 baytlarının XOR'u (iki haneli
///    büyük harf onaltılık).
/// Birimler SI'dır. Ayrıntı: docs/SENSOR_PROTOCOL.md.
abstract final class HardwareProtocol {
  static const int version = 1;
  static const String prefix = 'GT';

  /// Bundan uzun satırlar çözülmeden reddedilir (karakter).
  static const int maxLineLength = 32768;

  static String checksum(String body) {
    var x = 0;
    for (final b in utf8.encode(body)) {
      x ^= b;
    }
    return x.toRadixString(16).toUpperCase().padLeft(2, '0');
  }

  static String _line(String type, Map<String, dynamic> payload) {
    final body = '$prefix$version,$type,${jsonEncode(payload)}';
    return '\$$body*${checksum(body)}';
  }

  static String encodeHello(HardwareHello h) => _line('H', {
    'node': h.node,
    if (h.firmware != null) 'fw': h.firmware,
    't': h.nodeTime,
    'sensors': h.sensorIds,
  });

  /// [nodeTime]: ölçüm anı, düğüm saatinde.
  static String encodeFrame(SensorFrame f, {required double nodeTime}) =>
      _line('F', {
        'id': f.sensorId,
        'ty': f.sensorType.name,
        't': nodeTime,
        'n': f.seq,
        'st': f.status.name,
        'm': [for (final m in f.measurements) m.toJson()],
      });

  static HardwareParseResult parse(String raw) {
    const fail = HardwareParseResult.fail;
    final line = raw.trim();
    if (line.length > maxLineLength) return fail(HardwareLineError.tooLong);
    final star = line.lastIndexOf('*');
    if (!line.startsWith(r'$') || star < 0 || star != line.length - 3) {
      return fail(HardwareLineError.malformed);
    }
    final body = line.substring(1, star);
    if (checksum(body) != line.substring(star + 1).toUpperCase()) {
      return fail(HardwareLineError.badChecksum);
    }
    final c1 = body.indexOf(',');
    final c2 = c1 < 0 ? -1 : body.indexOf(',', c1 + 1);
    if (c2 < 0) return fail(HardwareLineError.malformed);
    final head = body.substring(0, c1);
    if (!head.startsWith(prefix)) return fail(HardwareLineError.malformed);
    if (head != '$prefix$version') return fail(HardwareLineError.badVersion);
    final type = body.substring(c1 + 1, c2);
    if (type != 'H' && type != 'F') return fail(HardwareLineError.unknownType);
    try {
      final j = jsonDecode(body.substring(c2 + 1)) as Map<String, dynamic>;
      final t = (j['t'] as num).toDouble();
      if (type == 'H') {
        return HardwareParseResult.ok(
          HardwareHello(
            node: j['node'] as String,
            firmware: j['fw'] as String?,
            nodeTime: t,
            sensorIds: [
              for (final s in j['sensors'] as List<dynamic>? ?? const [])
                s as String,
            ],
          ),
        );
      }
      // Bilinmeyen tür ya da durum varsayılana çevrilmez, reddedilir.
      final type0 = SensorType.values.asNameMap()[j['ty']];
      final status = j['st'] == null
          ? FrameStatus.ok
          : FrameStatus.values.asNameMap()[j['st']];
      final seq = j['n'];
      if (type0 == null || status == null || seq is! int || seq < 0) {
        return fail(HardwareLineError.badPayload);
      }
      return HardwareParseResult.ok(
        HardwareFrame(
          sensorId: j['id'] as String,
          sensorType: type0,
          nodeTime: t,
          seq: seq,
          status: status,
          measurements: [
            for (final m in j['m'] as List<dynamic>)
              SensorMeasurement.fromJson(m as Map<String, dynamic>),
          ],
        ),
      );
    } catch (_) {
      return fail(HardwareLineError.badPayload);
    }
  }
}

/// Bağlantının anlık durumu ve sayaçları (arayüz için değişmez kopya).
class HardwareLinkStatus {
  const HardwareLinkStatus({
    required this.transportName,
    required this.synthetic,
    required this.connected,
    this.node,
    this.firmware,
    this.clockOffset,
    this.announcedSensors = const [],
    this.linesReceived = 0,
    this.framesAccepted = 0,
    this.linesRejected = 0,
    this.rejectedBy = const {},
    this.framesLost = 0,
    this.lastError,
    this.lastErrorAt,
    this.lastFrameAt,
    this.transportError,
  });

  final String transportName;

  /// Sahte düğüm mü (veri fiziksel donanımdan gelmiyor).
  final bool synthetic;
  final bool connected;

  /// El sıkışma gelene kadar null.
  final String? node;
  final String? firmware;

  /// Oturum saati − düğüm saati (s); el sıkışma gelene kadar null.
  final double? clockOffset;
  final List<String> announcedSensors;
  final int linesReceived;
  final int framesAccepted;
  final int linesRejected;
  final Map<HardwareLineError, int> rejectedBy;

  /// Sıra numarası boşluklarından sayılan kayıp çerçeveler.
  final int framesLost;
  final HardwareLineError? lastError;
  final double? lastErrorAt;
  final double? lastFrameAt;
  final String? transportError;

  bool get handshakeDone => clockOffset != null;
}

/// Alınan satırları doğrulayıp ortak `SensorFrame` sözleşmesine çevirir.
///
/// Saat eşitleme: el sıkışmadaki düğüm saati ile alındığı oturum anı
/// arasındaki fark sabit kayma olarak kullanılır (iletim gecikmesi ve saat
/// sürüklenmesi düzeltilmez).
class HardwareLinkDecoder {
  HardwareLinkDecoder({
    required Map<String, SensorType> sensors,
    required this.source,
  }) : _sensors = Map.unmodifiable(sensors);

  /// Zaman damgası alım anından en çok bu kadar ileride olabilir (s).
  static const double maxFutureSkew = 0.5;

  /// Bundan eski çerçeveler kullanılmaz (s).
  static const double maxAge = 5;

  final Map<String, SensorType> _sensors;

  /// Üretilen çerçevelere yazılacak veri kaynağı.
  final DataSource source;

  final Map<String, int> _lastSeq = {};
  final Map<HardwareLineError, int> _rejectedBy = {};
  String? _node;
  String? _firmware;
  double? _offset;
  List<String> _announced = const [];
  int _lines = 0;
  int _accepted = 0;
  int _rejected = 0;
  int _lost = 0;
  HardwareLineError? _lastError;
  double? _lastErrorAt;
  double? _lastFrameAt;

  /// Geçerli bir çerçeve satırıysa çerçeveyi, değilse null döndürür.
  SensorFrame? accept(String line, double now) {
    _lines++;
    final r = HardwareProtocol.parse(line);
    final msg = r.message;
    if (msg == null) return _reject(r.error!, now);
    switch (msg) {
      case HardwareHello():
        if (!msg.nodeTime.isFinite) {
          return _reject(HardwareLineError.badTimestamp, now);
        }
        // Yeni el sıkışma düğümün yeniden başladığı anlamına gelebilir:
        // saat kayması ve sıra numaraları sıfırlanır.
        _node = msg.node;
        _firmware = msg.firmware;
        _offset = now - msg.nodeTime;
        _announced = List.unmodifiable(msg.sensorIds);
        _lastSeq.clear();
        return null;
      case HardwareFrame():
        final offset = _offset;
        if (offset == null) return _reject(HardwareLineError.noHandshake, now);
        final type = _sensors[msg.sensorId];
        if (type == null) return _reject(HardwareLineError.unknownSensor, now);
        if (type != msg.sensorType) {
          return _reject(HardwareLineError.typeMismatch, now);
        }
        final t = msg.nodeTime + offset;
        if (!t.isFinite || t > now + maxFutureSkew || t < now - maxAge) {
          return _reject(HardwareLineError.badTimestamp, now);
        }
        final last = _lastSeq[msg.sensorId];
        if (last != null && msg.seq <= last) {
          return _reject(HardwareLineError.outOfOrder, now);
        }
        if (last != null) _lost += msg.seq - last - 1;
        _lastSeq[msg.sensorId] = msg.seq;
        _accepted++;
        _lastFrameAt = now;
        return SensorFrame(
          sensorId: msg.sensorId,
          sensorType: msg.sensorType,
          source: source,
          timestamp: t,
          seq: msg.seq,
          status: msg.status,
          measurements: msg.measurements,
        );
    }
  }

  Null _reject(HardwareLineError e, double now) {
    _rejected++;
    _rejectedBy[e] = (_rejectedBy[e] ?? 0) + 1;
    _lastError = e;
    _lastErrorAt = now;
    return null;
  }

  HardwareLinkStatus status({
    required String transportName,
    required bool connected,
    String? transportError,
  }) => HardwareLinkStatus(
    transportName: transportName,
    synthetic: source.isSynthetic,
    connected: connected,
    node: _node,
    firmware: _firmware,
    clockOffset: _offset,
    announcedSensors: _announced,
    linesReceived: _lines,
    framesAccepted: _accepted,
    linesRejected: _rejected,
    rejectedBy: Map.unmodifiable(_rejectedBy),
    framesLost: _lost,
    lastError: _lastError,
    lastErrorAt: _lastErrorAt,
    lastFrameAt: _lastFrameAt,
    transportError: transportError,
  );
}

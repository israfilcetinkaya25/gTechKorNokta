import 'enums.dart';

/// Risk sonucunun nedeni. Metne çevirme işi arayüz katmanında yapılır; risk
/// motoru yalnızca kod üretir.
enum RiskReason {
  /// Hedef kör nokta bölgesinin içinde.
  inBlindSpot,

  /// Hedef kör nokta bölgesinde ve araca yaklaşıyor.
  approachingInBlindSpot,

  /// Sinyal verilen/dönülen tarafta hedef var.
  maneuverTowardObject,

  /// Tahmini dönüş (süpürme) alanı hedefin tahmini konumuyla kesişiyor.
  turnPathConflict,

  /// Geri manevra yolu üzerinde hedef var.
  reversePathConflict,

  /// Mevcut hareketler sürerse çarpışma geometrisi oluşuyor.
  collisionCourse,

  /// Hedef araca çok yakın.
  closeProximity,

  /// Araç dururken yakın çevrede korunmasız yol kullanıcısı var.
  moveOffProximity,

  /// Hedef uyarı bölgesinde.
  inWarningZone,

  /// Takip güveni düşük.
  lowConfidence,

  /// Konum ölçüme değil tahmine dayanıyor.
  predictedOnly,

  /// Mesafe ölçüm değil monoküler tahmin.
  estimatedRange,

  /// Bölgeyi izleyen sensör arızalı veya bağlantısı kesik.
  sensorFault,

  /// Değerlendirme için yeterli veri yok.
  insufficientData,
}

/// Tek bir hedef (veya bir bölgenin sensör durumu) için risk değerlendirmesi.
class RiskAssessment {
  const RiskAssessment({
    required this.timestamp,
    required this.level,
    required this.side,
    required this.reasons,
    required this.synthetic,
    this.trackId,
    this.objectClass = ObjectClass.unknown,
    this.ttc,
    this.minDistance,
    this.timeOfMinDistance,
    this.currentDistance,
    this.closingSpeed,
    this.zoneIds = const [],
    this.confidence = 1,
  });

  final double timestamp;
  final RiskLevel level;
  final ZoneSide side;
  final List<RiskReason> reasons;
  final bool synthetic;

  /// İlgili takip; bölge düzeyindeki (sensör arızası gibi) sonuçlarda null.
  final int? trackId;
  final ObjectClass objectClass;

  /// Çarpışmaya kalan süre (s). Yalnızca tahmin ufku içinde geçerli bir
  /// çarpışma geometrisi bulunduğunda doludur.
  final double? ttc;

  /// Tahmin ufkunda gövdeler arası en küçük mesafe (m).
  final double? minDistance;

  /// En küçük mesafeye ulaşılan an (şimdiden itibaren s).
  final double? timeOfMinDistance;

  /// Şu anki gövdeler arası mesafe (m).
  final double? currentDistance;

  /// Yaklaşma hızı (m/s); uzaklaşıyorsa negatif.
  final double? closingSpeed;
  final List<String> zoneIds;

  /// Değerlendirmenin dayandığı verinin güveni (0–1).
  final double confidence;

  RiskReason? get primaryReason => reasons.isEmpty ? null : reasons.first;
}

/// Bir andaki bütün risk değerlendirmelerinin özeti.
class RiskSummary {
  const RiskSummary({
    required this.timestamp,
    required this.overall,
    required this.bySide,
    required this.assessments,
  });

  factory RiskSummary.empty([double timestamp = 0]) => RiskSummary(
    timestamp: timestamp,
    overall: RiskLevel.none,
    bySide: const {},
    assessments: const [],
  );

  final double timestamp;
  final RiskLevel overall;
  final Map<ZoneSide, RiskLevel> bySide;

  /// Önceliğe göre sıralı (en yüksek risk başta).
  final List<RiskAssessment> assessments;

  RiskLevel levelFor(ZoneSide side) => bySide[side] ?? RiskLevel.none;

  RiskAssessment? assessmentForTrack(int trackId) {
    for (final a in assessments) {
      if (a.trackId == trackId) return a;
    }
    return null;
  }

  /// Bir tarafın en öncelikli değerlendirmesi.
  RiskAssessment? topFor(ZoneSide side) {
    for (final a in assessments) {
      if (a.side == side) return a;
    }
    return null;
  }
}

/// Risk motorunun ayarlanabilir eşikleri.
///
/// UYARI: Varsayılan değerler DENEYSELDİR; saha verisiyle doğrulanmamıştır
/// ve herhangi bir düzenlemeye (ör. UNECE R151/R159) uygunluk iddiası
/// taşımaz.
class RiskConfig {
  const RiskConfig({
    this.predictionHorizon = 4.0,
    this.predictionStep = 0.1,
    this.ttcCritical = 1.5,
    this.ttcHigh = 3.0,
    this.ttcMedium = 4.0,
    this.criticalDistance = 0.4,
    this.highDistance = 1.0,
    this.proximityDistance = 1.5,
    this.approachSpeedThreshold = 0.5,
    this.collisionMargin = 0.15,
    this.minTrackConfidence = 0.35,
    this.egoMovingSpeed = 0.5,
    this.maxPathPositionStd = 0.6,
    this.maxPathVelocityStd = 1.5,
    this.minHitsForPath = 5,
    this.lowSpeedManeuver = 2.5,
  });

  factory RiskConfig.fromJson(Map<String, dynamic> j) {
    const d = RiskConfig();
    double v(String k, double def) => (j[k] as num?)?.toDouble() ?? def;
    return RiskConfig(
      predictionHorizon: v('predictionHorizon', d.predictionHorizon),
      predictionStep: v('predictionStep', d.predictionStep),
      ttcCritical: v('ttcCritical', d.ttcCritical),
      ttcHigh: v('ttcHigh', d.ttcHigh),
      ttcMedium: v('ttcMedium', d.ttcMedium),
      criticalDistance: v('criticalDistance', d.criticalDistance),
      highDistance: v('highDistance', d.highDistance),
      proximityDistance: v('proximityDistance', d.proximityDistance),
      approachSpeedThreshold: v(
        'approachSpeedThreshold',
        d.approachSpeedThreshold,
      ),
      collisionMargin: v('collisionMargin', d.collisionMargin),
      minTrackConfidence: v('minTrackConfidence', d.minTrackConfidence),
      egoMovingSpeed: v('egoMovingSpeed', d.egoMovingSpeed),
      maxPathPositionStd: v('maxPathPositionStd', d.maxPathPositionStd),
      maxPathVelocityStd: v('maxPathVelocityStd', d.maxPathVelocityStd),
      minHitsForPath:
          (j['minHitsForPath'] as num?)?.toInt() ?? d.minHitsForPath,
      lowSpeedManeuver: v('lowSpeedManeuver', d.lowSpeedManeuver),
    );
  }

  /// Hareket tahmini ufku (s).
  final double predictionHorizon;
  final double predictionStep;

  /// Bu sürelerin altındaki TTC ilgili seviyeyi tetikler (s).
  final double ttcCritical;
  final double ttcHigh;
  final double ttcMedium;

  /// Tahmini en küçük mesafe eşikleri (m).
  final double criticalDistance;
  final double highDistance;

  /// Şu anki mesafe bu değerin altındaysa yakınlık uyarısı (m).
  final double proximityDistance;

  /// Hedefin "yaklaşıyor" sayılması için gereken yaklaşma hızı (m/s).
  final double approachSpeedThreshold;

  /// Gövdeler bu mesafeden yakınsa çarpışma geometrisi kabul edilir (m).
  final double collisionMargin;

  /// Bu güvenin altındaki takipler en fazla düşük risk üretir.
  final double minTrackConfidence;

  /// Aracın "hareket ediyor" sayıldığı hız (m/s).
  final double egoMovingSpeed;

  /// Konum belirsizliği bu değeri aşan hedeflerde yol kesişimi sonuçları
  /// orta riskle sınırlandırılır (m).
  final double maxPathPositionStd;

  /// Hız belirsizliği bu değeri aşan hedeflerde yol kesişimi sonuçları
  /// orta riskle sınırlandırılır (m/s).
  final double maxPathVelocityStd;

  /// Yol kesişimi sonuçlarının yüksek/kritik olabilmesi için gereken en az
  /// ölçüm sayısı.
  final int minHitsForPath;

  /// Bu hızın altı "düşük hızlı manevra" kabul edilir (m/s).
  final double lowSpeedManeuver;

  RiskConfig copyWith({
    double? ttcCritical,
    double? ttcHigh,
    double? ttcMedium,
    double? criticalDistance,
    double? highDistance,
    double? proximityDistance,
    double? predictionHorizon,
  }) => RiskConfig(
    predictionHorizon: predictionHorizon ?? this.predictionHorizon,
    predictionStep: predictionStep,
    ttcCritical: ttcCritical ?? this.ttcCritical,
    ttcHigh: ttcHigh ?? this.ttcHigh,
    ttcMedium: ttcMedium ?? this.ttcMedium,
    criticalDistance: criticalDistance ?? this.criticalDistance,
    highDistance: highDistance ?? this.highDistance,
    proximityDistance: proximityDistance ?? this.proximityDistance,
    approachSpeedThreshold: approachSpeedThreshold,
    collisionMargin: collisionMargin,
    minTrackConfidence: minTrackConfidence,
    egoMovingSpeed: egoMovingSpeed,
    maxPathPositionStd: maxPathPositionStd,
    maxPathVelocityStd: maxPathVelocityStd,
    minHitsForPath: minHitsForPath,
    lowSpeedManeuver: lowSpeedManeuver,
  );

  Map<String, dynamic> toJson() => {
    'predictionHorizon': predictionHorizon,
    'predictionStep': predictionStep,
    'ttcCritical': ttcCritical,
    'ttcHigh': ttcHigh,
    'ttcMedium': ttcMedium,
    'criticalDistance': criticalDistance,
    'highDistance': highDistance,
    'proximityDistance': proximityDistance,
    'approachSpeedThreshold': approachSpeedThreshold,
    'collisionMargin': collisionMargin,
    'minTrackConfidence': minTrackConfidence,
    'egoMovingSpeed': egoMovingSpeed,
    'maxPathPositionStd': maxPathPositionStd,
    'maxPathVelocityStd': maxPathVelocityStd,
    'minHitsForPath': minHitsForPath,
    'lowSpeedManeuver': lowSpeedManeuver,
  };
}

/// Kullanıcıya iletilen uyarı olayı.
class AlertEvent {
  const AlertEvent({
    required this.id,
    required this.wallTime,
    required this.sessionTime,
    required this.level,
    required this.side,
    required this.reason,
    required this.synthetic,
    required this.channels,
    this.objectClass = ObjectClass.unknown,
    this.trackId,
    this.ttc,
    this.distance,
    this.sessionId,
  });

  factory AlertEvent.fromJson(Map<String, dynamic> j) => AlertEvent(
    id: j['id'] as String,
    wallTime: DateTime.fromMillisecondsSinceEpoch(j['wallTimeMs'] as int),
    sessionTime: (j['sessionTime'] as num).toDouble(),
    level: enumByName(RiskLevel.values, j['level'], RiskLevel.none),
    side: enumByName(ZoneSide.values, j['side'], ZoneSide.left),
    reason: enumByName(
      RiskReason.values,
      j['reason'],
      RiskReason.insufficientData,
    ),
    synthetic: j['synthetic'] as bool? ?? true,
    channels: (j['channels'] as List<dynamic>? ?? const [])
        .map(
          (e) => enumByName(AlertChannelType.values, e, AlertChannelType.log),
        )
        .toSet(),
    objectClass: enumByName(
      ObjectClass.values,
      j['objectClass'],
      ObjectClass.unknown,
    ),
    trackId: (j['trackId'] as num?)?.toInt(),
    ttc: (j['ttc'] as num?)?.toDouble(),
    distance: (j['distance'] as num?)?.toDouble(),
    sessionId: j['sessionId'] as String?,
  );

  final String id;
  final DateTime wallTime;
  final double sessionTime;
  final RiskLevel level;
  final ZoneSide side;
  final RiskReason reason;

  /// Uyarı simülasyon verisinden mi doğdu. Gerçek ve simüle uyarılar
  /// arayüzde ve kayıtlarda ayrı gösterilir.
  final bool synthetic;

  /// Uyarının gerçekten iletildiği kanallar.
  final Set<AlertChannelType> channels;
  final ObjectClass objectClass;
  final int? trackId;
  final double? ttc;
  final double? distance;
  final String? sessionId;

  Map<String, dynamic> toJson() => {
    'id': id,
    'wallTimeMs': wallTime.millisecondsSinceEpoch,
    'sessionTime': sessionTime,
    'level': level.name,
    'side': side.name,
    'reason': reason.name,
    'synthetic': synthetic,
    'channels': channels.map((c) => c.name).toList(),
    'objectClass': objectClass.name,
    'trackId': trackId,
    'ttc': ttc,
    'distance': distance,
    'sessionId': sessionId,
  };
}

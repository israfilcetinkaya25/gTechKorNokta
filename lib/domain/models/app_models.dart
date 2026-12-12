import '../../core/math/vec3.dart';
import 'enums.dart';
import 'risk.dart';
import 'sensor.dart';
import 'vehicle.dart';

/// Uygulama ayarları. Yerel veri tabanında tek kayıt olarak saklanır.
class AppSettings {
  const AppSettings({
    this.themeMode = 'system',
    this.localeCode = 'tr',
    this.onboardingDone = false,
    this.activeProfileId,
    this.operatingMode = OperatingMode.fullSimulation,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.speechEnabled = true,
    this.minimumAlertLevel = RiskLevel.medium,
    this.riskConfig = const RiskConfig(),
    this.performanceMode = false,
    this.showCoverage = false,
    this.showRawPoints = false,
    this.cameraEnabled = false,
    this.cameraConfidenceThreshold = 0.5,
    this.cameraResolution = 'medium',
    this.aiMaxFps = 8,
    this.retentionDays = 30,
    this.recordSessions = false,
    this.mockHardwareEnabled = false,
    this.mockHardwareFaults = false,
    this.speedUnitKmh = true,
  });

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    const d = AppSettings();
    return AppSettings(
      themeMode: j['themeMode'] as String? ?? d.themeMode,
      localeCode: j['localeCode'] as String? ?? d.localeCode,
      onboardingDone: j['onboardingDone'] as bool? ?? d.onboardingDone,
      activeProfileId: j['activeProfileId'] as String?,
      operatingMode: enumByName(
        OperatingMode.values,
        j['operatingMode'],
        d.operatingMode,
      ),
      soundEnabled: j['soundEnabled'] as bool? ?? d.soundEnabled,
      vibrationEnabled: j['vibrationEnabled'] as bool? ?? d.vibrationEnabled,
      speechEnabled: j['speechEnabled'] as bool? ?? d.speechEnabled,
      minimumAlertLevel: enumByName(
        RiskLevel.values,
        j['minimumAlertLevel'],
        d.minimumAlertLevel,
      ),
      riskConfig: j['riskConfig'] == null
          ? d.riskConfig
          : RiskConfig.fromJson(j['riskConfig'] as Map<String, dynamic>),
      performanceMode: j['performanceMode'] as bool? ?? d.performanceMode,
      showCoverage: j['showCoverage'] as bool? ?? d.showCoverage,
      showRawPoints: j['showRawPoints'] as bool? ?? d.showRawPoints,
      cameraEnabled: j['cameraEnabled'] as bool? ?? d.cameraEnabled,
      cameraConfidenceThreshold:
          (j['cameraConfidenceThreshold'] as num?)?.toDouble() ??
          d.cameraConfidenceThreshold,
      cameraResolution: j['cameraResolution'] as String? ?? d.cameraResolution,
      aiMaxFps: (j['aiMaxFps'] as num?)?.toInt() ?? d.aiMaxFps,
      retentionDays: (j['retentionDays'] as num?)?.toInt() ?? d.retentionDays,
      recordSessions: j['recordSessions'] as bool? ?? d.recordSessions,
      mockHardwareEnabled:
          j['mockHardwareEnabled'] as bool? ?? d.mockHardwareEnabled,
      mockHardwareFaults:
          j['mockHardwareFaults'] as bool? ?? d.mockHardwareFaults,
      speedUnitKmh: j['speedUnitKmh'] as bool? ?? d.speedUnitKmh,
    );
  }

  /// 'system', 'light' veya 'dark'.
  final String themeMode;

  /// 'tr' veya 'en'.
  final String localeCode;
  final bool onboardingDone;
  final String? activeProfileId;
  final OperatingMode operatingMode;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final bool speechEnabled;
  final RiskLevel minimumAlertLevel;
  final RiskConfig riskConfig;

  /// Düşük donanımlı cihazlar için: daha düşük işlem sıklığı ve sade çizim.
  final bool performanceMode;
  final bool showCoverage;
  final bool showRawPoints;

  /// Kamera algılamalarının gösterileceği en düşük güven skoru (0–1).
  /// Telefon/hibrit modunda kamera ile nesne algılama kullanılsın mı.
  /// Varsayılan kapalıdır; kullanıcı kamera ekranından açar.
  final bool cameraEnabled;
  final double cameraConfidenceThreshold;

  /// 'low', 'medium' veya 'high'.
  final String cameraResolution;

  /// Yapay zekâ çıkarımının saniyedeki en yüksek sayısı.
  final int aiMaxFps;

  /// Kayıtların saklanacağı gün sayısı (0: süresiz).
  final int retentionDays;

  /// Oturumların sensör verisi yeniden oynatma için kaydedilsin mi.
  final bool recordSessions;

  /// Simülasyon verisini sahte donanım düğümü (satır protokolü) üzerinden
  /// geçir. Gerçek donanım bağlantısı değildir.
  final bool mockHardwareEnabled;

  /// Sahte düğümde kasıtlı hat hatası üret (protokol denemesi için).
  final bool mockHardwareFaults;
  final bool speedUnitKmh;

  AppSettings copyWith({
    String? themeMode,
    String? localeCode,
    bool? onboardingDone,
    String? activeProfileId,
    OperatingMode? operatingMode,
    bool? soundEnabled,
    bool? vibrationEnabled,
    bool? speechEnabled,
    RiskLevel? minimumAlertLevel,
    RiskConfig? riskConfig,
    bool? performanceMode,
    bool? showCoverage,
    bool? showRawPoints,
    bool? cameraEnabled,
    double? cameraConfidenceThreshold,
    String? cameraResolution,
    int? aiMaxFps,
    int? retentionDays,
    bool? recordSessions,
    bool? mockHardwareEnabled,
    bool? mockHardwareFaults,
    bool? speedUnitKmh,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    localeCode: localeCode ?? this.localeCode,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    activeProfileId: activeProfileId ?? this.activeProfileId,
    operatingMode: operatingMode ?? this.operatingMode,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    speechEnabled: speechEnabled ?? this.speechEnabled,
    minimumAlertLevel: minimumAlertLevel ?? this.minimumAlertLevel,
    riskConfig: riskConfig ?? this.riskConfig,
    performanceMode: performanceMode ?? this.performanceMode,
    showCoverage: showCoverage ?? this.showCoverage,
    showRawPoints: showRawPoints ?? this.showRawPoints,
    cameraEnabled: cameraEnabled ?? this.cameraEnabled,
    cameraConfidenceThreshold:
        cameraConfidenceThreshold ?? this.cameraConfidenceThreshold,
    cameraResolution: cameraResolution ?? this.cameraResolution,
    aiMaxFps: aiMaxFps ?? this.aiMaxFps,
    retentionDays: retentionDays ?? this.retentionDays,
    recordSessions: recordSessions ?? this.recordSessions,
    mockHardwareEnabled: mockHardwareEnabled ?? this.mockHardwareEnabled,
    mockHardwareFaults: mockHardwareFaults ?? this.mockHardwareFaults,
    speedUnitKmh: speedUnitKmh ?? this.speedUnitKmh,
  );

  Map<String, dynamic> toJson() => {
    'themeMode': themeMode,
    'localeCode': localeCode,
    'onboardingDone': onboardingDone,
    'activeProfileId': activeProfileId,
    'operatingMode': operatingMode.name,
    'soundEnabled': soundEnabled,
    'vibrationEnabled': vibrationEnabled,
    'speechEnabled': speechEnabled,
    'minimumAlertLevel': minimumAlertLevel.name,
    'riskConfig': riskConfig.toJson(),
    'performanceMode': performanceMode,
    'showCoverage': showCoverage,
    'showRawPoints': showRawPoints,
    'cameraEnabled': cameraEnabled,
    'cameraConfidenceThreshold': cameraConfidenceThreshold,
    'cameraResolution': cameraResolution,
    'aiMaxFps': aiMaxFps,
    'retentionDays': retentionDays,
    'recordSessions': recordSessions,
    'mockHardwareEnabled': mockHardwareEnabled,
    'mockHardwareFaults': mockHardwareFaults,
    'speedUnitKmh': speedUnitKmh,
  };
}

/// Bir çalışma oturumunun özeti (simülasyon, telefon sensörleri, hibrit veya
/// kayıt oynatma).
/// Sürücü niyetindeki (sinyal, vites) değişiklik. Kayıt oynatmada risk
/// hesabının özgün oturumla aynı girdiyi alması için saklanır.
class IntentChange {
  const IntentChange({
    required this.time,
    required this.indicator,
    required this.gear,
  });

  factory IntentChange.fromJson(Map<String, dynamic> j) => IntentChange(
    time: (j['t'] as num).toDouble(),
    indicator: enumByName(
      TurnIndicator.values,
      j['indicator'],
      TurnIndicator.none,
    ),
    gear: enumByName(Gear.values, j['gear'], Gear.forward),
  );

  /// Oturum zamanı (s).
  final double time;
  final TurnIndicator indicator;
  final Gear gear;

  Map<String, dynamic> toJson() => {
    't': time,
    'indicator': indicator.name,
    'gear': gear.name,
  };
}

class SimulationSession {
  const SimulationSession({
    required this.id,
    required this.startedAt,
    required this.mode,
    required this.profileId,
    this.endedAt,
    this.scenarioId,
    this.duration = 0,
    this.frameCount = 0,
    this.alertCount = 0,
    this.maxLevel = RiskLevel.none,
    this.recorded = false,
    this.synthetic = true,
    this.seed,
    this.profile,
    this.intents = const [],
  });

  factory SimulationSession.fromJson(Map<String, dynamic> j) =>
      SimulationSession(
        id: j['id'] as String,
        startedAt: DateTime.fromMillisecondsSinceEpoch(j['startedAtMs'] as int),
        endedAt: j['endedAtMs'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(j['endedAtMs'] as int),
        mode: enumByName(
          OperatingMode.values,
          j['mode'],
          OperatingMode.fullSimulation,
        ),
        profileId: j['profileId'] as String? ?? '',
        scenarioId: j['scenarioId'] as String?,
        duration: (j['duration'] as num?)?.toDouble() ?? 0,
        frameCount: (j['frameCount'] as num?)?.toInt() ?? 0,
        alertCount: (j['alertCount'] as num?)?.toInt() ?? 0,
        maxLevel: enumByName(RiskLevel.values, j['maxLevel'], RiskLevel.none),
        recorded: j['recorded'] as bool? ?? false,
        synthetic: j['synthetic'] as bool? ?? true,
        seed: (j['seed'] as num?)?.toInt(),
        profile: j['profile'] == null
            ? null
            : VehicleProfile.fromJson(j['profile'] as Map<String, dynamic>),
        intents: [
          for (final e in j['intents'] as List<dynamic>? ?? const [])
            IntentChange.fromJson(e as Map<String, dynamic>),
        ],
      );

  final String id;
  final DateTime startedAt;
  final DateTime? endedAt;
  final OperatingMode mode;
  final String profileId;
  final String? scenarioId;

  /// Oturum süresi (s).
  final double duration;
  final int frameCount;
  final int alertCount;
  final RiskLevel maxLevel;

  /// Sensör çerçeveleri yeniden oynatma için kaydedildi mi.
  final bool recorded;

  /// Oturumdaki veriler tamamen sentetik mi.
  final bool synthetic;
  final int? seed;

  /// Oturumda kullanılan araç profilinin (sensör yerleşimi dahil) kopyası.
  /// Profil sonradan değişse veya silinse bile kayıt oynatılabilir. Eski
  /// kayıtlarda null olabilir.
  final VehicleProfile? profile;

  /// Sürücü niyeti değişiklikleri (yalnızca bilindiği modlarda).
  final List<IntentChange> intents;

  SimulationSession copyWith({
    DateTime? endedAt,
    double? duration,
    int? frameCount,
    int? alertCount,
    RiskLevel? maxLevel,
    bool? recorded,
    VehicleProfile? profile,
    List<IntentChange>? intents,
  }) => SimulationSession(
    id: id,
    startedAt: startedAt,
    endedAt: endedAt ?? this.endedAt,
    mode: mode,
    profileId: profileId,
    scenarioId: scenarioId,
    duration: duration ?? this.duration,
    frameCount: frameCount ?? this.frameCount,
    alertCount: alertCount ?? this.alertCount,
    maxLevel: maxLevel ?? this.maxLevel,
    recorded: recorded ?? this.recorded,
    synthetic: synthetic,
    seed: seed,
    profile: profile ?? this.profile,
    intents: intents ?? this.intents,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'startedAtMs': startedAt.millisecondsSinceEpoch,
    'endedAtMs': endedAt?.millisecondsSinceEpoch,
    'mode': mode.name,
    'profileId': profileId,
    'scenarioId': scenarioId,
    'duration': duration,
    'frameCount': frameCount,
    'alertCount': alertCount,
    'maxLevel': maxLevel.name,
    'recorded': recorded,
    'synthetic': synthetic,
    'seed': seed,
    if (profile != null) 'profile': profile!.toJson(),
    if (intents.isNotEmpty) 'intents': [for (final i in intents) i.toJson()],
  };
}

/// Saklanan test sonucu. [metrics], senaryo koşucusunun ürettiği ölçümlerin
/// JSON karşılığıdır; değerler uydurulmaz, ölçülemeyenler null kalır.
class TestResult {
  const TestResult({
    required this.id,
    required this.time,
    required this.scenarioId,
    required this.profileId,
    required this.vehicleType,
    required this.mode,
    required this.passed,
    required this.metrics,
    this.synthetic = true,
  });

  factory TestResult.fromJson(Map<String, dynamic> j) => TestResult(
    id: j['id'] as String,
    time: DateTime.fromMillisecondsSinceEpoch(j['timeMs'] as int),
    scenarioId: j['scenarioId'] as String,
    profileId: j['profileId'] as String,
    vehicleType: enumByName(
      VehicleType.values,
      j['vehicleType'],
      VehicleType.custom,
    ),
    mode: enumByName(
      OperatingMode.values,
      j['mode'],
      OperatingMode.fullSimulation,
    ),
    passed: j['passed'] as bool?,
    metrics: (j['metrics'] as Map).cast<String, dynamic>(),
    synthetic: j['synthetic'] as bool? ?? true,
  );

  final String id;
  final DateTime time;
  final String scenarioId;
  final String profileId;
  final VehicleType vehicleType;
  final OperatingMode mode;

  /// Beklenti karşılandı mı; senaryoda beklenti tanımlı değilse null.
  final bool? passed;
  final Map<String, dynamic> metrics;
  final bool synthetic;

  double? metric(String key) => (metrics[key] as num?)?.toDouble();

  Map<String, dynamic> toJson() => {
    'id': id,
    'timeMs': time.millisecondsSinceEpoch,
    'scenarioId': scenarioId,
    'profileId': profileId,
    'vehicleType': vehicleType.name,
    'mode': mode.name,
    'passed': passed,
    'metrics': metrics,
    'synthetic': synthetic,
  };
}

/// Telefonun araç içindeki montajına ve kameranın konumuna ait kalibrasyon.
///
/// Her değer yalnızca bir kalibrasyon adımı yapıldığında veya kullanıcı
/// girdiğinde dolar; yapılmadıysa null kalır ve yerine sayı uydurulmaz.
class CalibrationProfile {
  const CalibrationProfile({
    this.mountUp,
    this.gravity,
    this.gyroBias,
    this.mountCalibratedAt,
    this.mountForward,
    this.forwardCalibratedAt,
    this.cameraX,
    this.cameraY,
    this.cameraHeight,
    this.cameraYaw,
    this.cameraHorizontalFov,
    this.cameraSetAt,
  });

  factory CalibrationProfile.fromJson(Map<String, dynamic> j) {
    double? v(String k) => (j[k] as num?)?.toDouble();
    DateTime? t(String k) =>
        j[k] == null ? null : DateTime.fromMillisecondsSinceEpoch(j[k] as int);
    return CalibrationProfile(
      mountUp: vec3FromJson(j['mountUp']),
      gravity: v('gravity'),
      gyroBias: vec3FromJson(j['gyroBias']),
      mountCalibratedAt: t('mountCalibratedAtMs'),
      mountForward: vec3FromJson(j['mountForward']),
      forwardCalibratedAt: t('forwardCalibratedAtMs'),
      cameraX: v('cameraX'),
      cameraY: v('cameraY'),
      cameraHeight: v('cameraHeight'),
      cameraYaw: v('cameraYaw'),
      cameraHorizontalFov: v('cameraHorizontalFov'),
      cameraSetAt: t('cameraSetAtMs'),
    );
  }

  /// Cihaz eksenlerinde "yukarı" birim vektörü (araç dururken ölçülür).
  final Vec3? mountUp;

  /// Aynı ölçümdeki yer çekimi ivmesinin büyüklüğü (m/s²).
  final double? gravity;

  /// Dururken ölçülen jiroskop sapması (rad/s, cihaz eksenlerinde).
  final Vec3? gyroBias;
  final DateTime? mountCalibratedAt;

  /// Cihaz eksenlerinde aracın "ileri" birim vektörü (yatay). Düz
  /// hızlanma sırasında ölçülür; ölçülmediyse boyuna / yanal ivme
  /// hesaplanamaz.
  final Vec3? mountForward;
  final DateTime? forwardCalibratedAt;

  /// Kameranın araç çerçevesindeki konumu (m), bakış yönü (rad) ve yatay
  /// görüş açısı (rad). Kullanıcı girer; girilmediyse varsayım kullanılır
  /// ve arayüzde "varsayım" olarak gösterilir.
  final double? cameraX;
  final double? cameraY;
  final double? cameraHeight;
  final double? cameraYaw;
  final double? cameraHorizontalFov;
  final DateTime? cameraSetAt;

  /// Eğim ve jiroskop sapması ölçüldü mü.
  bool get hasMount => mountUp != null && gyroBias != null && gravity != null;

  /// Boyuna / yanal ivme hesaplanabilir mi.
  bool get hasForward => hasMount && mountForward != null;

  /// Kamera konumu kullanıcı tarafından girildi mi.
  bool get hasCamera =>
      cameraX != null &&
      cameraY != null &&
      cameraHeight != null &&
      cameraYaw != null &&
      cameraHorizontalFov != null;

  /// Telefon montajının durumu: yalnızca eğim ölçüldüyse "tahmini" (ileri
  /// yön bilinmiyor), ileri yön de ölçüldüyse "kalibre".
  CalibrationStatus get mountStatus => !hasMount
      ? CalibrationStatus.notCalibrated
      : hasForward
      ? CalibrationStatus.calibrated
      : CalibrationStatus.estimated;

  /// Kullanıcının girdiği kamera değerleri bir ölçüm yordamıyla
  /// doğrulanmadığı için "tahmini" sayılır.
  CalibrationStatus get cameraStatus =>
      hasCamera ? CalibrationStatus.estimated : CalibrationStatus.notCalibrated;

  CalibrationProfile withMount({
    required Vec3 up,
    required double gravity,
    required Vec3 gyroBias,
    required DateTime at,
  }) => CalibrationProfile(
    mountUp: up,
    gravity: gravity,
    gyroBias: gyroBias,
    mountCalibratedAt: at,
    // Telefonun duruşu değişmiş olabilir; eski ileri yön geçersizdir.
    cameraX: cameraX,
    cameraY: cameraY,
    cameraHeight: cameraHeight,
    cameraYaw: cameraYaw,
    cameraHorizontalFov: cameraHorizontalFov,
    cameraSetAt: cameraSetAt,
  );

  CalibrationProfile withForward(Vec3 forward, DateTime at) =>
      CalibrationProfile(
        mountUp: mountUp,
        gravity: gravity,
        gyroBias: gyroBias,
        mountCalibratedAt: mountCalibratedAt,
        mountForward: forward,
        forwardCalibratedAt: at,
        cameraX: cameraX,
        cameraY: cameraY,
        cameraHeight: cameraHeight,
        cameraYaw: cameraYaw,
        cameraHorizontalFov: cameraHorizontalFov,
        cameraSetAt: cameraSetAt,
      );

  CalibrationProfile withoutMount() => CalibrationProfile(
    cameraX: cameraX,
    cameraY: cameraY,
    cameraHeight: cameraHeight,
    cameraYaw: cameraYaw,
    cameraHorizontalFov: cameraHorizontalFov,
    cameraSetAt: cameraSetAt,
  );

  CalibrationProfile withCamera({
    required double x,
    required double y,
    required double height,
    required double yaw,
    required double horizontalFov,
    required DateTime at,
  }) => CalibrationProfile(
    mountUp: mountUp,
    gravity: gravity,
    gyroBias: gyroBias,
    mountCalibratedAt: mountCalibratedAt,
    mountForward: mountForward,
    forwardCalibratedAt: forwardCalibratedAt,
    cameraX: x,
    cameraY: y,
    cameraHeight: height,
    cameraYaw: yaw,
    cameraHorizontalFov: horizontalFov,
    cameraSetAt: at,
  );

  CalibrationProfile withoutCamera() => CalibrationProfile(
    mountUp: mountUp,
    gravity: gravity,
    gyroBias: gyroBias,
    mountCalibratedAt: mountCalibratedAt,
    mountForward: mountForward,
    forwardCalibratedAt: forwardCalibratedAt,
  );

  Map<String, dynamic> toJson() => {
    'mountUp': mountUp?.toList(),
    'gravity': gravity,
    'gyroBias': gyroBias?.toList(),
    'mountCalibratedAtMs': mountCalibratedAt?.millisecondsSinceEpoch,
    'mountForward': mountForward?.toList(),
    'forwardCalibratedAtMs': forwardCalibratedAt?.millisecondsSinceEpoch,
    'cameraX': cameraX,
    'cameraY': cameraY,
    'cameraHeight': cameraHeight,
    'cameraYaw': cameraYaw,
    'cameraHorizontalFov': cameraHorizontalFov,
    'cameraSetAtMs': cameraSetAt?.millisecondsSinceEpoch,
  };
}

/// Sistemin anlık sağlık özeti (sistem sağlık ekranı ve ana panel için).
class SystemHealth {
  const SystemHealth({
    required this.sensors,
    required this.pipelineMicros,
    required this.tickRateHz,
    required this.trackCount,
    required this.providerErrors,
    required this.databaseOk,
  });

  final Map<String, SensorStatus> sensors;

  /// Algılama hattının son döngü süresi (mikrosaniye).
  final int pipelineMicros;

  /// Algılama hattının gerçekleşen çalışma sıklığı (Hz).
  final double tickRateHz;
  final int trackCount;
  final Map<String, String> providerErrors;
  final bool databaseOk;

  int get activeSensorCount => sensors.values.where((s) => s.isHealthy).length;

  int get faultySensorCount => sensors.values
      .where(
        (s) =>
            s.state == SensorConnectionState.fault ||
            s.state == SensorConnectionState.stale ||
            s.frameStatus == FrameStatus.blocked,
      )
      .length;

  bool get isHealthy =>
      faultySensorCount == 0 && providerErrors.isEmpty && databaseOk;
}

/// Sistem günlüğü kaydı.
class LogEntry {
  const LogEntry({
    required this.time,
    required this.level,
    required this.tag,
    required this.message,
  });

  final DateTime time;

  /// 'info', 'warning' veya 'error'.
  final String level;
  final String tag;
  final String message;
}

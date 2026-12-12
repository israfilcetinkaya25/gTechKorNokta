import '../../core/geometry/pose2.dart';
import 'enums.dart';
import 'objects.dart';

/// Senaryodaki araç (ego) için zamanlanmış sürüş komutu. Bir komut, bir
/// sonraki komutun zamanına kadar geçerlidir.
class EgoCommand {
  const EgoCommand({
    required this.time,
    this.targetSpeed,
    this.steerAngle,
    this.indicator,
    this.acceleration = 2.0,
  });

  factory EgoCommand.fromJson(Map<String, dynamic> j) => EgoCommand(
    time: (j['time'] as num).toDouble(),
    targetSpeed: (j['targetSpeed'] as num?)?.toDouble(),
    steerAngle: (j['steerAngle'] as num?)?.toDouble(),
    indicator: j['indicator'] == null
        ? null
        : enumByName(TurnIndicator.values, j['indicator'], TurnIndicator.none),
    acceleration: (j['acceleration'] as num?)?.toDouble() ?? 2.0,
  );

  /// Komutun devreye girdiği senaryo zamanı (s).
  final double time;

  /// Hedef boyuna hız (m/s); negatif değer geri vitestir. null: değişmez.
  final double? targetSpeed;

  /// Ön teker açısı (radyan, sol pozitif). null: değişmez.
  final double? steerAngle;
  final TurnIndicator? indicator;

  /// Hedef hıza ulaşırken kullanılacak ivme büyüklüğü (m/s²).
  final double acceleration;

  Map<String, dynamic> toJson() => {
    'time': time,
    'targetSpeed': targetSpeed,
    'steerAngle': steerAngle,
    'indicator': indicator?.name,
    'acceleration': acceleration,
  };
}

/// Ortam koşulları. Sensör modelleri üzerindeki etkileri TEMSİLÎDİR;
/// gerçek fiziksel sensör performansı iddiası taşımaz.
class Environment {
  const Environment({
    this.light = 1.0,
    this.rain = 0.0,
    this.fog = 0.0,
    this.layout = RoadLayoutType.straightRoad,
    this.laneCount = 3,
    this.laneWidth = 3.5,
    this.egoLaneIndex = 1,
  });

  factory Environment.fromJson(Map<String, dynamic> j) => Environment(
    light: (j['light'] as num?)?.toDouble() ?? 1,
    rain: (j['rain'] as num?)?.toDouble() ?? 0,
    fog: (j['fog'] as num?)?.toDouble() ?? 0,
    layout: enumByName(
      RoadLayoutType.values,
      j['layout'],
      RoadLayoutType.straightRoad,
    ),
    laneCount: (j['laneCount'] as num?)?.toInt() ?? 3,
    laneWidth: (j['laneWidth'] as num?)?.toDouble() ?? 3.5,
    egoLaneIndex: (j['egoLaneIndex'] as num?)?.toInt() ?? 1,
  );

  /// Ortam ışığı (0 karanlık – 1 gün ışığı).
  final double light;

  /// Yağmur şiddeti (0–1).
  final double rain;

  /// Sis yoğunluğu (0–1).
  final double fog;
  final RoadLayoutType layout;
  final int laneCount;
  final double laneWidth;

  /// Aracın başlangıçta bulunduğu şerit (0 en sağ).
  final int egoLaneIndex;

  /// [laneIndex] şeridinin merkez çizgisinin dünya Y koordinatı. Aracın
  /// başlangıç şeridi Y = 0'dadır; sol şeritler pozitif.
  double laneCenterY(int laneIndex) => (laneIndex - egoLaneIndex) * laneWidth;

  Environment copyWith({
    double? light,
    double? rain,
    double? fog,
    RoadLayoutType? layout,
  }) => Environment(
    light: light ?? this.light,
    rain: rain ?? this.rain,
    fog: fog ?? this.fog,
    layout: layout ?? this.layout,
    laneCount: laneCount,
    laneWidth: laneWidth,
    egoLaneIndex: egoLaneIndex,
  );

  Map<String, dynamic> toJson() => {
    'light': light,
    'rain': rain,
    'fog': fog,
    'layout': layout.name,
    'laneCount': laneCount,
    'laneWidth': laneWidth,
    'egoLaneIndex': egoLaneIndex,
  };
}

/// Senaryo içinde belirli bir zaman aralığında uygulanan sensör hatası.
class FaultInjection {
  const FaultInjection({
    required this.kind,
    required this.start,
    required this.end,
    this.sensorId,
    this.sensorType,
    this.factor = 3.0,
  });

  factory FaultInjection.fromJson(Map<String, dynamic> j) => FaultInjection(
    kind: enumByName(FaultKind.values, j['kind'], FaultKind.disconnect),
    start: (j['start'] as num).toDouble(),
    end: (j['end'] as num).toDouble(),
    sensorId: j['sensorId'] as String?,
    sensorType: j['sensorType'] == null
        ? null
        : enumByName(SensorType.values, j['sensorType'], SensorType.radar),
    factor: (j['factor'] as num?)?.toDouble() ?? 3.0,
  );

  final FaultKind kind;
  final double start;
  final double end;

  /// Hedef sensör kimliği. null ise [sensorType] türündeki bütün sensörler.
  final String? sensorId;
  final SensorType? sensorType;

  /// Gürültü artırma katsayısı ([FaultKind.noiseBoost] için).
  final double factor;

  bool appliesTo(String id, SensorType type, double t) {
    if (t < start || t > end) return false;
    if (sensorId != null) return sensorId == id;
    if (sensorType != null) return sensorType == type;
    return true;
  }

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'start': start,
    'end': end,
    'sensorId': sensorId,
    'sensorType': sensorType?.name,
    'factor': factor,
  };
}

/// Tekrarlanabilir simülasyon senaryosu. Aynı senaryo aynı [seed] ile her
/// çalıştırıldığında aynı sensör girdilerini üretir.
class SimulationScenario {
  const SimulationScenario({
    required this.id,
    required this.name,
    required this.seed,
    required this.duration,
    required this.egoCommands,
    required this.objects,
    this.description = '',
    this.environment = const Environment(),
    this.faults = const [],
    this.egoStart = Pose2.identity,
    this.egoInitialSpeed = 0,
    this.vehicleProfileId,
    this.builtIn = false,
    this.expectedSide,
    this.expectHazard,
    this.expectSensorFault = false,
  });

  factory SimulationScenario.fromJson(Map<String, dynamic> j) =>
      SimulationScenario(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String? ?? '',
        seed: (j['seed'] as num).toInt(),
        duration: (j['duration'] as num).toDouble(),
        egoCommands: (j['egoCommands'] as List<dynamic>? ?? const [])
            .map((e) => EgoCommand.fromJson(e as Map<String, dynamic>))
            .toList(growable: false),
        objects: (j['objects'] as List<dynamic>? ?? const [])
            .map((e) => SimulationObject.fromJson(e as Map<String, dynamic>))
            .toList(growable: false),
        environment: j['environment'] == null
            ? const Environment()
            : Environment.fromJson(j['environment'] as Map<String, dynamic>),
        faults: (j['faults'] as List<dynamic>? ?? const [])
            .map((e) => FaultInjection.fromJson(e as Map<String, dynamic>))
            .toList(growable: false),
        egoStart: j['egoStart'] == null
            ? Pose2.identity
            : Pose2.fromJson(j['egoStart'] as Map<String, dynamic>),
        egoInitialSpeed: (j['egoInitialSpeed'] as num?)?.toDouble() ?? 0,
        vehicleProfileId: j['vehicleProfileId'] as String?,
        builtIn: j['builtIn'] as bool? ?? false,
        expectedSide: j['expectedSide'] == null
            ? null
            : enumByName(ZoneSide.values, j['expectedSide'], ZoneSide.left),
        expectHazard: j['expectHazard'] as bool?,
        expectSensorFault: j['expectSensorFault'] as bool? ?? false,
      );

  static const int schemaVersion = 1;

  final String id;

  /// Hazır senaryolarda yerelleştirme anahtarı, kullanıcı senaryolarında
  /// görünen addır.
  final String name;
  final String description;
  final int seed;

  /// Senaryo süresi (s).
  final double duration;
  final List<EgoCommand> egoCommands;
  final List<SimulationObject> objects;
  final Environment environment;
  final List<FaultInjection> faults;
  final Pose2 egoStart;
  final double egoInitialSpeed;

  /// Senaryonun belirli bir araç profiliyle çalışması isteniyorsa kimliği.
  final String? vehicleProfileId;
  final bool builtIn;

  /// Test beklentisi: tehlike uyarısı beklenen taraf (varsa).
  final ZoneSide? expectedSide;

  /// Test beklentisi: senaryoda tehlike düzeyinde (orta ve üzeri) uyarı
  /// oluşmalı mı. null ise otomatik değerlendirme yapılmaz.
  final bool? expectHazard;

  /// Test beklentisi: senaryoda "sensör arızası" durumu bildirilmeli mi.
  final bool expectSensorFault;

  SimulationScenario copyWith({
    String? id,
    String? name,
    String? description,
    int? seed,
    double? duration,
    List<EgoCommand>? egoCommands,
    List<SimulationObject>? objects,
    Environment? environment,
    List<FaultInjection>? faults,
    double? egoInitialSpeed,
    String? vehicleProfileId,
    bool? builtIn,
    bool clearExpectation = false,
    bool? expectSensorFault,
  }) => SimulationScenario(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    seed: seed ?? this.seed,
    duration: duration ?? this.duration,
    egoCommands: egoCommands ?? this.egoCommands,
    objects: objects ?? this.objects,
    environment: environment ?? this.environment,
    faults: faults ?? this.faults,
    egoStart: egoStart,
    egoInitialSpeed: egoInitialSpeed ?? this.egoInitialSpeed,
    vehicleProfileId: vehicleProfileId ?? this.vehicleProfileId,
    builtIn: builtIn ?? this.builtIn,
    expectedSide: clearExpectation ? null : expectedSide,
    expectHazard: clearExpectation ? null : expectHazard,
    expectSensorFault: expectSensorFault ?? this.expectSensorFault,
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'id': id,
    'name': name,
    'description': description,
    'seed': seed,
    'duration': duration,
    'egoCommands': egoCommands.map((e) => e.toJson()).toList(),
    'objects': objects.map((e) => e.toJson()).toList(),
    'environment': environment.toJson(),
    'faults': faults.map((e) => e.toJson()).toList(),
    'egoStart': egoStart.toJson(),
    'egoInitialSpeed': egoInitialSpeed,
    'vehicleProfileId': vehicleProfileId,
    'builtIn': builtIn,
    'expectedSide': expectedSide?.name,
    'expectHazard': expectHazard,
    'expectSensorFault': expectSensorFault,
  };
}

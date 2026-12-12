import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/geometry/pose2.dart';
import '../core/math/vec2.dart';
import '../domain/algorithms/alert_manager.dart';
import '../domain/algorithms/hardware_protocol.dart';
import '../domain/algorithms/perception_pipeline.dart';
import '../domain/interfaces/sensor_provider.dart';
import '../domain/models/app_models.dart';
import '../domain/models/enums.dart';
import '../domain/models/measurements.dart';
import '../domain/models/objects.dart';
import '../domain/models/risk.dart';
import '../domain/models/scenario.dart';
import '../domain/models/sensor.dart';
import '../domain/models/vehicle.dart';
import '../infrastructure/sensors/camera_sensor_provider.dart';
import '../infrastructure/sensors/external_sensor_provider.dart';
import '../infrastructure/sensors/mock_hardware_transport.dart';
import '../infrastructure/sensors/phone_sensor_provider.dart';
import '../infrastructure/sensors/replay_sensor_provider.dart';
import '../infrastructure/sensors/sensor_manager.dart';
import '../infrastructure/sensors/simulated_sensor_provider.dart';
import '../infrastructure/simulation/scenario_library.dart';
import '../infrastructure/simulation/simulation_engine.dart';
import '../infrastructure/simulation/virtual_sensors.dart';
import 'l10n_ext.dart';
import 'providers.dart';

enum SessionStatus { idle, running, paused, finished }

/// Yeniden oynatılacak kayıt: oturum özeti ve sensör çerçeveleri.
class ReplayRecording {
  const ReplayRecording(this.session, this.frames);

  final SimulationSession session;
  final List<SensorFrame> frames;
}

/// Çalışan oturumun arayüze sunulan anlık görüntüsü.
class SessionState {
  const SessionState({
    required this.status,
    required this.mode,
    required this.scenario,
    required this.profile,
    this.time = 0,
    this.output,
    this.world,
    this.alerts = ActiveAlerts.none,
    this.lastAlert,
    this.speedFactor = 1,
    this.manual = false,
    this.manualControl = const ManualControl(),
    this.pipelineMicros = 0,
    this.tickHz = 0,
    this.alertCount = 0,
    this.sessionId,
    this.phone,
    this.camera,
    this.replay,
    this.hardware,
  });

  final SessionStatus status;

  /// Oturumun çalışma modu.
  final OperatingMode mode;
  final SimulationScenario scenario;

  /// Oturumda kullanılan araç profili. Telefon sensörleri modunda araçta
  /// takılı algılama sensörü olmadığı için sensör listesi yalnızca telefonun
  /// sensörlerini içerir.
  final VehicleProfile profile;

  /// Oturum zamanı (s).
  final double time;

  /// Algılama hattının son çıktısı; oturum hiç ilerlemediyse null.
  final PipelineOutput? output;

  /// Simülasyonun GERÇEK durumu (simülasyon kullanılmayan modda null).
  /// Yalnızca çizimdeki "gerçek konum" katmanı ve sahne düzenleme içindir;
  /// risk hesabına girmez.
  final SimWorldView? world;
  final ActiveAlerts alerts;
  final AlertEvent? lastAlert;
  final double speedFactor;
  final bool manual;
  final ManualControl manualControl;
  final int pipelineMicros;
  final double tickHz;
  final int alertCount;
  final String? sessionId;

  /// Telefon sensörlerinin son ham değerleri (telefon/hibrit modunda).
  final PhoneLiveData? phone;

  /// Telefon kamerasının son durumu (kamera oturumda kullanılıyorsa).
  final CameraLiveData? camera;

  /// Kayıt oynatılıyorsa oynatılan oturum.
  final SimulationSession? replay;

  /// Harici donanım bağlantısının durumu; bağlantı kullanılmıyorsa null.
  final HardwareLinkStatus? hardware;

  bool get isRunning => status == SessionStatus.running;

  /// Oturumda simülasyon (sentetik veri) kullanılıyor mu.
  bool get usesSimulation =>
      mode == OperatingMode.fullSimulation || mode == OperatingMode.hybrid;

  bool get isReplay => mode == OperatingMode.replay;

  /// Oturumda telefonun gerçek sensörleri kullanılıyor mu.
  bool get usesPhone =>
      mode == OperatingMode.phoneSensors || mode == OperatingMode.hybrid;
}

/// Sensör kaynakları → algılama hattı → uyarı zincirini sabit aralıklı bir
/// döngüyle çalıştırır ve sonucu arayüze yayınlar.
///
/// Modlar:
/// - Tam simülasyon: bütün veriler simülasyon motorundan gelir.
/// - Telefon sensörleri: yalnızca telefonun IMU/GPS verisi kullanılır.
///   Araçta algılama sensörü olmadığından risk "veri yetersiz" bildirilir.
/// - Hibrit: simülasyon olduğu gibi çalışır; telefonun gerçek sensörleri
///   de okunur, sağlıkları izlenir ve ayrı etiketle gösterilir. Gerçek
///   sensörler sanal aracın hareket kestirimine KARIŞTIRILMAZ.
/// - Kayıt oynatma: kaydedilmiş bir oturumun çerçeveleri özgün
///   zamanlamasıyla hatta yeniden verilir. Ayarlardan seçilmez;
///   [loadReplay] ile girilir, [exitReplay] ile çıkılır.
class SessionController extends Notifier<SessionState> {
  late SimulationEngine _engine;
  late PerceptionPipeline _pipeline;
  late VehicleProfile _shownProfile;
  final SensorManager _manager = SensorManager();
  final AlertManager _alerts = AlertManager();
  PhoneSensorProvider? _phone;
  ExternalSensorProvider? _hardware;
  CameraSensorProvider? _camera;
  ReplayRecording? _replay;
  int _intentIndex = 0;

  /// Arıza bildirilen sensörler (günlüğe yalnızca geçişler yazılır).
  final Set<String> _faulted = {};
  final List<IntentChange> _intents = [];
  OperatingMode _mode = OperatingMode.fullSimulation;

  Timer? _timer;
  final Stopwatch _wall = Stopwatch();
  final Stopwatch _rateWatch = Stopwatch();
  int _rateTicks = 0;
  double _tickHz = 0;
  double _sessionTime = 0;
  PipelineOutput? _output;
  AlertEvent? _lastAlert;
  int _alertCount = 0;
  int _pipelineMicros = 0;
  RiskLevel _maxLevel = RiskLevel.none;
  SimulationSession? _session;
  final List<SensorFrame> _frameBuffer = [];
  int _frameCount = 0;
  int _objectCounter = 0;
  double _speedFactor = 1;
  ManualControl? _manual;

  SensorManager get sensorManager => _manager;

  bool get _usesSim =>
      _mode == OperatingMode.fullSimulation || _mode == OperatingMode.hybrid;

  bool get _isReplay => _mode == OperatingMode.replay;

  /// Oturum zamanı hızlandırılabilir mi (gerçek sensörlerle olmaz).
  bool get _scalable => _mode != OperatingMode.phoneSensors;

  double get _now => _usesSim ? _engine.time : _sessionTime;

  /// Kayıt oynatma ayarlardan seçilen bir mod değildir (bir kayıt seçilerek
  /// girilir); ayarlarda kalmışsa tam simülasyon sayılır.
  static OperatingMode effectiveMode(OperatingMode m) =>
      m == OperatingMode.replay ? OperatingMode.fullSimulation : m;

  @override
  SessionState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _phone?.stop();
      _camera?.stop();
    });
    ref.listen(activeProfileProvider, (_, _) => _onProfileChanged());
    ref.listen(calibrationProvider, (prev, next) {
      _phone?.calibration = next;
      // Kameranın konumu değiştiyse sensör yapılandırması yeniden kurulur.
      final cameraChanged =
          prev?.cameraSetAt != next.cameraSetAt ||
          prev?.hasCamera != next.hasCamera;
      if (_camera != null && cameraChanged && !_isReplay) {
        loadScenario(_engine.scenario);
      }
    });
    ref.listen(settingsProvider, (prev, next) {
      if (prev != null &&
          (effectiveMode(prev.operatingMode) !=
                  effectiveMode(next.operatingMode) ||
              prev.cameraEnabled != next.cameraEnabled ||
              prev.mockHardwareEnabled != next.mockHardwareEnabled ||
              prev.mockHardwareFaults != next.mockHardwareFaults ||
              prev.cameraResolution != next.cameraResolution ||
              prev.aiMaxFps != next.aiMaxFps)) {
        loadScenario(_engine.scenario);
        return;
      }
      _applySettings(next);
      if (prev?.performanceMode != next.performanceMode && _timer != null) {
        _startTimer();
      }
    });
    final scenario = ScenarioLibrary.byId(ScenarioLibrary.defaultScenarioId)!;
    _setup(scenario);
    return _snapshot(SessionStatus.idle);
  }

  VehicleProfile _profileFor(SimulationScenario scenario) {
    final active = ref.read(activeProfileProvider);
    final wanted = scenario.vehicleProfileId;
    if (wanted == null || !_usesSim) return active;
    for (final p in ref.read(allProfilesProvider)) {
      if (p.id == wanted) return p;
    }
    return active;
  }

  void _setup(SimulationScenario scenario, {ReplayRecording? replay}) {
    final settings = ref.read(settingsProvider);
    _replay = replay;
    _mode = replay != null
        ? OperatingMode.replay
        : effectiveMode(settings.operatingMode);
    final profile = replay?.session.profile ?? _profileFor(scenario);
    _engine = SimulationEngine(scenario: scenario, profile: profile);
    _phone?.stop();
    final usesPhone =
        _mode == OperatingMode.phoneSensors || _mode == OperatingMode.hybrid;
    _phone = usesPhone
        ? PhoneSensorProvider(
            ref.read(appServicesProvider).phoneSensors,
            calibration: ref.read(calibrationProvider),
          )
        : null;
    _camera?.stop();
    _camera = _phone != null && settings.cameraEnabled
        ? CameraSensorProvider(
            ref.read(appServicesProvider).camera,
            config: CameraSensorProvider.configFor(
              profile.geometry,
              ref.read(calibrationProvider),
            ),
            minScore: settings.cameraConfidenceThreshold,
            resolution: settings.cameraResolution,
            maxFps: settings.aiMaxFps,
          )
        : null;
    _pipeline = PerceptionPipeline(riskConfig: settings.riskConfig);
    _configurePipeline(profile, 0);
    final direct = _usesSim ? SimulatedSensorProvider(_engine) : null;
    // Sahte donanım: aynı simülasyon çerçeveleri harici donanım satır
    // protokolünden geçirilerek alınır (veri yine SENTETİK etiketlidir).
    _hardware = direct != null && settings.mockHardwareEnabled
        ? ExternalSensorProvider(
            MockHardwareTransport(
              direct,
              faultRate: settings.mockHardwareFaults
                  ? MockHardwareTransport.demoFaultRate
                  : 0,
            ),
            sensors: direct.sensors,
          )
        : null;
    final SensorProvider? sim = _hardware ?? direct;
    final recorded = replay == null
        ? null
        : ReplaySensorProvider(replay.frames, sensors: profile.sensors);
    _manager.setProviders([?sim, ?_phone, ?_camera, ?recorded]);
    // Simülasyon ve kayıt kaynakları hemen hazırdır; telefon sensörleri (ve
    // izin istekleri) oturum başlatılınca devreye girer.
    sim?.start();
    recorded?.start();
    _intentIndex = 0;
    _intents.clear();
    _faulted.clear();
    _applySettings(settings);
    _alerts.reset();
    _sessionTime = 0;
    _output = null;
    _lastAlert = null;
    _alertCount = 0;
    _pipelineMicros = 0;
    _maxLevel = RiskLevel.none;
    _frameBuffer.clear();
    _frameCount = 0;
    _session = null;
    _manual = null;
  }

  void _configurePipeline(VehicleProfile profile, double now) {
    if (_isReplay) {
      // Kayıttaki profil, özgün oturumun bütün sensörlerini zaten içerir.
      _shownProfile = profile;
      _pipeline.configure(profile, now: now);
    } else if (_usesSim) {
      final extra = <SensorConfiguration>[
        if (_phone != null) ...PhoneSensorProvider.configs,
        ?_camera?.config,
      ];
      _shownProfile = profile.copyWith(sensors: [...profile.sensors, ...extra]);
      _pipeline.configure(profile, extraSensors: extra, now: now);
    } else {
      // Araçta fiziksel algılama sensörü yok: profilin sanal sensörleri
      // kullanılmaz, yalnızca telefonun sensörleri bildirilir.
      _shownProfile = profile.copyWith(
        sensors: [...PhoneSensorProvider.configs, ?_camera?.config],
        autoSensors: false,
      );
      _pipeline.configure(_shownProfile, now: now);
    }
  }

  void _applySettings(AppSettings s) {
    _alerts.preferences = AlertPreferences(
      soundEnabled: s.soundEnabled,
      vibrationEnabled: s.vibrationEnabled,
      speechEnabled: s.speechEnabled,
      minimumLevel: s.minimumAlertLevel,
    );
    _pipeline.riskEngine.config = s.riskConfig;
    _camera?.minScore = s.cameraConfidenceThreshold;
  }

  void _onProfileChanged() {
    // Kayıt, kaydedildiği profille oynatılır.
    if (_isReplay) return;
    if (_usesSim && _engine.scenario.vehicleProfileId != null) return;
    if (_camera != null) {
      // Kameranın varsayılan konumu araç geometrisine bağlıdır.
      loadScenario(_engine.scenario);
      return;
    }
    final profile = ref.read(activeProfileProvider);
    // Çalışma sırasında profil değişimi: oturum zamanı korunur, sensör
    // yerleşimi ve risk bölgeleri yeni profile göre kurulur.
    _engine.updateProfile(profile);
    final now = _now;
    _configurePipeline(profile, now);
    _pipeline.reset(now: now);
    state = _snapshot(state.status);
  }

  SessionState _snapshot(SessionStatus status) => SessionState(
    status: status,
    mode: _mode,
    scenario: _engine.scenario,
    profile: _shownProfile,
    time: _now,
    output: _output,
    world: _usesSim ? _engine.world : null,
    alerts: _alerts.active,
    lastAlert: _lastAlert,
    speedFactor: _scalable ? _speedFactor : 1,
    manual: _manual != null,
    manualControl: _manual ?? const ManualControl(),
    pipelineMicros: _pipelineMicros,
    tickHz: _tickHz,
    alertCount: _alertCount,
    sessionId: _session?.id,
    phone: _phone?.live,
    camera: _camera?.live,
    replay: _replay?.session,
    hardware: _hardware?.status,
  );

  // ------------------------------------------------------------- Komutlar

  /// Senaryoyu yükler ve başlangıç durumuna getirir (çalıştırmaz).
  Future<void> loadScenario(SimulationScenario scenario) async {
    _timer?.cancel();
    _timer = null;
    await _closeSession();
    _setup(scenario);
    state = _snapshot(SessionStatus.idle);
  }

  /// Kaydedilmiş oturumu oynatmaya hazırlar (başlatmaz). Kayıtta çerçeve
  /// yoksa false döner ve mevcut oturuma dokunulmaz.
  Future<bool> loadReplay(String sessionId) async {
    final repo = ref.read(appServicesProvider).sessions;
    SimulationSession? session;
    for (final s in await repo.getSessions(limit: 1000)) {
      if (s.id == sessionId) session = s;
    }
    if (session == null) return false;
    final frames = await repo.getFrames(sessionId);
    if (frames.isEmpty) return false;
    await _loadRecording(ReplayRecording(session, frames));
    return true;
  }

  Future<void> _loadRecording(ReplayRecording recording) async {
    _timer?.cancel();
    _timer = null;
    await _closeSession();
    _setup(_engine.scenario, replay: recording);
    state = _snapshot(SessionStatus.idle);
  }

  /// Oynatmadan çıkar ve ayarlardaki çalışma moduna döner.
  Future<void> exitReplay() => loadScenario(_engine.scenario);

  Future<void> start() async {
    if (state.status == SessionStatus.finished || state.isRunning) return;
    // Oynatma yeni bir oturum kaydı oluşturmaz.
    if (_session == null && !_isReplay) {
      final now = DateTime.now();
      _session = SimulationSession(
        id: 's${now.microsecondsSinceEpoch}',
        startedAt: now,
        mode: _mode,
        profileId: _engine.profile.id,
        scenarioId: _usesSim ? _engine.scenario.id : null,
        seed: _usesSim ? _engine.scenario.seed : null,
        recorded: ref.read(settingsProvider).recordSessions,
        synthetic: _mode == OperatingMode.fullSimulation,
      );
    }
    _startTimer();
    state = _snapshot(SessionStatus.running);
    ref
        .read(appServicesProvider)
        .log(
          'session',
          'start mode=${_isReplay ? OperatingMode.replay.name : _mode.name} '
              'profile=${_engine.profile.id}'
              '${_usesSim ? ' scenario=${_engine.scenario.id}' : ''}',
        );
    // Telefon sensörleri ve konum izni tam bu anda (kullanım anında) istenir.
    final phone = _phone;
    final camera = _camera;
    await Future.wait([
      if (phone != null && !phone.isRunning) phone.start(),
      // Kamera izni de tam bu anda istenir.
      if (camera != null && !camera.isRunning) camera.start(),
    ]);
    if (ref.mounted) state = _snapshot(state.status);
  }

  void _startTimer() {
    _timer?.cancel();
    _wall
      ..reset()
      ..start();
    _rateWatch
      ..reset()
      ..start();
    _rateTicks = 0;
    final ms = ref.read(settingsProvider).performanceMode ? 100 : 50;
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) => _onTimer());
  }

  /// Oturumu duraklatır. Telefon sensörleri (özellikle konum) de durdurulur.
  void pause() {
    _timer?.cancel();
    _timer = null;
    _phone?.stop();
    _camera?.stop();
    if (state.status == SessionStatus.running) {
      state = _snapshot(SessionStatus.paused);
    }
  }

  /// Duraklatılmışken tek döngü (50 ms) ilerletir. Gerçek sensörlerle
  /// çalışan modda kullanılamaz.
  void stepOnce() {
    if (!_scalable) return;
    if (state.isRunning || state.status == SessionStatus.finished) return;
    advance(0.05);
    if (state.status != SessionStatus.finished) {
      state = _snapshot(SessionStatus.paused);
    }
  }

  /// Başa döner: simülasyonda senaryo, oynatmada kayıt baştan yüklenir.
  Future<void> reset() {
    final recording = _replay;
    return recording != null
        ? _loadRecording(recording)
        : loadScenario(_engine.scenario);
  }

  void setSpeedFactor(double factor) {
    _speedFactor = factor;
    state = _snapshot(state.status);
  }

  /// Elle sürüşü açar/kapatır veya komutu günceller. null: senaryo
  /// komutlarına dön.
  void setManualControl(ManualControl? control) {
    if (!_usesSim) return;
    _manual = control;
    _engine.setManualControl(control);
    state = _snapshot(state.status);
  }

  void setSensorEnabled(String sensorId, bool enabled) {
    _manager.setSensorEnabled(sensorId, enabled);
    state = _snapshot(state.status);
  }

  // ------------------------------------------------------ Sahne düzenleme

  void moveObject(String id, Vec2 worldPosition) {
    _engine.moveObject(id, worldPosition);
    state = _snapshot(state.status);
  }

  /// Aracın sağ yanına yeni bir nesne ekler ve kimliğini döndürür.
  String addObject(ObjectClass objectClass) {
    final ego = _engine.world.ego;
    final id = 'user_${_objectCounter++}';
    final pos = ego.pose.toParent(const Vec2(2, -3.5));
    _engine.addObject(
      SimulationObject.ofClass(
        id: id,
        objectClass: objectClass,
        pose: Pose2(pos.x, pos.y, ego.pose.theta),
      ),
    );
    state = _snapshot(state.status);
    return id;
  }

  void updateObject(SimulationObject object) {
    _engine.replaceObject(object);
    state = _snapshot(state.status);
  }

  void removeObject(String id) {
    _engine.removeObject(id);
    state = _snapshot(state.status);
  }

  List<SimulationObject> get sceneObjects => _engine.allObjects;

  /// Düzenlenmiş sahneyi kullanıcı senaryosu olarak kaydeder.
  Future<SimulationScenario> saveSceneAsScenario(String name) async {
    final scenario = _engine.snapshotScenario(
      id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
    );
    await ref.read(customScenariosProvider.notifier).save(scenario);
    return scenario;
  }

  // ----------------------------------------------------------------- Döngü

  void _onTimer() {
    final dt = _wall.elapsedMicroseconds / 1e6;
    _wall
      ..reset()
      ..start();
    _rateTicks++;
    final rateSec = _rateWatch.elapsedMicroseconds / 1e6;
    if (rateSec >= 1) {
      _tickHz = _rateTicks / rateSec;
      _rateTicks = 0;
      _rateWatch
        ..reset()
        ..start();
    }
    // Arayüz takılırsa oturum zamanı sıçramasın. Gerçek sensörlerle çalışan
    // modda zaman hızlandırılamaz.
    advance(math.min(dt, 0.25) * (_scalable ? _speedFactor : 1));
  }

  /// Oturumu [dt] saniye ilerletir. Zamanlayıcıdan bağımsızdır; testler
  /// doğrudan çağırabilir.
  void advance(double dt) {
    if (_usesSim && _engine.finished) return;
    final recording = _replay;
    if (recording != null && _sessionTime >= recording.session.duration) {
      return;
    }
    _sessionTime += dt;
    final sw = Stopwatch()..start();
    final frames = _manager.poll(_sessionTime);
    final now = _now;
    var input = frames;
    if (_usesSim) {
      final indicator = _engine.indicator;
      final gear = _engine.gear;
      _pipeline.setIntent(indicator: indicator, gear: gear);
      // Niyet değişiklikleri, oynatmada aynı girdiyi verebilmek için saklanır.
      if (_intents.isEmpty ||
          _intents.last.indicator != indicator ||
          _intents.last.gear != gear) {
        _intents.add(IntentChange(time: now, indicator: indicator, gear: gear));
      }
    } else if (recording != null) {
      final intents = recording.session.intents;
      while (_intentIndex < intents.length &&
          intents[_intentIndex].time <= now + 1e-9) {
        final i = intents[_intentIndex++];
        _pipeline.setIntent(indicator: i.indicator, gear: i.gear);
      }
    }
    final mixed =
        (_usesSim && _phone != null) ||
        recording?.session.mode == OperatingMode.hybrid;
    if (mixed) {
      // Hibrit: gerçek telefon sensörleri izlenir ama sanal aracın hareket
      // kestirimine ve takiplerine karıştırılmaz (oynatmada da).
      input = [];
      for (final f in frames) {
        if ((f.originalSource ?? f.source) == DataSource.phone) {
          _pipeline.health.onFrame(f, now);
        } else {
          input.add(f);
        }
      }
    }
    final out = _pipeline.process(now, input);
    _output = out;
    _logSensorTransitions(out);
    final dispatches = _alerts.update(
      out.risk,
      wallTime: DateTime.now(),
      sessionId: _session?.id,
    );
    sw.stop();
    _pipelineMicros = sw.elapsedMicroseconds;

    if (out.risk.overall.priority > _maxLevel.priority) {
      _maxLevel = out.risk.overall;
    }
    for (final d in dispatches) {
      _dispatch(d);
    }
    _frameCount += frames.length;
    if (_session?.recorded ?? false) {
      _frameBuffer.addAll(frames);
      if (_frameBuffer.length >= 400) _flushFrames();
    }

    final finished =
        (_usesSim && _engine.finished) ||
        (recording != null && _sessionTime >= recording.session.duration);
    state = _snapshot(finished ? SessionStatus.finished : state.status);
    if (finished) {
      _timer?.cancel();
      _timer = null;
      _phone?.stop();
      _camera?.stop();
      _closeSession();
    }
  }

  void _logSensorTransitions(PipelineOutput out) {
    for (final st in out.sensorStatus.values) {
      final fault = st.state == SensorConnectionState.fault;
      if (fault && _faulted.add(st.sensorId)) {
        ref
            .read(appServicesProvider)
            .log(
              'sensor',
              'fault sensor=${st.sensorId} t=${_now.toStringAsFixed(2)}',
              level: 'warning',
            );
      } else if (!fault && _faulted.remove(st.sensorId)) {
        ref
            .read(appServicesProvider)
            .log(
              'sensor',
              'recovered sensor=${st.sensorId} t=${_now.toStringAsFixed(2)}',
            );
      }
    }
  }

  static Locale _locale(String code) => Locale(code == 'en' ? 'en' : 'tr');

  void _dispatch(AlertDispatch d) {
    final e = d.event;
    _lastAlert = e;
    final services = ref.read(appServicesProvider);
    final locale = ref.read(settingsProvider).localeCode;
    String? speech;
    if (e.channels.contains(AlertChannelType.speech)) {
      final l = lookupAppLocalizations(_locale(locale));
      speech = e.level == RiskLevel.sensorFault
          ? l.speechSensorFault(l.side(e.side))
          : l.speechCritical(l.side(e.side));
    }
    services.alertOutput.emit(e, speech: speech, localeCode: locale);
    if (!d.isRepeat) {
      _alertCount++;
      // Oynatmadaki uyarılar geçmişe yeniden yazılmaz.
      if (_isReplay) return;
      services.alerts.add(e).then((_) {
        if (ref.mounted) ref.read(alertLogRevisionProvider.notifier).bump();
      });
    }
  }

  void _flushFrames() {
    final id = _session?.id;
    if (id == null || _frameBuffer.isEmpty) return;
    final batch = List.of(_frameBuffer);
    _frameBuffer.clear();
    ref.read(appServicesProvider).sessions.addFrames(id, batch);
  }

  Future<void> _closeSession() async {
    final s = _session;
    if (s == null) return;
    _session = null;
    final services = ref.read(appServicesProvider);
    final sessions = services.sessions;
    services.log(
      'session',
      'end mode=${s.mode.name} duration=${_now.toStringAsFixed(1)} '
          'frames=$_frameCount alerts=$_alertCount max=${_maxLevel.name}',
    );
    if (s.recorded) {
      final batch = List.of(_frameBuffer);
      _frameBuffer.clear();
      if (batch.isNotEmpty) await sessions.addFrames(s.id, batch);
    }
    await sessions.saveSession(
      s.copyWith(
        endedAt: DateTime.now(),
        duration: _now,
        frameCount: _frameCount,
        alertCount: _alertCount,
        maxLevel: _maxLevel,
        profile: _shownProfile,
        intents: List.of(_intents),
      ),
    );
    if (ref.mounted) ref.read(sessionListRevisionProvider.notifier).bump();
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/geometry/pose2.dart';
import '../core/math/vec2.dart';
import '../domain/algorithms/alert_manager.dart';
import '../domain/algorithms/perception_pipeline.dart';
import '../domain/models/app_models.dart';
import '../domain/models/enums.dart';
import '../domain/models/measurements.dart';
import '../domain/models/objects.dart';
import '../domain/models/risk.dart';
import '../domain/models/scenario.dart';
import '../domain/models/vehicle.dart';
import '../infrastructure/sensors/sensor_manager.dart';
import '../infrastructure/sensors/simulated_sensor_provider.dart';
import '../infrastructure/simulation/scenario_library.dart';
import '../infrastructure/simulation/simulation_engine.dart';
import '../infrastructure/simulation/virtual_sensors.dart';
import 'l10n_ext.dart';
import 'providers.dart';

enum SessionStatus { idle, running, paused, finished }

/// Çalışan oturumun arayüze sunulan anlık görüntüsü.
class SessionState {
  const SessionState({
    required this.status,
    required this.scenario,
    required this.profile,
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
  });

  final SessionStatus status;
  final SimulationScenario scenario;

  /// Oturumda kullanılan araç profili (senaryo kendi profilini isteyebilir).
  final VehicleProfile profile;

  /// Algılama hattının son çıktısı; oturum hiç ilerlemediyse null.
  final PipelineOutput? output;

  /// Simülasyonun GERÇEK durumu. Yalnızca çizimdeki "gerçek konum" katmanı
  /// ve sahne düzenleme içindir; risk hesabına girmez.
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

  double get time => world?.time ?? 0;
  bool get isRunning => status == SessionStatus.running;

  /// Oturumdaki veriler sentetik mi (tam simülasyonda her zaman evet).
  bool get synthetic => true;
}

/// Simülasyon → sensör yönetimi → algılama hattı → uyarı zincirini sabit
/// aralıklı bir döngüyle çalıştırır ve sonucu arayüze yayınlar.
class SessionController extends Notifier<SessionState> {
  late SimulationEngine _engine;
  late PerceptionPipeline _pipeline;
  final SensorManager _manager = SensorManager();
  final AlertManager _alerts = AlertManager();

  Timer? _timer;
  final Stopwatch _wall = Stopwatch();
  final Stopwatch _rateWatch = Stopwatch();
  int _rateTicks = 0;
  double _tickHz = 0;
  double _sessionTime = 0;
  PipelineOutput? _output;
  AlertEvent? _lastAlert;
  int _alertCount = 0;
  RiskLevel _maxLevel = RiskLevel.none;
  SimulationSession? _session;
  final List<SensorFrame> _frameBuffer = [];
  int _frameCount = 0;
  int _objectCounter = 0;

  SensorManager get sensorManager => _manager;

  @override
  SessionState build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(activeProfileProvider, (_, _) => _onProfileChanged());
    ref.listen(settingsProvider, (prev, next) {
      _applySettings(next);
      if (prev?.performanceMode != next.performanceMode && _timer != null) {
        _startTimer();
      }
    });
    final scenario = ScenarioLibrary.byId(ScenarioLibrary.defaultScenarioId)!;
    final profile = _profileFor(scenario);
    _setup(scenario, profile);
    return SessionState(
      status: SessionStatus.idle,
      scenario: scenario,
      profile: profile,
      world: _engine.world,
    );
  }

  VehicleProfile _profileFor(SimulationScenario scenario) {
    final active = ref.read(activeProfileProvider);
    final wanted = scenario.vehicleProfileId;
    if (wanted == null) return active;
    for (final p in ref.read(allProfilesProvider)) {
      if (p.id == wanted) return p;
    }
    return active;
  }

  void _setup(SimulationScenario scenario, VehicleProfile profile) {
    final settings = ref.read(settingsProvider);
    _engine = SimulationEngine(scenario: scenario, profile: profile);
    _pipeline = PerceptionPipeline(riskConfig: settings.riskConfig)
      ..configure(profile);
    _manager.setProviders([SimulatedSensorProvider(_engine)]);
    _manager.start();
    _applySettings(settings);
    _alerts.reset();
    _sessionTime = 0;
    _output = null;
    _lastAlert = null;
    _alertCount = 0;
    _maxLevel = RiskLevel.none;
    _frameBuffer.clear();
    _frameCount = 0;
    _session = null;
  }

  void _applySettings(AppSettings s) {
    _alerts.preferences = AlertPreferences(
      soundEnabled: s.soundEnabled,
      vibrationEnabled: s.vibrationEnabled,
      speechEnabled: s.speechEnabled,
      minimumLevel: s.minimumAlertLevel,
    );
    _pipeline.riskEngine.config = s.riskConfig;
  }

  void _onProfileChanged() {
    final scenario = state.scenario;
    if (scenario.vehicleProfileId != null) return;
    final profile = ref.read(activeProfileProvider);
    // Çalışma sırasında profil değişimi: senaryo zamanı korunur, sensör
    // yerleşimi ve risk bölgeleri yeni profile göre kurulur.
    _engine.updateProfile(profile);
    _pipeline
      ..configure(profile, now: _engine.time)
      ..reset(now: _engine.time);
    state = _snapshot(state.status, profile: profile);
  }

  SessionState _snapshot(SessionStatus status, {VehicleProfile? profile}) =>
      SessionState(
        status: status,
        scenario: _engine.scenario,
        profile: profile ?? _engine.profile,
        output: _output,
        world: _engine.world,
        alerts: _alerts.active,
        lastAlert: _lastAlert,
        speedFactor: state.speedFactor,
        manual: state.manual,
        manualControl: state.manualControl,
        pipelineMicros: state.pipelineMicros,
        tickHz: _tickHz,
        alertCount: _alertCount,
        sessionId: _session?.id,
      );

  // ------------------------------------------------------------- Komutlar

  /// Senaryoyu yükler ve başlangıç durumuna getirir (çalıştırmaz).
  Future<void> loadScenario(SimulationScenario scenario) async {
    await _closeSession();
    _timer?.cancel();
    _timer = null;
    final profile = _profileFor(scenario);
    _setup(scenario, profile);
    state = SessionState(
      status: SessionStatus.idle,
      scenario: scenario,
      profile: profile,
      world: _engine.world,
      speedFactor: state.speedFactor,
    );
  }

  void start() {
    if (state.status == SessionStatus.finished) return;
    if (_session == null) {
      final now = DateTime.now();
      _session = SimulationSession(
        id: 's${now.microsecondsSinceEpoch}',
        startedAt: now,
        mode: OperatingMode.fullSimulation,
        profileId: _engine.profile.id,
        scenarioId: _engine.scenario.id,
        seed: _engine.scenario.seed,
        recorded: ref.read(settingsProvider).recordSessions,
      );
    }
    _startTimer();
    state = _snapshot(SessionStatus.running);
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

  void pause() {
    _timer?.cancel();
    _timer = null;
    if (state.status == SessionStatus.running) {
      state = _snapshot(SessionStatus.paused);
    }
  }

  /// Duraklatılmışken tek döngü (50 ms senaryo zamanı) ilerletir.
  void stepOnce() {
    if (state.isRunning || state.status == SessionStatus.finished) return;
    advance(0.05);
    if (state.status != SessionStatus.finished) {
      state = _snapshot(SessionStatus.paused);
    }
  }

  Future<void> reset() => loadScenario(_engine.scenario);

  void setSpeedFactor(double factor) {
    state = SessionState(
      status: state.status,
      scenario: state.scenario,
      profile: state.profile,
      output: state.output,
      world: state.world,
      alerts: state.alerts,
      lastAlert: state.lastAlert,
      speedFactor: factor,
      manual: state.manual,
      manualControl: state.manualControl,
      pipelineMicros: state.pipelineMicros,
      tickHz: state.tickHz,
      alertCount: state.alertCount,
      sessionId: state.sessionId,
    );
  }

  /// Elle sürüşü açar/kapatır veya komutu günceller. null: senaryo
  /// komutlarına dön.
  void setManualControl(ManualControl? control) {
    _engine.setManualControl(control);
    state = SessionState(
      status: state.status,
      scenario: state.scenario,
      profile: state.profile,
      output: state.output,
      world: state.world,
      alerts: state.alerts,
      lastAlert: state.lastAlert,
      speedFactor: state.speedFactor,
      manual: control != null,
      manualControl: control ?? const ManualControl(),
      pipelineMicros: state.pipelineMicros,
      tickHz: state.tickHz,
      alertCount: state.alertCount,
      sessionId: state.sessionId,
    );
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

  /// Aracın yanına yeni bir nesne ekler ve kimliğini döndürür.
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

  static Locale _locale(String code) => Locale(code == 'en' ? 'en' : 'tr');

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
    // Arayüz takılırsa simülasyon zamanı sıçramasın.
    advance(math.min(dt, 0.25) * state.speedFactor);
  }

  /// Oturumu [dt] saniye (senaryo zamanı) ilerletir. Zamanlayıcıdan
  /// bağımsızdır; testler doğrudan çağırabilir.
  void advance(double dt) {
    if (_engine.finished) return;
    _sessionTime += dt;
    final sw = Stopwatch()..start();
    final frames = _manager.poll(_sessionTime);
    _pipeline.setIntent(indicator: _engine.indicator, gear: _engine.gear);
    final out = _pipeline.process(_engine.time, frames);
    _output = out;
    final sessionId = _session?.id;
    final dispatches = _alerts.update(
      out.risk,
      wallTime: DateTime.now(),
      sessionId: sessionId,
    );
    sw.stop();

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

    final finished = _engine.finished;
    state = SessionState(
      status: finished ? SessionStatus.finished : state.status,
      scenario: _engine.scenario,
      profile: _engine.profile,
      output: out,
      world: _engine.world,
      alerts: _alerts.active,
      lastAlert: _lastAlert,
      speedFactor: state.speedFactor,
      manual: state.manual,
      manualControl: state.manualControl,
      pipelineMicros: sw.elapsedMicroseconds,
      tickHz: _tickHz,
      alertCount: _alertCount,
      sessionId: sessionId,
    );
    if (finished) {
      _timer?.cancel();
      _timer = null;
      _closeSession();
    }
  }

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
    final sessions = ref.read(appServicesProvider).sessions;
    if (s.recorded) {
      final batch = List.of(_frameBuffer);
      _frameBuffer.clear();
      if (batch.isNotEmpty) await sessions.addFrames(s.id, batch);
    }
    await sessions.saveSession(
      s.copyWith(
        endedAt: DateTime.now(),
        duration: _engine.time,
        frameCount: _frameCount,
        alertCount: _alertCount,
        maxLevel: _maxLevel,
      ),
    );
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

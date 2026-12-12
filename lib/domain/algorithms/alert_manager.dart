import '../models/enums.dart';
import '../models/risk.dart';

/// Kullanıcının uyarı tercihleri.
class AlertPreferences {
  const AlertPreferences({
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.speechEnabled = true,
    this.minimumLevel = RiskLevel.medium,
  });

  final bool soundEnabled;
  final bool vibrationEnabled;
  final bool speechEnabled;

  /// Bu seviyenin altındaki riskler yalnızca ekranda gösterilir; ses,
  /// titreşim ve geçmiş kaydı üretmez.
  final RiskLevel minimumLevel;

  AlertPreferences copyWith({
    bool? soundEnabled,
    bool? vibrationEnabled,
    bool? speechEnabled,
    RiskLevel? minimumLevel,
  }) => AlertPreferences(
    soundEnabled: soundEnabled ?? this.soundEnabled,
    vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    speechEnabled: speechEnabled ?? this.speechEnabled,
    minimumLevel: minimumLevel ?? this.minimumLevel,
  );
}

/// Uyarı yöneticisinin bir döngüde verdiği iletim kararı.
class AlertDispatch {
  const AlertDispatch({required this.event, required this.isRepeat});

  /// İletilecek uyarı. [AlertEvent.channels] kullanılacak kanalları içerir.
  final AlertEvent event;

  /// Süren bir uyarının sesli tekrarı mı (geçmişe yeniden yazılmaz).
  final bool isRepeat;
}

/// Bir andaki etkin (ekranda gösterilen) uyarı durumu.
class ActiveAlerts {
  const ActiveAlerts(this.bySide);

  final Map<ZoneSide, RiskLevel> bySide;

  static const ActiveAlerts none = ActiveAlerts({});

  RiskLevel levelFor(ZoneSide side) => bySide[side] ?? RiskLevel.none;

  RiskLevel get highest {
    var best = RiskLevel.none;
    for (final l in bySide.values) {
      if (l.priority > best.priority) best = l;
    }
    return best;
  }
}

class _SideState {
  RiskLevel active = RiskLevel.none;
  double? lowerSince;
  double lastSoundTime = double.negativeInfinity;
  final Map<RiskLevel, double> lastEventTime = {};
}

/// Uyarı yöneticisi.
///
/// Risk özetini her taraf (sol, sağ, ön, arka) için kararlı bir uyarı
/// durumuna çevirir:
/// - Yükselme anında uygulanır.
/// - Düşme, risk [holdTime] boyunca düşük kaldıktan sonra uygulanır
///   (hysteresis); böylece sınırda gidip gelen risk titreşen uyarı üretmez.
/// - Aynı taraf ve seviye için [cooldown] dolmadan yeni olay açılmaz.
/// - Süren yüksek/kritik uyarılar belirli aralıklarla sesli tekrarlanır.
/// - Aynı anda yalnızca en öncelikli uyarı ses/titreşim/konuşma kullanır.
///
/// Bu sınıf yalnızca karar verir; sesi çalmak, titreşim vermek ve kaydı
/// yazmak platform katmanındaki kanalların işidir.
class AlertManager {
  AlertManager({
    this.preferences = const AlertPreferences(),
    this.holdTime = 1.0,
    this.cooldown = 3.0,
    this.criticalRepeatInterval = 1.2,
    this.highRepeatInterval = 3.0,
  });

  AlertPreferences preferences;
  final double holdTime;
  final double cooldown;
  final double criticalRepeatInterval;
  final double highRepeatInterval;

  final Map<ZoneSide, _SideState> _states = {
    for (final s in ZoneSide.values) s: _SideState(),
  };
  int _counter = 0;

  ActiveAlerts get active => ActiveAlerts({
    for (final e in _states.entries)
      if (e.value.active != RiskLevel.none) e.key: e.value.active,
  });

  void reset() {
    for (final s in _states.values) {
      s
        ..active = RiskLevel.none
        ..lowerSince = null
        ..lastSoundTime = double.negativeInfinity
        ..lastEventTime.clear();
    }
  }

  Set<AlertChannelType> _channelsFor(RiskLevel level) {
    final p = preferences;
    final channels = <AlertChannelType>{
      AlertChannelType.visual,
      AlertChannelType.log,
    };
    if (p.soundEnabled) channels.add(AlertChannelType.sound);
    final strong = level == RiskLevel.high || level == RiskLevel.critical;
    if (p.vibrationEnabled && strong) channels.add(AlertChannelType.vibration);
    if (p.speechEnabled &&
        (level == RiskLevel.critical || level == RiskLevel.sensorFault)) {
      channels.add(AlertChannelType.speech);
    }
    return channels;
  }

  /// Risk özetini işler ve bu döngüde iletilmesi gereken uyarıları döndürür.
  /// [wallTime] geçmiş kaydı için duvar saati, [sessionId] oturum kimliğidir.
  List<AlertDispatch> update(
    RiskSummary summary, {
    required DateTime wallTime,
    String? sessionId,
  }) {
    final now = summary.timestamp;
    final candidates = <AlertDispatch>[];

    for (final side in ZoneSide.values) {
      final state = _states[side]!;
      final target = summary.levelFor(side);
      final top = summary.topFor(side);

      if (target.priority > state.active.priority) {
        state
          ..active = target
          ..lowerSince = null;
        final lastSame = state.lastEventTime[target];
        final cooled = lastSame == null || now - lastSame >= cooldown;
        if (target.priority >= preferences.minimumLevel.priority &&
            cooled &&
            top != null) {
          state.lastEventTime[target] = now;
          state.lastSoundTime = now;
          candidates.add(
            AlertDispatch(
              event: _event(top, side, target, wallTime, sessionId),
              isRepeat: false,
            ),
          );
        }
      } else if (target.priority < state.active.priority) {
        state.lowerSince ??= now;
        if (now - state.lowerSince! >= holdTime) {
          state
            ..active = target
            ..lowerSince = null;
        }
      } else {
        state.lowerSince = null;
        if (target != state.active) state.active = target;
        final interval = switch (state.active) {
          RiskLevel.critical => criticalRepeatInterval,
          RiskLevel.high => highRepeatInterval,
          _ => null,
        };
        if (interval != null &&
            top != null &&
            now - state.lastSoundTime >= interval) {
          state.lastSoundTime = now;
          candidates.add(
            AlertDispatch(
              event: _event(top, side, state.active, wallTime, sessionId),
              isRepeat: true,
            ),
          );
        }
      }
    }

    if (candidates.length <= 1) return candidates;

    // Önceliklendirme: sesli kanalları yalnızca en öncelikli uyarı kullanır;
    // diğerleri görsel ve kayıt olarak iletilir.
    candidates.sort(
      (a, b) => b.event.level.priority.compareTo(a.event.level.priority),
    );
    return [
      candidates.first,
      for (final c in candidates.skip(1))
        if (!c.isRepeat)
          AlertDispatch(
            event: _withChannels(c.event, {
              for (final ch in c.event.channels)
                if (ch == AlertChannelType.visual || ch == AlertChannelType.log)
                  ch,
            }),
            isRepeat: false,
          ),
    ];
  }

  AlertEvent _event(
    RiskAssessment a,
    ZoneSide side,
    RiskLevel level,
    DateTime wallTime,
    String? sessionId,
  ) => AlertEvent(
    id: '${wallTime.microsecondsSinceEpoch}-${_counter++}',
    wallTime: wallTime,
    sessionTime: a.timestamp,
    level: level,
    side: side,
    reason: a.primaryReason ?? RiskReason.insufficientData,
    synthetic: a.synthetic,
    channels: _channelsFor(level),
    objectClass: a.objectClass,
    trackId: a.trackId,
    ttc: a.ttc,
    distance: a.currentDistance,
    sessionId: sessionId,
  );

  static AlertEvent _withChannels(
    AlertEvent e,
    Set<AlertChannelType> channels,
  ) => AlertEvent(
    id: e.id,
    wallTime: e.wallTime,
    sessionTime: e.sessionTime,
    level: e.level,
    side: e.side,
    reason: e.reason,
    synthetic: e.synthetic,
    channels: channels,
    objectClass: e.objectClass,
    trackId: e.trackId,
    ttc: e.ttc,
    distance: e.distance,
    sessionId: e.sessionId,
  );
}

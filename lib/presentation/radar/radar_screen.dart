import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/session_controller.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/objects.dart';
import '../../domain/models/risk.dart';
import '../common/mode_widgets.dart';
import '../common/widgets.dart';
import 'radar_view.dart';

/// Radar katman seçimi (oturum boyunca korunur).
class RadarLayersController extends Notifier<RadarLayers> {
  @override
  RadarLayers build() {
    final s = ref.read(settingsProvider);
    return RadarLayers(coverage: s.showCoverage, raw: s.showRawPoints);
  }

  void set(RadarLayers layers) {
    state = layers;
    ref
        .read(settingsProvider.notifier)
        .change(
          (s) => s.copyWith(
            showCoverage: layers.coverage,
            showRawPoints: layers.raw,
          ),
        );
  }
}

final radarLayersProvider =
    NotifierProvider<RadarLayersController, RadarLayers>(
      RadarLayersController.new,
    );

/// Canlı radar ekranı.
class RadarScreen extends ConsumerStatefulWidget {
  const RadarScreen({super.key});

  @override
  ConsumerState<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends ConsumerState<RadarScreen> {
  final _view = RadarViewController();

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  void _showLayers() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final l = ctx.l10n;
          final layers = ref.watch(radarLayersProvider);
          final ctrl = ref.read(radarLayersProvider.notifier);
          Widget item(String t, bool v, RadarLayers Function(bool) f) =>
              SwitchListTile(
                dense: true,
                title: Text(t),
                value: v,
                onChanged: (x) => ctrl.set(f(x)),
              );
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    l.radarLayers,
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                ),
                item(
                  l.radarLayerZones,
                  layers.zones,
                  (v) => layers.copyWith(zones: v),
                ),
                item(
                  l.radarLayerCoverage,
                  layers.coverage,
                  (v) => layers.copyWith(coverage: v),
                ),
                item(
                  l.radarLayerRaw,
                  layers.raw,
                  (v) => layers.copyWith(raw: v),
                ),
                item(
                  l.radarLayerPredictions,
                  layers.predictions,
                  (v) => layers.copyWith(predictions: v),
                ),
                item(
                  l.radarLayerLanes,
                  layers.lanes,
                  (v) => layers.copyWith(lanes: v),
                ),
                item(
                  l.radarLayerTruth,
                  layers.truth,
                  (v) => layers.copyWith(truth: v),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider);
    final layers = ref.watch(radarLayersProvider);
    final controller = ref.read(sessionProvider.notifier);
    final kmh = ref.watch(settingsProvider.select((s) => s.speedUnitKmh));
    final out = session.output;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.titleRadar),
        actions: [
          IconButton(
            tooltip: l.radarLayers,
            onPressed: _showLayers,
            icon: const Icon(Icons.layers_outlined),
          ),
          if (session.status == SessionStatus.finished)
            IconButton(
              tooltip: l.reset,
              onPressed: controller.reset,
              icon: const Icon(Icons.restart_alt),
            )
          else
            IconButton(
              tooltip: session.isRunning ? l.pause : l.start,
              onPressed: session.isRunning
                  ? controller.pause
                  : controller.start,
              icon: Icon(session.isRunning ? Icons.pause : Icons.play_arrow),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: RadarView(
                    profile: session.profile,
                    output: out,
                    world: session.world,
                    alerts: session.alerts,
                    layers: layers,
                    controller: _view,
                    classLabel: l.objectClass,
                    onTrackTap: (t) => showTrackDetails(
                      context,
                      t,
                      out?.risk.assessmentForTrack(t.trackId),
                      kmh: kmh,
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Wrap(
                    spacing: 6,
                    children: [
                      ...sourceTags(context, session),
                      if (layers.truth) TagChip(l.radarLayerTruth),
                    ],
                  ),
                ),
                if (out == null)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(l.radarNoSession),
                      ),
                    ),
                  ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Column(
                    children: [
                      _RoundButton(
                        icon: Icons.add,
                        tooltip: l.radarZoomIn,
                        onTap: () => _view.zoomBy(1.4),
                      ),
                      const SizedBox(height: 6),
                      _RoundButton(
                        icon: Icons.remove,
                        tooltip: l.radarZoomOut,
                        onTap: () => _view.zoomBy(1 / 1.4),
                      ),
                      const SizedBox(height: 6),
                      _RoundButton(
                        icon: Icons.center_focus_strong,
                        tooltip: l.radarResetView,
                        onTap: _view.reset,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: scheme.surfaceContainer,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    RiskBadge(_shownLevel(session)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        out == null
                            ? session.profile.name
                            : '${Fmt.speed(out.ego.speed.abs(), kmh: kmh)} · '
                                  '${l.maneuver(out.ego.maneuver)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (out != null) ...[
                      if (out.ego.indicator == TurnIndicator.left)
                        Tooltip(
                          message: l.indicatorLeft,
                          child: const Icon(Icons.turn_left),
                        ),
                      if (out.ego.indicator == TurnIndicator.right)
                        Tooltip(
                          message: l.indicatorRight,
                          child: const Icon(Icons.turn_right),
                        ),
                      if (out.ego.gear == Gear.reverse)
                        Tooltip(
                          message: l.gearReverse,
                          child: const Icon(Icons.u_turn_left),
                        ),
                      const SizedBox(width: 8),
                      Text('${out.confirmedTrackCount} ◎'),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Anlık risk ile bekletilen (histerezis) uyarıdan yüksek olanı.
RiskLevel _shownLevel(SessionState s) {
  final now = s.output?.risk.overall ?? RiskLevel.none;
  final held = s.alerts.highest;
  return held.priority > now.priority ? held : now;
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: tooltip,
    onPressed: onTap,
    icon: Icon(icon),
  );
}

/// Seçilen hedefin ayrıntılarını gösterir. Ölçülmeyen değerler "–" olarak
/// kalır; tahmin edilenler ayrıca işaretlenir.
void showTrackDetails(
  BuildContext context,
  TrackedObject t,
  RiskAssessment? a, {
  required bool kmh,
}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      final l = ctx.l10n;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l.radarTrackTitle('${t.trackId}')} · '
                      '${l.objectClass(t.objectClass)}',
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                  ),
                  RiskBadge(a?.level ?? RiskLevel.none),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  TagChip(t.synthetic ? l.syntheticTag : l.realTag),
                  if (t.rangeIsEstimate) TagChip(l.estimateTag),
                  if (t.coasting) TagChip(l.radarCoasting),
                  if (t.bearingAmbiguous) TagChip(l.radarBearingAmbiguous),
                ],
              ),
              if (a != null && a.reasons.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final r in a.reasons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text('• ${l.reason(r, a.side, a.objectClass)}'),
                  ),
              ],
              const Divider(height: 20),
              InfoRow(l.radarDistance, Fmt.m(a?.currentDistance ?? t.range)),
              InfoRow(l.radarSpeed, Fmt.speed(t.speed, kmh: kmh)),
              InfoRow(
                l.radarRelativeSpeed,
                Fmt.speed(a?.closingSpeed, kmh: kmh),
              ),
              InfoRow(
                l.radarTtc,
                a?.ttc == null ? l.radarTtcNone : Fmt.s(a!.ttc),
              ),
              InfoRow(l.radarMinDistance, Fmt.m(a?.minDistance)),
              InfoRow(l.radarPositionStd, '± ${Fmt.m(t.positionStd)}'),
              InfoRow(l.radarConfidence, Fmt.percent(t.confidence)),
              InfoRow(
                l.radarClassConfidence,
                t.objectClass == ObjectClass.unknown
                    ? l.notMeasured
                    : Fmt.percent(t.classConfidence),
              ),
              InfoRow(l.radarTrackAge, Fmt.s(t.age)),
              InfoRow(
                l.radarLastSeen,
                l.agoSeconds(t.timeSinceUpdate.toStringAsFixed(2)),
              ),
              InfoRow(l.radarSensors, t.sensorIds.join(', ')),
            ],
          ),
        ),
      );
    },
  );
}

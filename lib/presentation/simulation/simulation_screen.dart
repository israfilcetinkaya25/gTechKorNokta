import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/session_controller.dart';
import '../../core/geometry/pose2.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/objects.dart';
import '../../domain/models/scenario.dart';
import '../../infrastructure/simulation/simulation_engine.dart';
import '../common/mode_widgets.dart';
import '../common/widgets.dart';
import '../radar/radar_screen.dart';
import '../radar/radar_view.dart';
import '../reports/reports_screen.dart';

/// Simülasyon laboratuvarı: senaryo seçimi, oynatma kontrolleri, elle
/// sürüş, sahne düzenleme ve senaryo kaydetme.
class SimulationScreen extends ConsumerStatefulWidget {
  const SimulationScreen({super.key});

  @override
  ConsumerState<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends ConsumerState<SimulationScreen> {
  final _view = RadarViewController();
  bool _edit = false;
  String? _selected;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  SessionController get _ctrl => ref.read(sessionProvider.notifier);

  Future<void> _pickScenario() async {
    final picked = await showModalBottomSheet<SimulationScenario>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _ScenarioPicker(),
    );
    if (picked != null) {
      setState(() => _selected = null);
      await _ctrl.loadScenario(picked);
    }
  }

  Future<void> _saveScenario() async {
    final l = context.l10n;
    final name = TextEditingController(
      text: ref.read(sessionProvider).scenario.name,
    );
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.simSaveScenario),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: InputDecoration(labelText: l.simScenarioName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, name.text.trim()),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    await _ctrl.saveSceneAsScenario(result);
    if (mounted) showSnack(context, l.simScenarioSaved);
  }

  void _addObject() async {
    final l = context.l10n;
    final cls = await showModalBottomSheet<ObjectClass>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final c in ObjectClass.values)
              if (c != ObjectClass.unknown)
                ListTile(
                  dense: true,
                  title: Text(l.objectClass(c)),
                  onTap: () => Navigator.pop(ctx, c),
                ),
          ],
        ),
      ),
    );
    if (cls == null) return;
    final id = _ctrl.addObject(cls);
    setState(() {
      _edit = true;
      _selected = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider);
    final layers = ref.watch(radarLayersProvider);
    final kmh = ref.watch(settingsProvider.select((s) => s.speedUnitKmh));
    final wide = MediaQuery.sizeOf(context).width >= 720;

    final radar = Stack(
      children: [
        Positioned.fill(
          child: RadarView(
            profile: session.profile,
            output: session.output,
            world: session.world,
            alerts: session.alerts,
            layers: layers.copyWith(truth: layers.truth || _edit),
            controller: _view,
            classLabel: l.objectClass,
            editMode: _edit,
            selectedObjectId: _selected,
            onObjectSelected: (id) => setState(() => _selected = id),
            onObjectMoved: _ctrl.moveObject,
            onTrackTap: (t) => showTrackDetails(
              context,
              t,
              session.output?.risk.assessmentForTrack(t.trackId),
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
              TagChip(l.simulationTag),
              if (_edit) TagChip(l.simEditMode),
            ],
          ),
        ),
        Positioned(
          right: 8,
          top: 8,
          child: IconButton.filledTonal(
            tooltip: l.radarResetView,
            onPressed: _view.reset,
            icon: const Icon(Icons.center_focus_strong),
          ),
        ),
      ],
    );

    final controls = _Controls(
      session: session,
      edit: _edit,
      selectedId: _selected,
      kmh: kmh,
      onEditChanged: (v) => setState(() {
        _edit = v;
        if (!v) _selected = null;
      }),
      onAddObject: _addObject,
      onSave: _saveScenario,
      onDeselect: () => setState(() => _selected = null),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l.titleSimulationLab),
        actions: [
          IconButton(
            tooltip: l.simChooseScenario,
            onPressed: _pickScenario,
            icon: const Icon(Icons.playlist_play),
          ),
        ],
      ),
      body: wide
          ? Row(
              children: [
                Expanded(flex: 3, child: radar),
                const VerticalDivider(width: 1),
                Expanded(flex: 2, child: controls),
              ],
            )
          : Column(
              children: [
                Expanded(flex: 5, child: radar),
                const Divider(height: 1),
                Expanded(flex: 4, child: controls),
              ],
            ),
    );
  }
}

class _Controls extends ConsumerWidget {
  const _Controls({
    required this.session,
    required this.edit,
    required this.selectedId,
    required this.kmh,
    required this.onEditChanged,
    required this.onAddObject,
    required this.onSave,
    required this.onDeselect,
  });

  final SessionState session;
  final bool edit;
  final String? selectedId;
  final bool kmh;
  final ValueChanged<bool> onEditChanged;
  final VoidCallback onAddObject;
  final VoidCallback onSave;
  final VoidCallback onDeselect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final ctrl = ref.read(sessionProvider.notifier);
    final sc = session.scenario;
    final finished = session.status == SessionStatus.finished;
    SimulationObject? selected;
    for (final o in session.world?.objects ?? const <SimulationObject>[]) {
      if (o.id == selectedId) selected = o;
    }
    final g = session.profile.geometry;
    final mc = session.manualControl;

    if (!session.usesSimulation) {
      // Simülasyon kullanılmayan modda senaryo ve sahne kontrolleri yoktur.
      return ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(l.modeNoSimulation),
          const SizedBox(height: 12),
          if (session.isReplay)
            ReplayPanel(session: session)
          else
            ModeNote(session.mode),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              if (!session.isReplay)
                FilledButton.icon(
                  onPressed: session.isRunning ? ctrl.pause : ctrl.start,
                  icon: Icon(
                    session.isRunning ? Icons.pause : Icons.play_arrow,
                  ),
                  label: Text(session.isRunning ? l.pause : l.start),
                ),
              OutlinedButton.icon(
                onPressed: () => showModePicker(context),
                icon: const Icon(Icons.tune),
                label: Text(l.dashMode),
              ),
            ],
          ),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                sc.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TagChip(l.simSeed('${sc.seed}')),
          ],
        ),
        if (sc.description.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(sc.description, style: theme.textTheme.bodySmall),
          ),
        if (sc.vehicleProfileId != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l.simUsesProfile(session.profile.name),
              style: theme.textTheme.bodySmall,
            ),
          ),
        if (sc.expectHazard != null || sc.expectSensorFault)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              [
                if (sc.expectHazard == true)
                  sc.expectedSide == null
                      ? l.simExpectHazard
                      : '${l.simExpectHazard} (${l.side(sc.expectedSide!)})',
                if (sc.expectHazard == false) l.simExpectNoHazard,
                if (sc.expectSensorFault) l.simExpectFault,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: sc.duration <= 0
              ? 0
              : (session.time / sc.duration).clamp(0, 1).toDouble(),
        ),
        const SizedBox(height: 4),
        Text(
          '${l.simTime}: ${l.simTimeValue(session.time.toStringAsFixed(1), sc.duration.toStringAsFixed(0))}',
          style: theme.textTheme.bodySmall,
        ),
        if (finished)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l.simFinished),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (session.isRunning)
              FilledButton.icon(
                onPressed: ctrl.pause,
                icon: const Icon(Icons.pause),
                label: Text(l.pause),
              )
            else
              FilledButton.icon(
                onPressed: finished ? null : ctrl.start,
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  session.status == SessionStatus.paused ? l.resume : l.start,
                ),
              ),
            OutlinedButton.icon(
              onPressed: session.isRunning || finished ? null : ctrl.stepOnce,
              icon: const Icon(Icons.skip_next),
              label: Text(l.stepOnce),
            ),
            OutlinedButton.icon(
              onPressed: ctrl.reset,
              icon: const Icon(Icons.restart_alt),
              label: Text(l.reset),
            ),
          ],
        ),
        SectionTitle(l.simSpeed),
        Wrap(
          spacing: 6,
          children: [
            for (final f in const [0.25, 0.5, 1.0, 2.0, 4.0])
              ChoiceChip(
                label: Text(
                  l.simSpeedValue(
                    f == f.roundToDouble() ? f.toStringAsFixed(0) : '$f',
                  ),
                ),
                selected: session.speedFactor == f,
                onSelected: (_) => ctrl.setSpeedFactor(f),
              ),
          ],
        ),
        SectionTitle(l.simManualDrive),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.simManualDrive),
          subtitle: Text(l.simManualDriveHint),
          value: session.manual,
          onChanged: (v) => ctrl.setManualControl(
            v
                ? ManualControl(
                    targetSpeed: session.world?.ego.speed ?? 0,
                    steerAngle: 0,
                  )
                : null,
          ),
        ),
        if (session.manual) ...[
          _LabeledSlider(
            label: l.simTargetSpeed,
            valueText: Fmt.speed(mc.targetSpeed, kmh: kmh),
            value: mc.targetSpeed,
            min: -3,
            max: 25,
            onChanged: (v) => ctrl.setManualControl(
              ManualControl(
                targetSpeed: v,
                steerAngle: mc.steerAngle,
                indicator: mc.indicator,
              ),
            ),
          ),
          _LabeledSlider(
            // Kaydırıcı sağa gidince araç sağa döner (+açı sol demektir).
            label: l.simSteering,
            valueText: mc.steerAngle.abs() < 0.005
                ? '0°'
                : '${mc.steerAngle > 0 ? l.sideLeft : l.sideRight} '
                      '${Fmt.deg(mc.steerAngle.abs())}',
            value: -mc.steerAngle,
            min: -g.maxSteerAngle,
            max: g.maxSteerAngle,
            onChanged: (v) => ctrl.setManualControl(
              ManualControl(
                targetSpeed: mc.targetSpeed,
                steerAngle: -v,
                indicator: mc.indicator,
              ),
            ),
          ),
          SegmentedButton<TurnIndicator>(
            segments: [
              ButtonSegment(
                value: TurnIndicator.left,
                icon: const Icon(Icons.turn_left),
                label: Text(l.sideLeft),
              ),
              const ButtonSegment(
                value: TurnIndicator.none,
                icon: Icon(Icons.remove),
              ),
              ButtonSegment(
                value: TurnIndicator.right,
                icon: const Icon(Icons.turn_right),
                label: Text(l.sideRight),
              ),
            ],
            selected: {mc.indicator},
            onSelectionChanged: (s) => ctrl.setManualControl(
              ManualControl(
                targetSpeed: mc.targetSpeed,
                steerAngle: mc.steerAngle,
                indicator: s.first,
              ),
            ),
          ),
        ],
        SectionTitle(l.simEditMode),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.simEditMode),
          subtitle: Text(l.simEditHint),
          value: edit,
          onChanged: onEditChanged,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: onAddObject,
              icon: const Icon(Icons.add),
              label: Text(l.simAddObject),
            ),
            OutlinedButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.save_outlined),
              label: Text(l.simSaveScenario),
            ),
          ],
        ),
        if (selected != null) ...[
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.objectClass(selected.objectClass),
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      IconButton(
                        tooltip: l.simRemoveObject,
                        onPressed: () {
                          ctrl.removeObject(selected!.id);
                          onDeselect();
                        },
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                  _LabeledSlider(
                    label: l.simObjectSpeed,
                    valueText: Fmt.speed(selected.speed, kmh: kmh),
                    value: selected.speed.clamp(0, 30).toDouble(),
                    min: 0,
                    max: 30,
                    onChanged: (v) => ctrl.updateObject(
                      selected!.copyWith(
                        speed: v,
                        targetSpeed: v,
                        motion: v > 0.05
                            ? (selected.motion == SimMotionType.waypoints
                                  ? SimMotionType.waypoints
                                  : SimMotionType.constantVelocity)
                            : SimMotionType.stationary,
                      ),
                    ),
                  ),
                  _LabeledSlider(
                    label: l.simObjectHeading,
                    valueText: Fmt.deg(selected.pose.theta),
                    value: selected.pose.theta.clamp(-math.pi, math.pi),
                    min: -math.pi,
                    max: math.pi,
                    onChanged: (v) => ctrl.updateObject(
                      selected!.copyWith(
                        pose: Pose2(selected.pose.x, selected.pose.y, v),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        SectionTitle(l.simEnvironment),
        InfoRow(l.simLight, Fmt.percent(sc.environment.light)),
        InfoRow(l.simRain, Fmt.percent(sc.environment.rain)),
        InfoRow(l.simFog, Fmt.percent(sc.environment.fog)),
        Text(l.simEnvironmentNote, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text(label)),
          Text(valueText, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
      Slider(
        value: value.clamp(min, max).toDouble(),
        min: min,
        max: max,
        label: valueText,
        semanticFormatterCallback: (_) => valueText,
        onChanged: onChanged,
      ),
    ],
  );
}

class _ScenarioPicker extends ConsumerWidget {
  const _ScenarioPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final builtIn = ref.watch(builtInScenariosProvider);
    final custom = ref.watch(customScenariosProvider);
    final current = ref.watch(sessionProvider.select((s) => s.scenario.id));
    Widget tile(SimulationScenario s, {bool deletable = false}) => ListTile(
      selected: s.id == current,
      leading: Icon(
        s.expectSensorFault
            ? Icons.sensors_off
            : s.expectHazard == true
            ? Icons.warning_amber_rounded
            : Icons.route,
      ),
      title: Text(s.name),
      subtitle: s.description.isEmpty
          ? null
          : Text(s.description, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: deletable
          ? IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: l.confirmDeleteTitle,
                  body: l.confirmDeleteBody(s.name),
                );
                if (ok) {
                  await ref.read(customScenariosProvider.notifier).delete(s.id);
                }
              },
            )
          : null,
      onTap: () => Navigator.pop(context, s),
    );
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        children: [
          if (custom.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SectionTitle(l.simCustomScenarios),
            ),
            for (final s in custom) tile(s, deletable: true),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionTitle(l.simBuiltInScenarios),
          ),
          for (final s in builtIn) tile(s),
        ],
      ),
    );
  }
}

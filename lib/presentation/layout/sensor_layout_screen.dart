import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/math/vec2.dart';
import '../../domain/algorithms/sensor_layout.dart';
import '../../domain/algorithms/vehicle_defaults.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/sensor.dart';
import '../../domain/models/vehicle.dart';
import '../common/widgets.dart';
import '../more/more_screens.dart' show sensorIcon;
import '../vehicles/vehicles_screen.dart' show newProfileId;

/// Sensör yerleşim düzenleyicisi: etkin araç profilinin algılama
/// sensörleri eklenir, taşınır, döndürülür, silinir.
class SensorLayoutScreen extends ConsumerWidget {
  const SensorLayoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final profile = ref.watch(activeProfileProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.titleSensorLayout)),
      body: profile.builtIn
          ? _BuiltInNotice(profile)
          : _LayoutEditor(key: ValueKey(profile.id), profile: profile),
    );
  }
}

class _BuiltInNotice extends ConsumerWidget {
  const _BuiltInNotice(this.profile);

  final VehicleProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SizedBox(
          height: 300,
          child: CustomPaint(
            painter: SensorLayoutPainter(
              profile: profile,
              sensors: profile.sensors,
              selectedId: null,
              scheme: Theme.of(context).colorScheme,
            ),
            size: Size.infinite,
          ),
        ),
        const SizedBox(height: 12),
        Text(profile.name, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l.layBuiltIn, key: const ValueKey('layout_builtin')),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const ValueKey('layout_copy'),
          icon: const Icon(Icons.copy),
          label: Text(l.layMakeCopy),
          onPressed: () async {
            final copy = profile.copyWith(
              id: newProfileId(),
              name: l.vehCopySuffix(profile.name),
              builtIn: false,
            );
            await ref.read(customProfilesProvider.notifier).save(copy);
            ref
                .read(settingsProvider.notifier)
                .change((s) => s.copyWith(activeProfileId: copy.id));
          },
        ),
        const SizedBox(height: 16),
        _CoverageCard(profile),
      ],
    );
  }
}

class _LayoutEditor extends ConsumerStatefulWidget {
  const _LayoutEditor({super.key, required this.profile});

  final VehicleProfile profile;

  @override
  ConsumerState<_LayoutEditor> createState() => _LayoutEditorState();
}

class _LayoutEditorState extends ConsumerState<_LayoutEditor> {
  late List<SensorConfiguration> _sensors;
  late bool _auto;
  String? _selectedId;
  bool _dirty = false;
  List<String> _errors = const [];
  double _scale = 1;

  @override
  void initState() {
    super.initState();
    _sensors = List.of(widget.profile.sensors);
    _auto = widget.profile.autoSensors;
  }

  VehicleGeometry get _g => widget.profile.geometry;

  VehicleProfile get _draft =>
      widget.profile.copyWith(sensors: _sensors, autoSensors: _auto);

  SensorConfiguration? get _selected {
    for (final s in _sensors) {
      if (s.id == _selectedId) return s;
    }
    return null;
  }

  void _update(SensorConfiguration next) => setState(() {
    _sensors = [
      for (final s in _sensors)
        if (s.id == next.id) next else s,
    ];
    _dirty = true;
    _auto = false;
    _errors = const [];
  });

  void _moveTo(SensorConfiguration s, Vec2 position) {
    final p = SensorLayout.clampToVehicle(position, _g);
    _update(
      s.copyWith(
        pose: s.pose.copyWith(x: p.x, y: p.y),
      ),
    );
  }

  void _add(SensorType type) {
    final l = context.l10n;
    var n = 1;
    while (_sensors.any((s) => s.id == 'user_${type.name}_$n')) {
      n++;
    }
    final s = SensorLayout.template(
      type,
      id: 'user_${type.name}_$n',
      name: l.layNewName('$n', l.sensorType(type)),
      // Yeni sensör aracın arkasında, ortada, geriye bakarak başlar.
      x: _g.rearX,
      y: 0,
      yaw: math.pi,
    );
    setState(() {
      _sensors = [..._sensors, s];
      _selectedId = s.id;
      _dirty = true;
      _auto = false;
      _errors = const [];
    });
  }

  void _remove(String id) => setState(() {
    _sensors = [
      for (final s in _sensors)
        if (s.id != id) s,
    ];
    _selectedId = null;
    _dirty = true;
    _auto = false;
    _errors = const [];
  });

  Future<void> _resetAuto() async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.layResetAuto,
      body: l.layResetConfirm,
      confirmLabel: l.reset,
    );
    if (!ok || !mounted) return;
    setState(() {
      _sensors = VehicleDefaults.sensors(widget.profile.type, _g);
      _selectedId = null;
      _auto = true;
      _dirty = true;
      _errors = const [];
    });
  }

  Future<void> _save() async {
    final errors = SensorLayout.validate(_sensors, _g);
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }
    await ref.read(customProfilesProvider.notifier).save(_draft);
    if (!mounted) return;
    setState(() => _dirty = false);
    showSnack(context, context.l10n.saved);
  }

  String _errorText(String code) {
    final l = context.l10n;
    final parts = code.split(':');
    final id = parts.length > 1 ? parts.sublist(1).join(':') : '';
    var name = id;
    for (final s in _sensors) {
      if (s.id == id && s.name.trim().isNotEmpty) name = s.name;
    }
    return switch (parts.first) {
      'duplicateId' => l.layErrDuplicate(name),
      'emptyName' => l.layErrName,
      'outsideVehicle' => l.layErrOutside(name),
      'heightOutOfRange' => l.layErrHeight(name),
      'fovOutOfRange' => l.layErrFov(name),
      'rangeOutOfRange' => l.layErrRange(name),
      'rateOutOfRange' => l.layErrRate(name),
      _ => l.layErrNumber(name),
    };
  }

  /// Dokunulan noktaya en yakın sensör. [preferSelected] ise ve seçili
  /// sensör dokunma yarıçapındaysa o döner; üst üste duran sensörlerde
  /// sürükleme seçili olanı taşır.
  SensorConfiguration? _hit(
    Offset local,
    Size size, {
    bool preferSelected = false,
  }) {
    final t = LayoutTransform.fit(_draft, size);
    final sel = _selected;
    if (preferSelected &&
        sel != null &&
        (t.toScreen(sel.pose.position) - local).distance < 28) {
      return sel;
    }
    SensorConfiguration? best;
    var bestD = 28.0;
    for (final s in _sensors) {
      if (!s.isPerception) continue;
      final d = (t.toScreen(s.pose.position) - local).distance;
      if (d < bestD) {
        bestD = d;
        best = s;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final draft = _draft;
    final perception = [
      for (final s in _sensors)
        if (s.isPerception) s,
    ];
    final sel = _selected;

    return Column(
      children: [
        SizedBox(
          height: 300,
          child: LayoutBuilder(
            builder: (context, box) {
              final size = Size(box.maxWidth, box.maxHeight);
              _scale = LayoutTransform.fit(draft, size).scale;
              return GestureDetector(
                key: const ValueKey('layout_canvas'),
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => setState(
                  () => _selectedId = _hit(d.localPosition, size)?.id,
                ),
                onPanStart: (d) {
                  final hit = _hit(d.localPosition, size, preferSelected: true);
                  if (hit != null) setState(() => _selectedId = hit.id);
                },
                onPanUpdate: (d) {
                  final s = _selected;
                  if (s == null) return;
                  // Ekranda yukarı = +X (ileri), sola = +Y.
                  _moveTo(
                    s,
                    Vec2(
                      s.pose.x - d.delta.dy / _scale,
                      s.pose.y - d.delta.dx / _scale,
                    ),
                  );
                },
                child: CustomPaint(
                  painter: SensorLayoutPainter(
                    profile: draft,
                    sensors: _sensors,
                    selectedId: _selectedId,
                    scheme: theme.colorScheme,
                  ),
                  size: size,
                ),
              );
            },
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
            children: [
              Text(l.layNote, style: theme.textTheme.bodySmall),
              const SizedBox(height: 4),
              Row(
                children: [
                  TagChip(l.syntheticTag),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _dirty
                          ? l.layUnsaved
                          : _auto
                          ? l.layAuto
                          : l.layManual,
                      key: const ValueKey('layout_state'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final s in perception)
                    ChoiceChip(
                      key: ValueKey('layout_sensor_${s.id}'),
                      avatar: Icon(sensorIcon(s.type), size: 16),
                      label: Text(s.name),
                      selected: s.id == _selectedId,
                      onSelected: (v) =>
                          setState(() => _selectedId = v ? s.id : null),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  PopupMenuButton<SensorType>(
                    key: const ValueKey('layout_add'),
                    onSelected: _add,
                    itemBuilder: (_) => [
                      for (final t in SensorLayout.addableTypes)
                        PopupMenuItem(
                          value: t,
                          child: Row(
                            children: [
                              Icon(sensorIcon(t), size: 18),
                              const SizedBox(width: 8),
                              Text(l.sensorType(t)),
                            ],
                          ),
                        ),
                    ],
                    child: IgnorePointer(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.add),
                        label: Text(l.layAdd),
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('layout_reset'),
                    onPressed: _auto && !_dirty ? null : _resetAuto,
                    icon: const Icon(Icons.restart_alt),
                    label: Text(l.layResetAuto),
                  ),
                  FilledButton.icon(
                    key: const ValueKey('layout_save'),
                    onPressed: _dirty ? _save : null,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(l.save),
                  ),
                ],
              ),
              for (final e in _errors)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _errorText(e),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              const SizedBox(height: 8),
              if (sel == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(l.layNoSelection),
                )
              else
                _SensorEditor(
                  key: ValueKey('layout_editor_${sel.id}'),
                  sensor: sel,
                  geometry: _g,
                  onChanged: _update,
                  onDelete: () => _remove(sel.id),
                ),
              const SizedBox(height: 8),
              _CoverageCard(draft),
            ],
          ),
        ),
      ],
    );
  }
}

class _SensorEditor extends StatelessWidget {
  const _SensorEditor({
    super.key,
    required this.sensor,
    required this.geometry,
    required this.onChanged,
    required this.onDelete,
  });

  final SensorConfiguration sensor;
  final VehicleGeometry geometry;
  final ValueChanged<SensorConfiguration> onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final s = sensor;
    final g = geometry;
    const m = SensorLayout.mountMargin;

    Widget slider(
      String id,
      String label,
      String valueText,
      double value,
      double min,
      double max,
      ValueChanged<double> onValue,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodySmall)),
            Text(
              valueText,
              key: ValueKey('layout_value_$id'),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Slider(
          key: ValueKey('layout_slider_$id'),
          value: value.clamp(min, max).toDouble(),
          min: min,
          max: max,
          onChanged: onValue,
        ),
      ],
    );

    final yawDeg = radToDeg(normalizeAngle(s.pose.yaw));
    final fovDeg = radToDeg(s.fov);
    final rangeMax = SensorLayout.maxRangeLimit(s.type);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(sensorIcon(s.type)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${l.sensorType(s.type)} · ${s.id}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                IconButton(
                  key: const ValueKey('layout_delete'),
                  tooltip: l.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                ),
              ],
            ),
            TextFormField(
              key: const ValueKey('layout_name'),
              initialValue: s.name,
              decoration: InputDecoration(labelText: l.layName, isDense: true),
              onChanged: (v) => onChanged(s.copyWith(name: v)),
            ),
            SwitchListTile(
              key: const ValueKey('layout_enabled'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(l.layEnabled),
              value: s.enabled,
              onChanged: (v) => onChanged(s.copyWith(enabled: v)),
            ),
            slider(
              'x',
              l.layPosX,
              Fmt.m(s.pose.x, digits: 2),
              s.pose.x,
              g.rearX - m,
              g.frontX + m,
              (v) => onChanged(s.copyWith(pose: s.pose.copyWith(x: v))),
            ),
            slider(
              'y',
              l.layPosY,
              Fmt.m(s.pose.y, digits: 2),
              s.pose.y,
              -g.halfWidth - m,
              g.halfWidth + m,
              (v) => onChanged(s.copyWith(pose: s.pose.copyWith(y: v))),
            ),
            slider(
              'z',
              l.layHeight,
              Fmt.m(s.pose.z, digits: 2),
              s.pose.z,
              0,
              math.max(g.height, 0.5) + m,
              (v) => onChanged(s.copyWith(pose: s.pose.copyWith(z: v))),
            ),
            slider(
              'yaw',
              l.layYaw,
              '${yawDeg.round()}°',
              yawDeg,
              -180,
              180,
              (v) => onChanged(
                s.copyWith(
                  pose: s.pose.copyWith(yaw: degToRad(v.roundToDouble())),
                ),
              ),
            ),
            slider(
              'fov',
              l.layFov,
              '${fovDeg.round()}°',
              fovDeg,
              5,
              360,
              (v) => onChanged(s.copyWith(fov: degToRad(v.roundToDouble()))),
            ),
            slider(
              'range',
              l.layMaxRange,
              Fmt.m(s.maxRange),
              s.maxRange,
              math.max(1, s.minRange + 0.5),
              rangeMax,
              (v) => onChanged(s.copyWith(maxRange: (v * 2).round() / 2)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverageCard extends StatelessWidget {
  const _CoverageCard(this.profile);

  final VehicleProfile profile;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final coverage = SensorLayout.zoneCoverage(profile);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          key: const ValueKey('layout_coverage'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.layCoverage, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(l.layCoverageNote, style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            for (final c in coverage)
              InfoRow(
                l.layZoneLabel(l.zoneKind(c.zone.kind), l.side(c.zone.side)),
                Fmt.percent(c.ratio),
                key: ValueKey('layout_cov_${c.zone.id}'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Araç çerçevesi (m) ↔ çizim alanı (piksel). Ekranda +X (ileri) yukarı,
/// +Y (sol) soldadır.
class LayoutTransform {
  const LayoutTransform(this.scale, this.origin);

  /// Aracı, çevresinde [margin] metre boşlukla alana sığdırır.
  factory LayoutTransform.fit(
    VehicleProfile profile,
    Size size, {
    double margin = 5,
  }) {
    final g = profile.geometry;
    var xMin = g.rearX;
    final t = g.trailerPolygon(0);
    if (t != null) {
      for (final p in t) {
        xMin = math.min(xMin, p.x);
      }
    }
    final xMax = g.frontX + margin;
    xMin -= margin;
    final yHalf = g.halfWidth + margin;
    final scale = math.min(
      size.height / (xMax - xMin),
      size.width / (2 * yHalf),
    );
    final cx = (xMin + xMax) / 2;
    return LayoutTransform(
      scale,
      Offset(size.width / 2, size.height / 2 + cx * scale),
    );
  }

  final double scale;

  /// Araç orijininin ekrandaki yeri.
  final Offset origin;

  Offset toScreen(Vec2 p) =>
      Offset(origin.dx - p.y * scale, origin.dy - p.x * scale);
}

/// Aracı, risk bölgelerini ve sensörlerin görüş alanlarını üstten çizer.
class SensorLayoutPainter extends CustomPainter {
  SensorLayoutPainter({
    required this.profile,
    required this.sensors,
    required this.selectedId,
    required this.scheme,
  });

  final VehicleProfile profile;
  final List<SensorConfiguration> sensors;
  final String? selectedId;
  final ColorScheme scheme;

  static Color typeColor(SensorType t) => switch (t) {
    SensorType.radar => const Color(0xFF1565C0),
    SensorType.lidar => const Color(0xFF00897B),
    SensorType.ultrasonic => const Color(0xFF6D4C41),
    SensorType.camera => const Color(0xFF8E24AA),
    _ => const Color(0xFF607D8B),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final t = LayoutTransform.fit(profile, size);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = scheme.surfaceContainerHighest,
    );
    Path path(List<Vec2> polygon) {
      final p = Path();
      for (var i = 0; i < polygon.length; i++) {
        final o = t.toScreen(polygon[i]);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      return p..close();
    }

    final g = profile.geometry;
    final trailer = g.trailer;
    // Risk bölgeleri.
    final zonePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = RiskStyle.of(RiskLevel.medium).color.withValues(alpha: 0.8);
    for (final z in profile.zones) {
      if (!z.enabled || z.polygon.length < 3) continue;
      final polygon = z.attachedToTrailer && trailer != null
          ? [for (final p in z.polygon) Vec2(p.x + trailer.hitchX, p.y)]
          : z.polygon;
      canvas.drawPath(path(polygon), zonePaint);
    }
    // Görüş alanları.
    for (final s in sensors) {
      if (!s.isPerception) continue;
      final poly = s.coveragePolygon();
      if (poly.length < 3) continue;
      final selected = s.id == selectedId;
      final c = typeColor(s.type);
      final p = path(poly);
      canvas.drawPath(
        p,
        Paint()
          ..color = c.withValues(
            alpha: !s.enabled
                ? 0.03
                : selected
                ? 0.28
                : 0.10,
          ),
      );
      canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? 2 : 1
          ..color = c.withValues(alpha: s.enabled ? 0.9 : 0.3),
      );
    }
    // Gövde.
    final body = Paint()..color = scheme.onSurface.withValues(alpha: 0.75);
    final tp = g.trailerPolygon(0);
    if (tp != null) canvas.drawPath(path(tp), body);
    canvas.drawPath(path(g.bodyPolygon), body);
    // İleri yön oku.
    final nose = t.toScreen(Vec2(g.frontX - 0.3, 0));
    final a = t.toScreen(Vec2(g.frontX - 1.1, 0.5));
    final b = t.toScreen(Vec2(g.frontX - 1.1, -0.5));
    canvas.drawPath(
      Path()
        ..moveTo(nose.dx, nose.dy)
        ..lineTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..close(),
      Paint()..color = scheme.surface,
    );
    // Sensör işaretleri.
    for (final s in sensors) {
      if (!s.isPerception) continue;
      final o = t.toScreen(s.pose.position);
      final selected = s.id == selectedId;
      final c = typeColor(s.type);
      final tip = t.toScreen(s.pose.position + Vec2.polar(0.9, s.pose.yaw));
      canvas.drawLine(
        o,
        tip,
        Paint()
          ..color = c
          ..strokeWidth = 2,
      );
      canvas.drawCircle(o, selected ? 9 : 6, Paint()..color = scheme.surface);
      canvas.drawCircle(
        o,
        selected ? 7 : 4.5,
        Paint()..color = s.enabled ? c : c.withValues(alpha: 0.35),
      );
      if (selected) {
        canvas.drawCircle(
          o,
          12,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = scheme.primary,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SensorLayoutPainter old) =>
      old.profile != profile ||
      old.sensors != sensors ||
      old.selectedId != selectedId ||
      old.scheme != scheme;
}

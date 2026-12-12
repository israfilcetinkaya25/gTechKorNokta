import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/geometry/polygon.dart';
import '../../core/geometry/pose2.dart';
import '../../core/math/vec2.dart';
import '../../domain/algorithms/alert_manager.dart';
import '../../domain/algorithms/perception_pipeline.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/objects.dart';
import '../../domain/models/vehicle.dart';
import '../../infrastructure/simulation/virtual_sensors.dart';

/// Radar ekranında gösterilecek katmanlar.
class RadarLayers {
  const RadarLayers({
    this.zones = true,
    this.coverage = false,
    this.raw = false,
    this.predictions = true,
    this.truth = false,
    this.lanes = true,
  });

  final bool zones;
  final bool coverage;
  final bool raw;
  final bool predictions;
  final bool truth;
  final bool lanes;

  RadarLayers copyWith({
    bool? zones,
    bool? coverage,
    bool? raw,
    bool? predictions,
    bool? truth,
    bool? lanes,
  }) => RadarLayers(
    zones: zones ?? this.zones,
    coverage: coverage ?? this.coverage,
    raw: raw ?? this.raw,
    predictions: predictions ?? this.predictions,
    truth: truth ?? this.truth,
    lanes: lanes ?? this.lanes,
  );
}

/// Yakınlaştırma/kaydırma durumunu dışarıdan (düğmelerle) yönetmek için.
class RadarViewController extends ChangeNotifier {
  double zoom = 1;
  Offset pan = Offset.zero;

  static const double minZoom = 0.35;
  static const double maxZoom = 8;

  void zoomBy(double factor) {
    zoom = (zoom * factor).clamp(minZoom, maxZoom);
    notifyListeners();
  }

  void reset() {
    zoom = 1;
    pan = Offset.zero;
    notifyListeners();
  }

  void set(double z, Offset p) {
    zoom = z.clamp(minZoom, maxZoom);
    pan = p;
    notifyListeners();
  }
}

/// Aracın üstten görünümlü 2B radar ekranı. Araç çerçevesinde çizer:
/// ileri yön ekranın yukarısıdır, aracın solu ekranın solundadır.
///
/// Çizim için algılama hattının çıktısını kullanır. [world] (simülasyonun
/// gerçek durumu) yalnızca şerit çizgileri, "gerçek konum" katmanı ve sahne
/// düzenleme içindir.
class RadarView extends StatefulWidget {
  const RadarView({
    super.key,
    required this.profile,
    required this.classLabel,
    this.output,
    this.world,
    this.alerts = ActiveAlerts.none,
    this.layers = const RadarLayers(),
    this.controller,
    this.interactive = true,
    this.viewRange,
    this.editMode = false,
    this.selectedObjectId,
    this.onTrackTap,
    this.onObjectSelected,
    this.onObjectMoved,
  });

  final VehicleProfile profile;
  final PipelineOutput? output;
  final SimWorldView? world;
  final ActiveAlerts alerts;
  final RadarLayers layers;
  final RadarViewController? controller;

  /// Görünümün yarı genişliği (m). null ise araç boyuna göre seçilir.
  final double? viewRange;

  /// false ise dokunma hareketleri kapalıdır (küçük önizlemeler).
  final bool interactive;

  /// true ise gerçek nesneler sürüklenerek taşınabilir.
  final bool editMode;
  final String? selectedObjectId;
  final String Function(ObjectClass c) classLabel;
  final void Function(TrackedObject track)? onTrackTap;
  final void Function(String? id)? onObjectSelected;
  final void Function(String id, Vec2 worldPosition)? onObjectMoved;

  @override
  State<RadarView> createState() => _RadarViewState();
}

class _RadarViewState extends State<RadarView> {
  late RadarViewController _ctrl;
  bool _ownsController = false;
  double _startZoom = 1;
  String? _dragId;
  Vec2 _dragOffset = Vec2.zero;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(RadarView old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      _detach();
      _attach();
    }
  }

  void _attach() {
    _ownsController = widget.controller == null;
    _ctrl = widget.controller ?? RadarViewController();
    _ctrl.addListener(_changed);
  }

  void _detach() {
    _ctrl.removeListener(_changed);
    if (_ownsController) _ctrl.dispose();
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  _RadarTransform _transform(Size size) => _RadarTransform.fit(
    size,
    widget.profile.geometry,
    _ctrl.zoom,
    _ctrl.pan,
    widget.viewRange,
  );

  SimulationObject? _hitObject(_RadarTransform t, Offset p) {
    final w = widget.world;
    if (w == null) return null;
    final world = w.ego.pose.toParent(t.toVehicle(p));
    SimulationObject? best;
    var bestD = double.infinity;
    for (final o in w.objects) {
      final d = o.pose.position.distanceTo(world);
      final reach = math.max(o.length, o.width) / 2 + 24 / t.scale;
      if (d < reach && d < bestD) {
        best = o;
        bestD = d;
      }
    }
    return best;
  }

  void _onTap(Size size, Offset p) {
    final t = _transform(size);
    if (widget.editMode) {
      widget.onObjectSelected?.call(_hitObject(t, p)?.id);
      return;
    }
    final out = widget.output;
    if (out == null || widget.onTrackTap == null) return;
    TrackedObject? best;
    var bestD = 32.0;
    for (final tr in out.tracks) {
      if (!tr.confirmed) continue;
      final d = (t.toScreen(tr.position) - p).distance;
      if (d < bestD) {
        best = tr;
        bestD = d;
      }
    }
    if (best != null) widget.onTrackTap!(best);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, c) {
        final size = Size(c.maxWidth, c.maxHeight);
        final paint = CustomPaint(
          size: size,
          painter: _RadarPainter(
            transform: _transform(size),
            profile: widget.profile,
            output: widget.output,
            world: widget.world,
            alerts: widget.alerts,
            layers: widget.layers,
            scheme: scheme,
            classLabel: widget.classLabel,
            editMode: widget.editMode,
            selectedObjectId: widget.selectedObjectId,
            textScaler: MediaQuery.textScalerOf(context),
          ),
        );
        if (!widget.interactive) return ClipRect(child: paint);
        return ClipRect(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => _onTap(size, d.localPosition),
            onScaleStart: (d) {
              _startZoom = _ctrl.zoom;
              _dragId = null;
              if (widget.editMode && d.pointerCount == 1) {
                final t = _transform(size);
                final hit = _hitObject(t, d.localFocalPoint);
                if (hit != null) {
                  final world = widget.world!.ego.pose.toParent(
                    t.toVehicle(d.localFocalPoint),
                  );
                  _dragId = hit.id;
                  _dragOffset = hit.pose.position - world;
                  widget.onObjectSelected?.call(hit.id);
                }
              }
            },
            onScaleUpdate: (d) {
              final id = _dragId;
              if (id != null && widget.world != null) {
                final t = _transform(size);
                final world = widget.world!.ego.pose.toParent(
                  t.toVehicle(d.localFocalPoint),
                );
                widget.onObjectMoved?.call(id, world + _dragOffset);
                return;
              }
              _ctrl.set(_startZoom * d.scale, _ctrl.pan + d.focalPointDelta);
            },
            onScaleEnd: (_) => _dragId = null,
            child: paint,
          ),
        );
      },
    );
  }
}

/// Araç çerçevesi (metre) ↔ ekran (piksel) dönüşümü.
class _RadarTransform {
  const _RadarTransform(this.center, this.scale);

  factory _RadarTransform.fit(
    Size size,
    VehicleGeometry g,
    double zoom,
    Offset pan,
    double? viewRange,
  ) {
    final total = g.length + (g.trailer?.length ?? 0);
    // Varsayılan görünüm: aracın çevresinde en az ~22 m.
    final range = viewRange ?? math.max(22.0, total * 1.6);
    final base = math.min(size.width, size.height) / (2 * range);
    final scale = base * zoom;
    // Aracın gövde ortası ekranın ortasına yakın dursun.
    final midX = (g.frontX + g.rearX - (g.trailer?.length ?? 0)) / 2;
    final center = Offset(size.width / 2, size.height / 2 + midX * scale) + pan;
    return _RadarTransform(center, scale);
  }

  final Offset center;

  /// Metre başına piksel.
  final double scale;

  Offset toScreen(Vec2 v) =>
      Offset(center.dx - v.y * scale, center.dy - v.x * scale);

  Vec2 toVehicle(Offset p) =>
      Vec2((center.dy - p.dy) / scale, (center.dx - p.dx) / scale);
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.transform,
    required this.profile,
    required this.output,
    required this.world,
    required this.alerts,
    required this.layers,
    required this.scheme,
    required this.classLabel,
    required this.editMode,
    required this.selectedObjectId,
    required this.textScaler,
  });

  final _RadarTransform transform;
  final VehicleProfile profile;
  final PipelineOutput? output;
  final SimWorldView? world;
  final ActiveAlerts alerts;
  final RadarLayers layers;
  final ColorScheme scheme;
  final String Function(ObjectClass c) classLabel;
  final bool editMode;
  final String? selectedObjectId;
  final TextScaler textScaler;

  Offset _s(Vec2 v) => transform.toScreen(v);

  Path _path(List<Vec2> polygon) {
    final path = Path();
    for (var i = 0; i < polygon.length; i++) {
      final p = _s(polygon[i]);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  void _text(
    Canvas canvas,
    String text,
    Offset at, {
    Color? color,
    double size = 11,
    FontWeight weight = FontWeight.w500,
    bool center = false,
    Color? background,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color ?? scheme.onSurfaceVariant,
          fontSize: size,
          fontWeight: weight,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    final o = center ? at - Offset(tp.width / 2, tp.height / 2) : at;
    if (background != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(o.dx - 3, o.dy - 1, tp.width + 6, tp.height + 2),
          const Radius.circular(4),
        ),
        Paint()..color = background,
      );
    }
    tp.paint(canvas, o);
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint, double dash) {
    final len = (b - a).distance;
    if (len < 1) return;
    final dir = (b - a) / len;
    for (var d = 0.0; d < len; d += dash * 2) {
      canvas.drawLine(a + dir * d, a + dir * math.min(d + dash, len), paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = scheme.surfaceContainerLowest,
    );
    _paintLanes(canvas, size);
    _paintGrid(canvas, size);
    if (layers.coverage) _paintCoverage(canvas);
    if (layers.zones) _paintZones(canvas);
    _paintEgo(canvas);
    if (layers.raw) _paintRaw(canvas);
    if (layers.truth || editMode) _paintTruth(canvas);
    _paintTracks(canvas);
  }

  void _paintGrid(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = scheme.outlineVariant.withValues(alpha: 0.7);
    // Halka aralığı ölçeğe göre seçilir (ekranda en az ~45 piksel).
    var step = 5.0;
    for (final s in const [1.0, 2.0, 5.0, 10.0, 20.0, 50.0]) {
      step = s;
      if (s * transform.scale >= 45) break;
    }
    final origin = _s(Vec2.zero);
    final maxR =
        (size.longestSide + (origin - size.center(Offset.zero)).distance) /
        transform.scale;
    for (var r = step; r <= maxR; r += step) {
      canvas.drawCircle(origin, r * transform.scale, line);
      final at = origin + Offset(4, -r * transform.scale - 14);
      if (at.dy > 0 && at.dy < size.height) {
        _text(canvas, '${r.toStringAsFixed(0)} m', at, size: 10);
      }
    }
  }

  void _paintLanes(Canvas canvas, Size size) {
    final w = world;
    if (!layers.lanes || w == null) return;
    final env = w.environment;
    if (env.layout != RoadLayoutType.straightRoad) return;
    final edge = Paint()
      ..strokeWidth = 2
      ..color = scheme.outline.withValues(alpha: 0.8);
    final inner = Paint()
      ..strokeWidth = 1.5
      ..color = scheme.outline.withValues(alpha: 0.6);
    final ego = w.ego.pose;
    for (var i = 0; i <= env.laneCount; i++) {
      final y = env.laneCenterY(0) - env.laneWidth / 2 + i * env.laneWidth;
      final a = _s(ego.toLocal(Vec2(ego.x - 150, y)));
      final b = _s(ego.toLocal(Vec2(ego.x + 150, y)));
      if (i == 0 || i == env.laneCount) {
        canvas.drawLine(a, b, edge);
      } else {
        _dashed(canvas, a, b, inner, 10);
      }
    }
  }

  void _paintCoverage(Canvas canvas) {
    final fill = Paint()..color = scheme.secondary.withValues(alpha: 0.06);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = scheme.secondary.withValues(alpha: 0.35);
    for (final s in profile.sensors) {
      if (!s.enabled || !s.isPerception) continue;
      final poly = s.coveragePolygon();
      if (poly.length < 3) continue;
      final path = _path(poly);
      canvas
        ..drawPath(path, fill)
        ..drawPath(path, stroke);
    }
  }

  List<Vec2> _zonePolygon(RiskZone z, double articulation) {
    final t = profile.geometry.trailer;
    if (!z.attachedToTrailer || t == null) return z.polygon;
    return Geometry.transform(z.polygon, Pose2(t.hitchX, 0, -articulation));
  }

  void _paintZones(Canvas canvas) {
    final articulation = output?.ego.articulation ?? 0;
    for (final z in profile.zones) {
      if (!z.enabled) continue;
      final level = alerts.levelFor(z.side);
      final active = level != RiskLevel.none && z.kind != ZoneKind.maneuver;
      final color = active ? RiskStyle.of(level).color : scheme.outline;
      final path = _path(_zonePolygon(z, articulation));
      final alpha = switch (z.kind) {
        ZoneKind.blindSpot => active ? 0.34 : 0.12,
        ZoneKind.warning => active ? 0.14 : 0.05,
        ZoneKind.maneuver => 0.04,
      };
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: alpha));
      if (z.kind == ZoneKind.blindSpot) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = active ? 2 : 1
            ..color = color.withValues(alpha: active ? 0.95 : 0.5),
        );
      }
    }
  }

  void _paintEgo(Canvas canvas) {
    final g = profile.geometry;
    final body = Paint()..color = scheme.secondary;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = scheme.onSurface;
    final ego = output?.ego ?? world?.ego;
    final trailer = g.trailerPolygon(ego?.articulation ?? 0);
    if (trailer != null) {
      final p = _path(trailer);
      canvas
        ..drawPath(p, Paint()..color = scheme.secondary.withValues(alpha: 0.7))
        ..drawPath(p, outline);
    }
    final r = math.min(0.35, g.width / 5) * transform.scale;
    final a = _s(Vec2(g.frontX, g.halfWidth));
    final b = _s(Vec2(g.rearX, -g.halfWidth));
    final rect = RRect.fromRectAndRadius(
      Rect.fromPoints(a, b),
      Radius.circular(r),
    );
    canvas
      ..drawRRect(rect, body)
      ..drawRRect(rect, outline);
    // Ön yönü gösteren ok.
    final tip = _s(Vec2(g.frontX - g.length * 0.08, 0));
    final l = _s(Vec2(g.frontX - g.length * 0.28, g.halfWidth * 0.55));
    final rr = _s(Vec2(g.frontX - g.length * 0.28, -g.halfWidth * 0.55));
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(l.dx, l.dy)
        ..lineTo(rr.dx, rr.dy)
        ..close(),
      Paint()..color = scheme.surfaceContainerLowest,
    );
    // Sinyal lambaları.
    final ind = ego?.indicator ?? TurnIndicator.none;
    if (ind != TurnIndicator.none) {
      final y = ind == TurnIndicator.left ? g.halfWidth : -g.halfWidth;
      final paint = Paint()..color = const Color(0xFFFFB300);
      final radius = math.max(3.0, 0.22 * transform.scale);
      canvas
        ..drawCircle(_s(Vec2(g.frontX - 0.2, y)), radius, paint)
        ..drawCircle(_s(Vec2(g.rearX + 0.2, y)), radius, paint);
    }
  }

  void _paintRaw(Canvas canvas) {
    final out = output;
    if (out == null) return;
    final paint = Paint()
      ..color = scheme.onSurfaceVariant.withValues(alpha: 0.7);
    for (final p in out.rawPoints) {
      canvas.drawCircle(_s(p.position), 2, paint);
    }
  }

  void _paintTruth(Canvas canvas) {
    final w = world;
    if (w == null) return;
    final ego = w.ego.pose;
    for (final o in w.objects) {
      final selected = o.id == selectedObjectId;
      final local = Pose2(0, 0, 0).compose(
        Pose2(
          ego.toLocal(o.pose.position).x,
          ego.toLocal(o.pose.position).y,
          o.pose.theta - ego.theta,
        ),
      );
      final box = Geometry.transform(
        Geometry.rect(-o.length / 2, o.length / 2, -o.width / 2, o.width / 2),
        local,
      );
      final path = _path(box);
      final color = selected ? scheme.primary : scheme.onSurfaceVariant;
      if (editMode) {
        canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.18));
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? 2.5 : 1.2
          ..color = color.withValues(alpha: selected ? 1 : 0.75),
      );
      if (editMode) {
        _text(
          canvas,
          classLabel(o.objectClass),
          _s(local.position) + const Offset(8, -18),
          color: color,
          background: scheme.surfaceContainerLowest.withValues(alpha: 0.85),
        );
      }
    }
  }

  void _paintTracks(Canvas canvas) {
    final out = output;
    if (out == null) return;
    for (final t in out.tracks) {
      final p = _s(t.position);
      final assessment = out.risk.assessmentForTrack(t.trackId);
      final level = assessment?.level ?? RiskLevel.none;
      final style = RiskStyle.of(level);
      final color = level == RiskLevel.none ? scheme.onSurface : style.color;

      if (!t.confirmed) {
        // Doğrulanmamış aday: küçük içi boş işaret.
        canvas.drawCircle(
          p,
          4,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = scheme.onSurfaceVariant.withValues(alpha: 0.6),
        );
        continue;
      }

      // Konum belirsizliği.
      canvas.drawCircle(
        p,
        math.max(6.0, t.positionStd * transform.scale),
        Paint()..color = color.withValues(alpha: 0.12),
      );

      // Tahmini hareket yolu (araca göre bağıl hızla 2 s).
      if (layers.predictions &&
          !t.bearingAmbiguous &&
          t.relativeVelocity.length > 0.5) {
        final end = _s(t.position + t.relativeVelocity * 2.0);
        final line = Paint()
          ..strokeWidth = 2
          ..color = color.withValues(alpha: 0.8);
        _dashed(canvas, p, end, line, 5);
        canvas.drawCircle(end, 2.5, Paint()..color = color);
      }

      _marker(canvas, p, t, color);

      final label = t.bearingAmbiguous
          ? '? ${t.range.toStringAsFixed(1)} m'
          : '${classLabel(t.objectClass)} ${t.range.toStringAsFixed(1)} m';
      _text(
        canvas,
        level.isHazard ? '⚠ $label' : label,
        p + const Offset(12, -8),
        color: level == RiskLevel.none ? scheme.onSurface : style.onColor,
        weight: level.isHazard ? FontWeight.w700 : FontWeight.w500,
        background: level == RiskLevel.none
            ? scheme.surfaceContainerLowest.withValues(alpha: 0.85)
            : style.color,
      );
    }
  }

  /// Nesne sınıfına göre farklı biçim: bilgi yalnızca renkle verilmez.
  void _marker(Canvas canvas, Offset p, TrackedObject t, Color color) {
    final fill = Paint()
      ..color = t.coasting ? color.withValues(alpha: 0.45) : color;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = scheme.surfaceContainerLowest;
    const r = 8.0;
    Path path;
    if (t.bearingAmbiguous) {
      path = Path()
        ..moveTo(p.dx, p.dy - r)
        ..lineTo(p.dx + r, p.dy)
        ..lineTo(p.dx, p.dy + r)
        ..lineTo(p.dx - r, p.dy)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color,
      );
      return;
    }
    switch (t.objectClass) {
      case ObjectClass.pedestrian || ObjectClass.animal:
        path = Path()..addOval(Rect.fromCircle(center: p, radius: r - 1));
      case ObjectClass.bicycle || ObjectClass.motorcycle:
        path = Path()
          ..moveTo(p.dx, p.dy - r)
          ..lineTo(p.dx + r, p.dy + r * 0.8)
          ..lineTo(p.dx - r, p.dy + r * 0.8)
          ..close();
      case ObjectClass.car || ObjectClass.truck || ObjectClass.bus:
        final h = t.objectClass == ObjectClass.car ? r : r * 1.4;
        path = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: p, width: r * 1.3, height: h * 2),
              const Radius.circular(3),
            ),
          );
      case ObjectClass.staticObstacle ||
          ObjectClass.barrier ||
          ObjectClass.wall ||
          ObjectClass.trafficCone:
        path = Path()
          ..addRect(
            Rect.fromCenter(center: p, width: r * 1.6, height: r * 1.6),
          );
      case ObjectClass.unknown:
        path = Path()
          ..moveTo(p.dx, p.dy - r)
          ..lineTo(p.dx + r, p.dy)
          ..lineTo(p.dx, p.dy + r)
          ..lineTo(p.dx - r, p.dy)
          ..close();
    }
    canvas
      ..drawPath(path, fill)
      ..drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.output != output ||
      old.world != world ||
      old.transform.scale != transform.scale ||
      old.transform.center != transform.center ||
      old.profile != profile ||
      old.layers != layers ||
      old.alerts != alerts ||
      old.scheme != scheme ||
      old.editMode != editMode ||
      old.selectedObjectId != selectedObjectId;
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/session_controller.dart';
import '../../domain/algorithms/perception_pipeline.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/objects.dart';
import '../../domain/models/risk.dart';
import '../common/mode_widgets.dart';
import '../common/widgets.dart';
import '../more/more_screens.dart' show sensorIcon;
import '../radar/radar_screen.dart' show showTrackDetails;

/// Analiz ekranlarının ortak iskeleti: kaynak etiketleri ve oturum yokken
/// gösterilen not. Ekranlar hattın ARA değerlerini gösterir; yeni hesap
/// yapmaz.
class _AnalysisScaffold extends ConsumerWidget {
  const _AnalysisScaffold({required this.title, required this.builder});

  final String title;
  final List<Widget> Function(
    BuildContext context,
    SessionState session,
    PipelineOutput out,
  )
  builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider);
    final out = session.output;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...sourceTags(context, session),
              Text(
                '${l.mode(session.mode)} · ${Fmt.s(session.time)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (out == null)
            Text(l.anNoSession, key: const ValueKey('analysis_empty'))
          else
            ...builder(context, session, out),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Füzyon

/// Sensör füzyonu: hangi sensör ne kadar katkı verdi, neler atıldı, araç
/// hareketi nasıl kestirildi.
class FusionScreen extends ConsumerWidget {
  const FusionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final kmh = ref.watch(settingsProvider.select((s) => s.speedUnitKmh));
    return _AnalysisScaffold(
      title: l.titleFusion,
      builder: (context, session, out) {
        final f = out.fusion;
        final ego = out.ego;
        final tracks = out.tracks;
        final confirmed = tracks.where((t) => t.confirmed).length;
        final coasting = tracks.where((t) => t.confirmed && t.coasting).length;
        return [
          Text(l.anFusionNote, style: Theme.of(context).textTheme.bodySmall),
          SectionTitle(l.anSinceStart),
          InfoRow(l.anFramesProcessed, '${f.framesProcessed}'),
          InfoRow(l.anDetections, '${f.detections}'),
          InfoRow(l.anOutliers, '${f.outliersRejected}'),
          InfoRow(l.anSelfDetections, '${f.selfDetectionsRejected}'),
          InfoRow(l.anFramesDroppedStale, '${f.framesDroppedStale}'),
          InfoRow(l.anFramesDroppedUnknown, '${f.framesDroppedUnknownSensor}'),
          SectionTitle(l.anTracks),
          Text(
            l.anTracksSummary(
              '$coasting',
              '$confirmed',
              '${tracks.length - confirmed}',
            ),
          ),
          SectionTitle(l.anEgoEstimate),
          InfoRow(l.dashEgoSpeed, Fmt.speed(ego.speed, kmh: kmh)),
          InfoRow(l.anYawRate, l.radPerSec(ego.yawRate.toStringAsFixed(3))),
          InfoRow(l.anManeuver, l.maneuver(ego.maneuver)),
          InfoRow(
            l.anConfidence,
            ego.isEstimate ? Fmt.percent(ego.confidence) : l.notMeasured,
          ),
          SectionTitle(l.anBySensor),
          for (final s in session.profile.sensors)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(sensorIcon(s.type)),
              title: Text(s.name),
              subtitle: Text(
                '${l.sensorType(s.type)} · ${l.dataSource(s.source)} · '
                '${l.connection(out.sensorStatus[s.id]?.state ?? SensorConnectionState.connecting, out.sensorStatus[s.id]?.frameStatus ?? FrameStatus.ok)}',
              ),
              trailing: Text(
                s.isPerception
                    ? l.anDetectionCount('${f.detectionsBySensor[s.id] ?? 0}')
                    : '–',
              ),
            ),
        ];
      },
    );
  }
}

// ------------------------------------------------------------------- Takip

/// Nesne takibi: her takibin durumu, belirsizliği ve kaynağı.
class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final kmh = ref.watch(settingsProvider.select((s) => s.speedUnitKmh));
    return _AnalysisScaffold(
      title: l.titleTracking,
      builder: (context, session, out) {
        final tracks = [...out.tracks]
          ..sort((a, b) {
            if (a.confirmed != b.confirmed) return a.confirmed ? -1 : 1;
            return a.range.compareTo(b.range);
          });
        if (tracks.isEmpty) return [Text(l.anNoTracks)];
        return [
          for (final t in tracks)
            _TrackCard(
              track: t,
              assessment: out.risk.assessmentForTrack(t.trackId),
              kmh: kmh,
            ),
        ];
      },
    );
  }
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.track,
    required this.assessment,
    required this.kmh,
  });

  final TrackedObject track;
  final RiskAssessment? assessment;
  final bool kmh;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = track;
    // Eksi sıfır ("-0.0") gösterilmez.
    String f(double v) => (v.abs() < 0.05 ? 0.0 : v).toStringAsFixed(1);
    return Card(
      key: ValueKey('track_${t.trackId}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showTrackDetails(context, t, assessment, kmh: kmh),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l.radarTrackTitle('${t.trackId}')} · '
                      '${l.objectClass(t.objectClass)}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  if (assessment != null) RiskBadge(assessment!.level),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  TagChip(t.synthetic ? l.syntheticTag : l.realTag),
                  TagChip(t.confirmed ? l.anConfirmed : l.anTentative),
                  if (t.rangeIsEstimate) TagChip(l.estimateTag),
                  if (t.coasting) TagChip(l.radarCoasting),
                  if (t.bearingAmbiguous) TagChip(l.radarBearingAmbiguous),
                ],
              ),
              const SizedBox(height: 6),
              InfoRow(
                l.anPosition,
                '${l.anXY(f(t.position.x), f(t.position.y))} m '
                '(± ${Fmt.m(t.positionStd)})',
              ),
              InfoRow(
                l.anVelocity,
                l.anMpsXY(f(t.velocity.x), f(t.velocity.y)),
              ),
              InfoRow(
                l.anRelVelocity,
                l.anMpsXY(f(t.relativeVelocity.x), f(t.relativeVelocity.y)),
              ),
              InfoRow(
                l.anVelocityStd,
                '± ${l.anMpsXY(f(t.velocityStd.x), f(t.velocityStd.y))}',
              ),
              InfoRow(l.radarConfidence, Fmt.percent(t.confidence)),
              InfoRow(
                l.radarTrackAge,
                '${Fmt.s(t.age)} · ${l.anHits}: ${t.hits}',
              ),
              InfoRow(l.radarSensors, t.sensorIds.join(', ')),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------- Risk

/// Risk analizi: taraf başına seviye ve her değerlendirmenin dayandığı ara
/// değerler (TTC, en küçük mesafe, yaklaşma hızı, nedenler, güven).
class RiskAnalysisScreen extends ConsumerWidget {
  const RiskAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final kmh = ref.watch(settingsProvider.select((s) => s.speedUnitKmh));
    return _AnalysisScaffold(
      title: l.titleRisk,
      builder: (context, session, out) {
        final risk = out.risk;
        final list = [...risk.assessments]
          ..sort((a, b) => b.level.priority.compareTo(a.level.priority));
        return [
          Row(
            children: [
              RiskBadge(risk.overall, large: true),
              const SizedBox(width: 8),
              TagChip(l.experimentalTag),
            ],
          ),
          const SizedBox(height: 6),
          Text(l.anRiskNote, style: Theme.of(context).textTheme.bodySmall),
          SectionTitle(l.anBySide),
          for (final side in ZoneSide.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(child: Text(l.side(side))),
                  RiskBadge(risk.levelFor(side)),
                ],
              ),
            ),
          SectionTitle(l.anAssessments),
          if (list.isEmpty) Text(l.anNoAssessments),
          for (final a in list) _AssessmentCard(a, kmh: kmh),
        ];
      },
    );
  }
}

class _AssessmentCard extends StatelessWidget {
  const _AssessmentCard(this.a, {required this.kmh});

  final RiskAssessment a;
  final bool kmh;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final id = a.trackId;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    id == null
                        ? '${l.side(a.side)} · ${l.anZoneLevel}'
                        : '${l.side(a.side)} · '
                              '${l.radarTrackTitle('$id')} · '
                              '${l.objectClass(a.objectClass)}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                RiskBadge(a.level),
              ],
            ),
            const SizedBox(height: 4),
            TagChip(a.synthetic ? l.syntheticTag : l.realTag),
            const SizedBox(height: 4),
            for (final r in a.reasons)
              Text('• ${l.reason(r, a.side, a.objectClass)}'),
            if (id != null) ...[
              const SizedBox(height: 6),
              InfoRow(l.anCurrentDistance, Fmt.m(a.currentDistance)),
              InfoRow(l.anClosingSpeed, Fmt.speed(a.closingSpeed, kmh: kmh)),
              InfoRow(
                l.radarTtc,
                a.ttc == null ? l.radarTtcNone : Fmt.s(a.ttc),
              ),
              InfoRow(l.radarMinDistance, Fmt.m(a.minDistance)),
              InfoRow(l.anTimeOfMinDistance, Fmt.s(a.timeOfMinDistance)),
              if (a.zoneIds.isNotEmpty)
                InfoRow(l.anZones, a.zoneIds.join(', ')),
            ],
            InfoRow(l.anConfidence, Fmt.percent(a.confidence)),
          ],
        ),
      ),
    );
  }
}

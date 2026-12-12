import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/session_controller.dart';
import '../../domain/models/enums.dart';
import '../common/mode_widgets.dart';
import '../common/widgets.dart';
import '../radar/radar_view.dart';

/// Ana kontrol paneli: etkin profil, çalışma modu, risk, sensör ve
/// performans özeti.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final session = ref.watch(sessionProvider);
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(sessionProvider.notifier);
    final services = ref.watch(appServicesProvider);
    final out = session.output;
    final risk = out?.risk.overall ?? RiskLevel.none;
    final statuses = out?.sensorStatus.values.toList() ?? const [];
    final active = statuses.where((s) => s.isHealthy).length;
    final faulty = statuses
        .where(
          (s) =>
              s.state == SensorConnectionState.fault ||
              s.state == SensorConnectionState.stale ||
              s.frameStatus == FrameStatus.blocked,
        )
        .length;
    final total = session.profile.sensors.where((s) => s.enabled).length;
    final healthOk = faulty == 0 && services.databaseError == null;
    final statusText = switch (session.status) {
      SessionStatus.idle => l.dashSessionIdle,
      SessionStatus.running => l.dashSessionRunning,
      SessionStatus.paused => l.dashSessionPaused,
      SessionStatus.finished => l.dashSessionFinished,
    };
    final hazards = [
      for (final a in out?.risk.assessments ?? const [])
        if (a.level != RiskLevel.none && a.primaryReason != null) a,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l.appTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: TagChip(l.researchBadge, color: Colors.white70),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.dashRisk,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Wrap(spacing: 6, children: sourceTags(context, session)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RiskBadge(risk, large: true),
                  const SizedBox(height: 10),
                  Text(
                    session.usesSimulation
                        ? '$statusText · ${session.scenario.name}'
                        : statusText,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (session.status == SessionStatus.finished)
                        FilledButton.icon(
                          onPressed: controller.reset,
                          icon: const Icon(Icons.restart_alt),
                          label: Text(l.reset),
                        )
                      else if (session.isRunning)
                        FilledButton.icon(
                          onPressed: controller.pause,
                          icon: const Icon(Icons.pause),
                          label: Text(l.pause),
                        )
                      else
                        FilledButton.icon(
                          onPressed: controller.start,
                          icon: const Icon(Icons.play_arrow),
                          label: Text(
                            session.status == SessionStatus.paused
                                ? l.resume
                                : l.start,
                          ),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => context.go('/radar'),
                        icon: const Icon(Icons.radar),
                        label: Text(l.dashOpenRadar),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.go('/radar'),
                child: IgnorePointer(
                  child: RadarView(
                    profile: session.profile,
                    output: out,
                    world: session.world,
                    alerts: session.alerts,
                    classLabel: l.objectClass,
                    interactive: false,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              final columns = c.maxWidth >= 620 ? 4 : 2;
              final w = (c.maxWidth - (columns - 1) * 10) / columns;
              final tiles = [
                StatTile(
                  icon: Icons.local_shipping_outlined,
                  label: l.dashActiveProfile,
                  value: session.profile.name,
                  onTap: () => context.go('/vehicles'),
                ),
                StatTile(
                  icon: Icons.tune,
                  label: l.dashMode,
                  value: l.mode(session.mode),
                  onTap: () => showModePicker(context),
                ),
                StatTile(
                  icon: Icons.track_changes,
                  label: l.dashTargets,
                  value: '${out?.confirmedTrackCount ?? 0}',
                  onTap: () => context.go('/radar'),
                ),
                StatTile(
                  icon: Icons.sensors,
                  label: l.dashSensors,
                  value: out == null
                      ? l.dashSensorsValue('–', '$total')
                      : l.dashSensorsValue('$active', '$total'),
                  onTap: () => context.push('/more/sensors'),
                ),
                StatTile(
                  icon: Icons.speed,
                  label: l.dashEgoSpeed,
                  value: Fmt.speed(
                    out?.ego.speed.abs(),
                    kmh: settings.speedUnitKmh,
                  ),
                ),
                StatTile(
                  icon: Icons.alt_route,
                  label: l.radarHeading,
                  value: out == null ? '–' : l.maneuver(out.ego.maneuver),
                ),
                StatTile(
                  icon: healthOk
                      ? Icons.health_and_safety_outlined
                      : Icons.error_outline,
                  label: l.dashHealth,
                  value: healthOk
                      ? l.dashHealthOk
                      : faulty > 0
                      ? l.dashHealthIssues('$faulty')
                      : l.errorWithMessage('DB'),
                  onTap: () => context.push('/more/sensors'),
                ),
                StatTile(
                  icon: Icons.memory,
                  label: l.dashPerformance,
                  value: out == null
                      ? '–'
                      : l.dashPerformanceValue(
                          (session.pipelineMicros / 1000).toStringAsFixed(1),
                          session.tickHz.toStringAsFixed(0),
                        ),
                ),
              ];
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [for (final t in tiles) SizedBox(width: w, child: t)],
              );
            },
          ),
          SectionTitle(l.dashTopRisks),
          if (hazards.isEmpty)
            Padding(
              padding: const EdgeInsets.all(4),
              child: Text(l.dashNoRisks),
            )
          else
            for (final a in hazards.take(4))
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: RiskBadge(a.level),
                  title: Text(
                    l.reason(a.primaryReason!, a.side, a.objectClass),
                  ),
                  subtitle: Text(
                    [
                      if (a.currentDistance != null) Fmt.m(a.currentDistance),
                      if (a.ttc != null)
                        l.alertTtcValue(a.ttc!.toStringAsFixed(1)),
                    ].join(' · '),
                  ),
                ),
              ),
          const SizedBox(height: 12),
          if (session.mode != OperatingMode.fullSimulation) ...[
            ModeNote(session.mode),
            const SizedBox(height: 12),
          ],
          const DisclaimerCard(),
        ],
      ),
    );
  }
}

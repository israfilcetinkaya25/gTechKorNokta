import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/session_controller.dart';
import '../../app/theme.dart';
import '../../domain/models/app_models.dart';
import '../../domain/models/enums.dart';
import '../common/export_ui.dart';
import '../common/widgets.dart';

/// Depolama durumu ve olay günlüğü. Sayılamayan değer null kalır.
class StorageHealth {
  const StorageHealth({
    required this.databaseBytes,
    required this.alerts,
    required this.sessions,
    required this.frames,
    required this.testResults,
    required this.logs,
  });

  final int? databaseBytes;
  final int alerts;
  final int sessions;
  final int frames;
  final int testResults;
  final List<LogEntry> logs;
}

final storageHealthProvider = FutureProvider.autoDispose<StorageHealth>((
  ref,
) async {
  ref.watch(alertLogRevisionProvider);
  ref.watch(sessionListRevisionProvider);
  ref.watch(testResultsRevisionProvider);
  final s = ref.read(appServicesProvider);
  return StorageHealth(
    databaseBytes: await s.storage.databaseSizeBytes(),
    alerts: await s.alerts.count(),
    sessions: (await s.sessions.getSessions(limit: 100000)).length,
    frames: await s.sessions.frameCount(),
    testResults: (await s.sessions.getTestResults(limit: 100000)).length,
    logs: await s.logs.recent(limit: 200),
  );
});

/// Sistem sağlığı ve hatalar: veri tabanı, algılama döngüsü, sensörler,
/// saklanan kayıtlar ve olay günlüğü.
class SystemHealthScreen extends ConsumerWidget {
  const SystemHealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final services = ref.read(appServicesProvider);
    final session = ref.watch(sessionProvider);
    final storage = ref.watch(storageHealthProvider);
    final dbError = services.databaseError;

    final enabled = [
      for (final s in session.profile.sensors)
        if (s.enabled) s,
    ];
    final status = session.output?.sensorStatus;
    var active = 0;
    var stale = 0;
    var other = 0;
    final faulty = <String>[];
    if (status != null) {
      for (final s in enabled) {
        switch (status[s.id]?.state) {
          case SensorConnectionState.active:
            active++;
          case SensorConnectionState.stale:
            stale++;
          case SensorConnectionState.fault:
            faulty.add(s.name);
          default:
            other++;
        }
      }
    }
    final statusText = switch (session.status) {
      SessionStatus.idle => l.dashSessionIdle,
      SessionStatus.running => l.dashSessionRunning,
      SessionStatus.paused => l.dashSessionPaused,
      SessionStatus.finished => l.dashSessionFinished,
    };
    final ok = RiskStyle.of(RiskLevel.none);
    final bad = RiskStyle.of(RiskLevel.sensorFault);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.titleSystemHealth),
        actions: [
          IconButton(
            key: const ValueKey('health_refresh'),
            tooltip: l.hlthRefresh,
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(storageHealthProvider),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SectionTitle(l.hlthDatabase),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        dbError == null ? ok.icon : Icons.error_outline,
                        color: dbError == null
                            ? ok.color
                            : theme.colorScheme.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          dbError == null ? l.hlthDbOk : l.hlthDbMemory,
                          key: const ValueKey('health_db'),
                        ),
                      ),
                    ],
                  ),
                  if (dbError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      l.errorWithMessage(dbError),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  InfoRow(
                    l.setStorageUsed,
                    switch (storage.value?.databaseBytes) {
                      final int b => formatBytes(b),
                      null => '–',
                    },
                  ),
                ],
              ),
            ),
          ),
          SectionTitle(l.hlthLoop),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                children: [
                  InfoRow(l.hlthState, statusText),
                  InfoRow(l.dashMode, l.mode(session.mode)),
                  InfoRow(l.hlthSessionTime, Fmt.s(session.time)),
                  InfoRow(
                    l.hlthTickRate,
                    session.isRunning && session.tickHz > 0
                        ? '${session.tickHz.toStringAsFixed(0)} Hz'
                        : '–',
                  ),
                  InfoRow(
                    l.hlthPipelineTime,
                    session.output == null
                        ? '–'
                        : '${(session.pipelineMicros / 1000).toStringAsFixed(1)} ms',
                  ),
                ],
              ),
            ),
          ),
          SectionTitle(l.hlthSensors),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                key: const ValueKey('health_sensors'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InfoRow(l.hlthSensorTotal, '${enabled.length}'),
                  if (status == null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        l.hlthNoSession,
                        style: theme.textTheme.bodySmall,
                      ),
                    )
                  else ...[
                    InfoRow(l.hlthSensorActive, '$active'),
                    InfoRow(l.hlthSensorStale, '$stale'),
                    InfoRow(l.hlthSensorFault, '${faulty.length}'),
                    InfoRow(l.hlthSensorOther, '$other'),
                    if (faulty.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(bad.icon, size: 18, color: bad.color),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(l.hlthFaultList(faulty.join(', '))),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
          ...storage.when(
            loading: () => [
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
            error: (e, _) => [Text(l.errorWithMessage('$e'))],
            data: (d) => [
              SectionTitle(l.hlthRecords),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Column(
                    key: const ValueKey('health_records'),
                    children: [
                      InfoRow(l.hlthAlertCount, '${d.alerts}'),
                      InfoRow(l.hlthSessionCount, '${d.sessions}'),
                      InfoRow(l.hlthFrameCount, '${d.frames}'),
                      InfoRow(l.hlthTestCount, '${d.testResults}'),
                    ],
                  ),
                ),
              ),
              SectionTitle(
                l.hlthLogs,
                trailing: TextButton(
                  key: const ValueKey('health_clear_logs'),
                  onPressed: d.logs.isEmpty
                      ? null
                      : () async {
                          await services.logs.clear();
                          ref.invalidate(storageHealthProvider);
                        },
                  child: Text(l.hlthClearLogs),
                ),
              ),
              if (d.logs.isEmpty)
                Text(l.hlthNoLogs)
              else
                for (final e in d.logs) _LogRow(e),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow(this.entry);

  final LogEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, color) = switch (entry.level) {
      'error' => (Icons.error_outline, theme.colorScheme.error),
      'warning' => (
        Icons.warning_amber_rounded,
        RiskStyle.of(RiskLevel.medium).color,
      ),
      _ => (Icons.info_outline, theme.colorScheme.onSurfaceVariant),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${Fmt.time(entry.time)} · ${entry.tag}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(entry.message, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/session_controller.dart';
import '../../domain/algorithms/session_export.dart';
import '../../domain/models/app_models.dart';
import '../../domain/models/enums.dart';
import '../common/mode_widgets.dart';
import '../common/widgets.dart';
import '../more/settings_screen.dart' show AboutScreen;

/// Rapor yönetimi: kayıtlı oturumlar, yeniden oynatma ve CSV / JSON dışa
/// aktarma.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  static String _size(int bytes) => bytes < 1024
      ? '$bytes B'
      : bytes < 1024 * 1024
      ? '${(bytes / 1024).toStringAsFixed(1)} kB'
      : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  static String _stamp(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${t.year}${two(t.month)}${two(t.day)}_'
        '${two(t.hour)}${two(t.minute)}${two(t.second)}';
  }

  /// İçeriği üretir, dışa aktarır ve sonucu kullanıcıya bildirir.
  static Future<void> _export(
    BuildContext context,
    WidgetRef ref, {
    required String fileName,
    required String mimeType,
    required Future<String> Function() build,
  }) async {
    final l = context.l10n;
    try {
      final file = await ref
          .read(appServicesProvider)
          .exporter
          .export(
            fileName: fileName,
            content: await build(),
            mimeType: mimeType,
          );
      if (context.mounted) {
        showSnack(context, l.repExported(file.name, _size(file.bytes)));
      }
    } catch (e) {
      if (context.mounted) showSnack(context, l.repExportFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final services = ref.read(appServicesProvider);
    final settings = ref.watch(settingsProvider);
    final sessions = ref.watch(sessionListProvider);
    final session = ref.watch(sessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.titleReports),
        actions: [
          PopupMenuButton<int>(
            key: const ValueKey('reports_menu'),
            onSelected: (v) {
              final stamp = _stamp(DateTime.now());
              if (v == 0) {
                _export(
                  context,
                  ref,
                  fileName: 'gtech_sessions_$stamp.csv',
                  mimeType: 'text/csv',
                  build: () async => SessionExport.sessionsCsv(
                    await services.sessions.getSessions(limit: 1000),
                  ),
                );
              } else {
                _export(
                  context,
                  ref,
                  fileName: 'gtech_alerts_$stamp.csv',
                  mimeType: 'text/csv',
                  build: () async => SessionExport.alertsCsv(
                    await services.alerts.query(limit: 100000),
                  ),
                );
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 0, child: Text(l.repExportAllSessions)),
              PopupMenuItem(value: 1, child: Text(l.repExportAllAlerts)),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (session.isReplay) ...[
            ReplayPanel(session: session),
            const SizedBox(height: 8),
          ],
          SwitchListTile(
            key: const ValueKey('reports_record'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.setRecordSessions),
            subtitle: Text(l.repRecordHint),
            value: settings.recordSessions,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .change((s) => s.copyWith(recordSessions: v)),
          ),
          Text(l.repExportNote, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          sessions.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('$e'),
            data: (list) => list.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(l.repNoSessions),
                  )
                : Column(children: [for (final s in list) _SessionCard(s)]),
          ),
        ],
      ),
    );
  }
}

class _SessionCard extends ConsumerWidget {
  const _SessionCard(this.s);

  final SimulationSession s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final services = ref.read(appServicesProvider);
    final playable = s.recorded && s.frameCount > 0;
    final stamp = ReportsScreen._stamp(s.startedAt);

    Future<void> play() async {
      final ok = await ref.read(sessionProvider.notifier).loadReplay(s.id);
      if (!context.mounted) return;
      if (!ok) showSnack(context, l.repNoFrames);
    }

    Future<void> delete() async {
      final ok = await confirmDialog(
        context,
        title: l.delete,
        body: l.repDeleteConfirm,
      );
      if (!ok) return;
      if (ref.read(sessionProvider).replay?.id == s.id) {
        await ref.read(sessionProvider.notifier).exitReplay();
      }
      await services.sessions.deleteSession(s.id);
      ref.read(sessionListRevisionProvider.notifier).bump();
    }

    return Card(
      key: ValueKey('session_${s.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(modeIcon(s.mode)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.repSessionOf(Fmt.time(s.startedAt), l.mode(s.mode)),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                PopupMenuButton<int>(
                  key: ValueKey('session_menu_${s.id}'),
                  onSelected: (v) {
                    switch (v) {
                      case 0:
                        ReportsScreen._export(
                          context,
                          ref,
                          fileName: 'gtech_session_$stamp.json',
                          mimeType: 'application/json',
                          build: () async => SessionExport.sessionJson(
                            s,
                            alerts: await services.alerts.query(
                              limit: 100000,
                              sessionId: s.id,
                            ),
                            frames: playable
                                ? await services.sessions.getFrames(s.id)
                                : null,
                            exportedAt: DateTime.now(),
                            appVersion: AboutScreen.version,
                          ),
                        );
                      case 1:
                        ReportsScreen._export(
                          context,
                          ref,
                          fileName: 'gtech_frames_$stamp.csv',
                          mimeType: 'text/csv',
                          build: () async => SessionExport.framesCsv(
                            await services.sessions.getFrames(s.id),
                          ),
                        );
                      case 2:
                        ReportsScreen._export(
                          context,
                          ref,
                          fileName: 'gtech_alerts_$stamp.csv',
                          mimeType: 'text/csv',
                          build: () async => SessionExport.alertsCsv(
                            await services.alerts.query(
                              limit: 100000,
                              sessionId: s.id,
                            ),
                          ),
                        );
                      case 3:
                        delete();
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 0, child: Text(l.repExportJson)),
                    if (playable)
                      PopupMenuItem(
                        value: 1,
                        child: Text(l.repExportFramesCsv),
                      ),
                    PopupMenuItem(value: 2, child: Text(l.repExportAlertsCsv)),
                    PopupMenuItem(value: 3, child: Text(l.delete)),
                  ],
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Yalnızca telefon sensörleriyle yapılan oturumda sentetik
                // veri yoktur.
                if (s.mode != OperatingMode.phoneSensors)
                  TagChip(l.syntheticTag),
                if (!s.synthetic)
                  TagChip(l.realTag, color: theme.colorScheme.primary),
                TagChip(playable ? l.repRecorded : l.repSummaryOnly),
                RiskBadge(s.maxLevel),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                children: [
                  if (s.scenarioId != null)
                    InfoRow(l.dashScenario, s.scenarioId!),
                  InfoRow(l.dashActiveProfile, s.profile?.name ?? s.profileId),
                  InfoRow(l.repDuration, Fmt.s(s.duration)),
                  InfoRow(
                    '${l.repFrames} · ${l.repAlerts}',
                    '${s.frameCount} · ${s.alertCount}',
                  ),
                ],
              ),
            ),
            if (playable)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: ValueKey('session_play_${s.id}'),
                  onPressed: play,
                  icon: const Icon(Icons.play_circle_outline),
                  label: Text(l.repPlay),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Oynatma denetimleri: başlat / duraklat, başa dön, hız, ilerleme, çıkış.
class ReplayPanel extends ConsumerWidget {
  const ReplayPanel({super.key, required this.session});

  final SessionState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final ctrl = ref.read(sessionProvider.notifier);
    final rec = session.replay;
    if (rec == null) return const SizedBox.shrink();
    final total = rec.duration;
    final finished = session.status == SessionStatus.finished;
    return Card(
      key: const ValueKey('replay_panel'),
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.repReplaying(Fmt.time(rec.startedAt)),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Wrap(spacing: 6, children: sourceTags(context, session)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: total <= 0 ? 0 : (session.time / total).clamp(0, 1),
            ),
            const SizedBox(height: 4),
            Text(
              finished
                  ? l.repReplayFinished
                  : l.repReplayProgress(
                      session.time.toStringAsFixed(1),
                      total.toStringAsFixed(1),
                    ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (finished)
                  FilledButton.icon(
                    onPressed: ctrl.reset,
                    icon: const Icon(Icons.restart_alt),
                    label: Text(l.reset),
                  )
                else
                  FilledButton.icon(
                    key: const ValueKey('replay_start'),
                    onPressed: session.isRunning ? ctrl.pause : ctrl.start,
                    icon: Icon(
                      session.isRunning ? Icons.pause : Icons.play_arrow,
                    ),
                    label: Text(session.isRunning ? l.pause : l.start),
                  ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/radar'),
                  icon: const Icon(Icons.radar),
                  label: Text(l.repOpenRadar),
                ),
                TextButton(
                  key: const ValueKey('replay_exit'),
                  onPressed: ctrl.exitReplay,
                  child: Text(l.repExitReplay),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              children: [
                for (final f in const [0.5, 1.0, 2.0, 4.0])
                  ChoiceChip(
                    label: Text(
                      l.simSpeedValue(f == 0.5 ? '0.5' : '${f.toInt()}'),
                    ),
                    selected: session.speedFactor == f,
                    onSelected: (_) => ctrl.setSpeedFactor(f),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(l.modeReplayNote, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

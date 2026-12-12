import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/test_center_controller.dart';
import '../../app/theme.dart';
import '../../domain/algorithms/session_export.dart';
import '../../domain/models/app_models.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/scenario.dart';
import '../common/export_ui.dart';
import '../common/widgets.dart';
import '../more/settings_screen.dart' show AboutScreen;

/// Test sonucunun durum rengi ve simgesi.
({Color color, IconData icon}) testStatusStyle(
  BuildContext context,
  bool? p,
) => switch (p) {
  true => (color: RiskStyle.of(RiskLevel.none).color, icon: Icons.check_circle),
  false => (color: RiskStyle.of(RiskLevel.critical).color, icon: Icons.cancel),
  null => (
    color: Theme.of(context).colorScheme.onSurfaceVariant,
    icon: Icons.remove_circle_outline,
  ),
};

String testStatusText(AppLocalizations l, bool? passed) => switch (passed) {
  true => l.tstPassed,
  false => l.tstFailed,
  null => l.tstNoExpectation,
};

/// 0–1 arası oranı iki ondalıkla yazar; bilinmiyorsa "–".
String ratioText(double? v) => v == null ? '–' : v.toStringAsFixed(2);

String _failureText(AppLocalizations l, String code) => switch (code) {
  'expectedHazardNotRaised' => l.tstFailExpectedHazard,
  'unexpectedHazard' => l.tstFailUnexpectedHazard,
  'expectedSideNotRaised' => l.tstFailExpectedSide,
  'expectedSensorFaultNotRaised' => l.tstFailExpectedFault,
  _ => code,
};

/// Test ve doğrulama merkezi: senaryolar arayüzsüz koşulur, ölçütler
/// simülasyonun referans verisine karşı hesaplanır ve saklanır.
class TestCenterScreen extends ConsumerWidget {
  const TestCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final state = ref.watch(testCenterProvider);
    final ctrl = ref.read(testCenterProvider.notifier);
    final scenarios = [
      ...ref.watch(builtInScenariosProvider),
      ...ref.watch(customScenariosProvider),
    ];
    // Profil değişince satırlardaki "son koşu" da değişsin.
    final active = ref.watch(activeProfileProvider);
    ref.watch(allProfilesProvider);
    final results = ref.watch(testResultsProvider).value ?? const [];
    final services = ref.read(appServicesProvider);

    TestResult? latestFor(SimulationScenario s) {
      final profileId = ctrl.profileFor(s).id;
      for (final r in results) {
        if (r.scenarioId == s.id && r.profileId == profileId) return r;
      }
      return null;
    }

    Future<void> run(List<SimulationScenario> list) async {
      final n = await ctrl.run(list);
      if (context.mounted && list.length > 1) {
        showSnack(context, l.tstBatchDone('$n'));
      }
    }

    String nameOf(String? id) {
      for (final s in scenarios) {
        if (s.id == id) return s.name;
      }
      return id ?? '';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.titleTestCenter),
        actions: [
          PopupMenuButton<int>(
            key: const ValueKey('tests_menu'),
            onSelected: (v) async {
              final stamp = exportStamp(DateTime.now());
              switch (v) {
                case 0:
                  await runExport(
                    context,
                    ref,
                    fileName: 'gtech_tests_$stamp.csv',
                    mimeType: 'text/csv',
                    build: () async => SessionExport.testResultsCsv(
                      await services.sessions.getTestResults(limit: 100000),
                    ),
                  );
                case 1:
                  await runExport(
                    context,
                    ref,
                    fileName: 'gtech_tests_$stamp.json',
                    mimeType: 'application/json',
                    build: () async => SessionExport.testResultsJson(
                      await services.sessions.getTestResults(limit: 100000),
                      exportedAt: DateTime.now(),
                      appVersion: AboutScreen.version,
                    ),
                  );
                case 2:
                  final ok = await confirmDialog(
                    context,
                    title: l.tstClear,
                    body: l.tstClearConfirm,
                  );
                  if (ok) await ctrl.clearResults();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 0, child: Text(l.tstExportCsv)),
              PopupMenuItem(value: 1, child: Text(l.tstExportJson)),
              PopupMenuItem(
                value: 2,
                enabled: !state.running,
                child: Text(l.tstClear),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(
            children: [
              TagChip(l.syntheticTag),
              const SizedBox(width: 6),
              TagChip(l.experimentalTag),
            ],
          ),
          const SizedBox(height: 6),
          Text(l.tstNote, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            key: const ValueKey('tests_profile_mode'),
            segments: [
              ButtonSegment(value: false, label: Text(l.tstProfileOwn)),
              ButtonSegment(
                value: true,
                label: Text(
                  '${l.tstProfileActive}: ${active.name}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            selected: {state.useActiveProfile},
            onSelectionChanged: state.running
                ? null
                : (s) => ctrl.setUseActiveProfile(s.first),
          ),
          const SizedBox(height: 12),
          if (state.running) ...[
            LinearProgressIndicator(
              value: state.total == 0 ? null : state.done / state.total,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.tstProgress(
                      '${state.done}',
                      nameOf(state.currentScenarioId),
                      '${state.total}',
                    ),
                    key: const ValueKey('tests_progress'),
                  ),
                ),
                TextButton.icon(
                  key: const ValueKey('tests_cancel'),
                  onPressed: state.cancelRequested ? null : ctrl.cancel,
                  icon: const Icon(Icons.stop),
                  label: Text(l.stop),
                ),
              ],
            ),
          ] else
            FilledButton.icon(
              key: const ValueKey('tests_run_all'),
              onPressed: () => run(scenarios),
              icon: const Icon(Icons.playlist_play),
              label: Text('${l.tstRunAll} (${scenarios.length})'),
            ),
          const SizedBox(height: 12),
          for (final s in scenarios)
            _ScenarioTestCard(
              scenario: s,
              result: latestFor(s),
              error: state.errors[s.id],
              busy: state.running,
              current: state.running && state.currentScenarioId == s.id,
              onRun: () => run([s]),
            ),
        ],
      ),
    );
  }
}

class _ScenarioTestCard extends StatelessWidget {
  const _ScenarioTestCard({
    required this.scenario,
    required this.result,
    required this.error,
    required this.busy,
    required this.current,
    required this.onRun,
  });

  final SimulationScenario scenario;
  final TestResult? result;
  final String? error;
  final bool busy;
  final bool current;
  final VoidCallback onRun;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final r = result;
    final style = r == null ? null : testStatusStyle(context, r.passed);
    final subtitle = error != null
        ? l.tstRunError(error!)
        : r == null
        ? l.tstNotRun
        : '${testStatusText(l, r.passed)} · '
              '${l.tstPrecision} ${ratioText(r.metric('precision'))} · '
              '${l.tstRecall} ${ratioText(r.metric('recall'))}';
    return Card(
      key: ValueKey('test_${scenario.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        shape: const Border(),
        leading: Icon(
          error != null
              ? Icons.error_outline
              : style?.icon ?? Icons.radio_button_unchecked,
          color: error != null
              ? theme.colorScheme.error
              : style?.color ?? theme.colorScheme.outline,
        ),
        title: Text(scenario.name),
        subtitle: Text(subtitle),
        trailing: current
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                key: ValueKey('test_run_${scenario.id}'),
                tooltip: l.tstRunOne,
                icon: const Icon(Icons.play_arrow),
                onPressed: busy ? null : onRun,
              ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: r == null
            ? [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    scenario.description,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ]
            : [TestResultDetails(r)],
      ),
    );
  }
}

/// Bir test sonucunun bütün ölçütleri. Ölçülemeyen değer "–" gösterilir.
class TestResultDetails extends StatelessWidget {
  const TestResultDetails(this.result, {super.key});

  final TestResult result;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final r = result;
    final m = r.metrics;
    final reasons = ((m['failureReasons'] as List?) ?? const []).cast<String>();
    final levels = ((m['maxLevelBySide'] as Map?) ?? const {}).entries
        .map((e) {
          final side = enumByName(ZoneSide.values, e.key, ZoneSide.left);
          final level = enumByName(RiskLevel.values, e.value, RiskLevel.none);
          return '${l.side(side)}: ${l.riskLevel(level)}';
        })
        .join(', ');
    final compute = r.metric('computeMicros');
    final delay = r.metric('alertDelay');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            TagChip(r.synthetic ? l.syntheticTag : l.realTag),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${l.tstLastRun}: ${Fmt.time(r.time)}',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
        for (final code in reasons)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _failureText(l, code),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        const SizedBox(height: 4),
        InfoRow(
          l.tstProfile,
          '${m['profileName'] ?? r.profileId} · ${l.vehicleType(r.vehicleType)}',
        ),
        InfoRow(l.tstMaxLevels, levels.isEmpty ? '–' : levels),
        InfoRow(
          l.tstCounts,
          '${m['truePositives'] ?? '–'} / ${m['falsePositives'] ?? '–'} / '
          '${m['falseNegatives'] ?? '–'}',
        ),
        InfoRow(l.tstPrecision, ratioText(r.metric('precision'))),
        InfoRow(l.tstRecall, ratioText(r.metric('recall'))),
        InfoRow(l.tstF1, ratioText(r.metric('f1'))),
        InfoRow(l.tstPositionMae, Fmt.m(r.metric('positionMae'), digits: 2)),
        InfoRow(
          l.tstVelocityMae,
          r.metric('velocityMae') == null
              ? '–'
              : '${r.metric('velocityMae')!.toStringAsFixed(2)} m/s',
        ),
        InfoRow(
          l.tstFirstHazard,
          Fmt.s(r.metric('firstHazardTime'), digits: 2),
        ),
        InfoRow(
          l.tstReferenceHazard,
          Fmt.s(r.metric('referenceHazardTime'), digits: 2),
        ),
        InfoRow(
          l.tstAlertDelay,
          delay == null
              ? '–'
              : '${delay >= 0 ? '+' : '−'}${delay.abs().toStringAsFixed(2)} s',
        ),
        InfoRow(l.tstFalseAlarm, Fmt.percent(r.metric('falseAlarmRate'))),
        InfoRow(l.tstIdSwitches, '${m['idSwitches'] ?? '–'}'),
        InfoRow(l.repFrames, '${m['frameCount'] ?? '–'}'),
        InfoRow(l.tstSeed, '${m['seed'] ?? '–'}'),
        InfoRow(
          l.tstCompute,
          compute == null ? '–' : '${(compute / 1000).toStringAsFixed(0)} ms',
        ),
      ],
    );
  }
}

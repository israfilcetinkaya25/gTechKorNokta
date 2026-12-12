import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../domain/algorithms/test_statistics.dart';
import '../../domain/models/app_models.dart';
import '../common/widgets.dart';
import 'test_center_screen.dart';

/// İstatistik ekranının verisi: test özeti, uyarı ve oturum sayımları.
class StatisticsData {
  const StatisticsData({
    required this.tests,
    required this.alerts,
    required this.sessions,
  });

  final TestSummary tests;
  final AlertCounts alerts;
  final SessionCounts sessions;
}

final statisticsProvider = FutureProvider<StatisticsData>((ref) async {
  ref.watch(alertLogRevisionProvider);
  ref.watch(sessionListRevisionProvider);
  final results = await ref.watch(testResultsProvider.future);
  final services = ref.read(appServicesProvider);
  return StatisticsData(
    tests: TestStatistics.summarize(results),
    alerts: TestStatistics.countAlerts(
      await services.alerts.query(limit: 100000),
    ),
    sessions: TestStatistics.countSessions(
      await services.sessions.getSessions(limit: 100000),
    ),
  );
});

/// İstatistikler. Doğruluk ölçütleri yalnızca referans verisi bulunan
/// senaryo testlerinden hesaplanır; gerçek veri için yalnızca kayıt sayımı
/// gösterilir.
class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(statisticsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.titleStatistics)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l.errorWithMessage('$e'))),
        data: (d) => ListView(
          padding: const EdgeInsets.all(12),
          children: [
            _TestsSection(d.tests),
            const SizedBox(height: 8),
            _AlertsSection(d.alerts),
            const SizedBox(height: 8),
            _SessionsSection(d.sessions),
            const SizedBox(height: 8),
            SectionTitle(l.statRealTitle),
            Text(
              l.statRealNote,
              key: const ValueKey('stat_real_note'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _TestsSection extends StatelessWidget {
  const _TestsSection(this.t);

  final TestSummary t;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final delay = t.meanAlertDelay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l.statTestsTitle, trailing: TagChip(l.syntheticTag)),
        if (t.latest.isEmpty) ...[
          Text(l.statNoTests, key: const ValueKey('stat_no_tests')),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.push('/more/tests'),
            icon: const Icon(Icons.fact_check_outlined),
            label: Text(l.statOpenTests),
          ),
        ] else ...[
          Text(
            l.statLatestNote('${t.latest.length}', '${t.totalRuns}'),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                key: const ValueKey('stat_tests'),
                children: [
                  InfoRow(l.tstPassed, '${t.passed}'),
                  InfoRow(l.tstFailed, '${t.failed}'),
                  InfoRow(l.tstNoExpectation, '${t.noExpectation}'),
                  InfoRow(
                    l.tstCounts,
                    '${t.truePositives} / ${t.falsePositives} / '
                    '${t.falseNegatives}',
                  ),
                  InfoRow(l.tstPrecision, ratioText(t.precision)),
                  InfoRow(l.tstRecall, ratioText(t.recall)),
                  InfoRow(
                    l.statMeanPositionMae,
                    Fmt.m(t.meanPositionMae, digits: 2),
                  ),
                  InfoRow(
                    l.statMeanVelocityMae,
                    t.meanVelocityMae == null
                        ? '–'
                        : '${t.meanVelocityMae!.toStringAsFixed(2)} m/s',
                  ),
                  InfoRow(
                    l.statMeanDelay,
                    delay == null
                        ? '–'
                        : '${delay >= 0 ? '+' : '−'}'
                              '${delay.abs().toStringAsFixed(2)} s',
                  ),
                  InfoRow(
                    l.statMeanFalseAlarm,
                    Fmt.percent(t.meanFalseAlarmRate),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(l.statPerScenario, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          for (final r in t.latest) _ScenarioBars(r),
        ],
      ],
    );
  }
}

class _ScenarioBars extends StatelessWidget {
  const _ScenarioBars(this.r);

  final TestResult r;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final style = testStatusStyle(context, r.passed);
    Widget bar(String label, double? v) => Row(
      children: [
        SizedBox(
          width: 84,
          child: Text(label, style: theme.textTheme.bodySmall),
        ),
        Expanded(
          child: v == null
              ? const SizedBox(height: 6)
              : LinearProgressIndicator(
                  value: v.clamp(0, 1).toDouble(),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            ratioText(v),
            textAlign: TextAlign.end,
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(style.icon, size: 16, color: style.color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${r.metrics['scenarioName'] ?? r.scenarioId} · '
                  '${r.metrics['profileName'] ?? r.profileId}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              Text(
                testStatusText(l, r.passed),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 4),
          bar(l.tstPrecision, r.metric('precision')),
          const SizedBox(height: 3),
          bar(l.tstRecall, r.metric('recall')),
        ],
      ),
    );
  }
}

class _AlertsSection extends StatelessWidget {
  const _AlertsSection(this.a);

  final AlertCounts a;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final head = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final bold = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );
    TableRow row(Widget first, String real, String synthetic, TextStyle? s) =>
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: first,
            ),
            Text(real, textAlign: TextAlign.end, style: s),
            Text(synthetic, textAlign: TextAlign.end, style: s),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l.statAlertsTitle),
        if (a.realTotal + a.syntheticTotal == 0)
          Text(l.statNoAlerts)
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Table(
                key: const ValueKey('stat_alerts'),
                columnWidths: const {
                  0: FlexColumnWidth(3),
                  1: FlexColumnWidth(2),
                  2: FlexColumnWidth(2),
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  row(
                    Text(l.statLevel, style: head),
                    l.realTag,
                    l.syntheticTag,
                    head,
                  ),
                  for (final level in a.levels)
                    row(
                      Align(
                        alignment: Alignment.centerLeft,
                        child: RiskBadge(level),
                      ),
                      '${a.real[level] ?? 0}',
                      '${a.synthetic[level] ?? 0}',
                      theme.textTheme.bodyMedium,
                    ),
                  row(
                    Text(l.statTotal, style: bold),
                    '${a.realTotal}',
                    '${a.syntheticTotal}',
                    bold,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SessionsSection extends StatelessWidget {
  const _SessionsSection(this.s);

  final SessionCounts s;

  static String _duration(double seconds) {
    final total = seconds.round();
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final sec = total % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(h)}:${two(m)}:${two(sec)}';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l.statSessionsTitle),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Column(
              key: const ValueKey('stat_sessions'),
              children: [
                InfoRow(
                  '${l.statSessionCount} · ${l.statSimulation}',
                  '${s.synthetic}',
                ),
                InfoRow(
                  '${l.statTotalDuration} · ${l.statSimulation}',
                  _duration(s.syntheticDuration),
                ),
                InfoRow(
                  '${l.statSessionCount} · ${l.statRealOrHybrid}',
                  '${s.real}',
                ),
                InfoRow(
                  '${l.statTotalDuration} · ${l.statRealOrHybrid}',
                  _duration(s.realDuration),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

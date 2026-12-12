import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/risk.dart';
import '../common/widgets.dart';

final _dbSizeProvider = FutureProvider.autoDispose<int?>((ref) {
  ref.watch(alertLogRevisionProvider);
  return ref.read(appServicesProvider).storage.databaseSizeBytes();
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);
    final services = ref.read(appServicesProvider);
    final theme = Theme.of(context);
    final size = ref.watch(_dbSizeProvider).value;
    const defaults = RiskConfig();

    Widget slider(
      String label,
      double value,
      double min,
      double max,
      String unit,
      RiskConfig Function(RiskConfig c, double v) apply,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(child: Text(label)),
              Text(
                '${value.toStringAsFixed(1)} $unit',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        Slider(
          value: value.clamp(min, max).toDouble(),
          min: min,
          max: max,
          divisions: ((max - min) * 10).round(),
          label: '${value.toStringAsFixed(1)} $unit',
          onChanged: (v) => ctrl.setRisk((c) => apply(c, v)),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.titleSettings)),
      body: ListView(
        children: [
          _Header(l.setAppearance),
          ListTile(
            title: Text(l.setTheme),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'system', label: Text(l.setThemeSystem)),
                  ButtonSegment(value: 'light', label: Text(l.setThemeLight)),
                  ButtonSegment(value: 'dark', label: Text(l.setThemeDark)),
                ],
                selected: {s.themeMode},
                onSelectionChanged: (v) =>
                    ctrl.change((x) => x.copyWith(themeMode: v.first)),
              ),
            ),
          ),
          ListTile(
            title: Text(l.setLanguage),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'tr', label: Text(l.setLanguageTr)),
                  ButtonSegment(value: 'en', label: Text(l.setLanguageEn)),
                ],
                selected: {s.localeCode},
                onSelectionChanged: (v) =>
                    ctrl.change((x) => x.copyWith(localeCode: v.first)),
              ),
            ),
          ),
          ListTile(
            title: Text(l.setSpeedUnit),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('km/h')),
                  ButtonSegment(value: false, label: Text('m/s')),
                ],
                selected: {s.speedUnitKmh},
                onSelectionChanged: (v) =>
                    ctrl.change((x) => x.copyWith(speedUnitKmh: v.first)),
              ),
            ),
          ),
          _Header(l.setAlerts),
          SwitchListTile(
            title: Text(l.setSound),
            value: s.soundEnabled,
            onChanged: (v) => ctrl.change((x) => x.copyWith(soundEnabled: v)),
          ),
          SwitchListTile(
            title: Text(l.setVibration),
            value: s.vibrationEnabled,
            onChanged: (v) =>
                ctrl.change((x) => x.copyWith(vibrationEnabled: v)),
          ),
          SwitchListTile(
            title: Text(l.setSpeech),
            value: s.speechEnabled,
            onChanged: (v) => ctrl.change((x) => x.copyWith(speechEnabled: v)),
          ),
          ListTile(
            title: Text(l.setMinLevel),
            subtitle: Text(l.setMinLevelHint),
            trailing: DropdownButton<RiskLevel>(
              value: s.minimumAlertLevel,
              onChanged: (v) => ctrl.change(
                (x) => x.copyWith(minimumAlertLevel: v ?? x.minimumAlertLevel),
              ),
              items: [
                for (final lv in const [
                  RiskLevel.low,
                  RiskLevel.medium,
                  RiskLevel.high,
                  RiskLevel.critical,
                ])
                  DropdownMenuItem(value: lv, child: Text(l.riskLevel(lv))),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.volume_up_outlined),
            title: Text(l.setTestAlert),
            onTap: () => services.alertOutput.emit(
              AlertEvent(
                id: 'test',
                wallTime: DateTime.now(),
                sessionTime: 0,
                level: RiskLevel.critical,
                side: ZoneSide.right,
                reason: RiskReason.inBlindSpot,
                synthetic: true,
                channels: {
                  if (s.soundEnabled) AlertChannelType.sound,
                  if (s.vibrationEnabled) AlertChannelType.vibration,
                  if (s.speechEnabled) AlertChannelType.speech,
                },
              ),
              speech: l.speechCritical(l.sideRight),
              localeCode: s.localeCode,
            ),
          ),
          _Header(l.setRisk, tag: l.experimentalTag),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(l.setRiskNote, style: theme.textTheme.bodySmall),
          ),
          slider(
            l.setTtcCritical,
            s.riskConfig.ttcCritical,
            0.5,
            3,
            's',
            (c, v) => c.copyWith(ttcCritical: v),
          ),
          slider(
            l.setTtcHigh,
            s.riskConfig.ttcHigh,
            1,
            5,
            's',
            (c, v) => c.copyWith(ttcHigh: v),
          ),
          slider(
            l.setTtcMedium,
            s.riskConfig.ttcMedium,
            1.5,
            8,
            's',
            (c, v) => c.copyWith(ttcMedium: v),
          ),
          slider(
            l.setHighDistance,
            s.riskConfig.highDistance,
            0.3,
            3,
            'm',
            (c, v) => c.copyWith(highDistance: v),
          ),
          slider(
            l.setProximity,
            s.riskConfig.proximityDistance,
            0.5,
            4,
            'm',
            (c, v) => c.copyWith(proximityDistance: v),
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: Text(l.setRestoreDefaults),
            onTap: () => ctrl.setRisk((_) => defaults),
          ),
          _Header(l.setPerformance),
          SwitchListTile(
            title: Text(l.setPerformanceMode),
            subtitle: Text(l.setPerformanceModeHint),
            value: s.performanceMode,
            onChanged: (v) =>
                ctrl.change((x) => x.copyWith(performanceMode: v)),
          ),
          _Header(l.setData),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(l.setPrivacyNote, style: theme.textTheme.bodySmall),
          ),
          SwitchListTile(
            title: Text(l.setRecordSessions),
            subtitle: Text(l.setRecordSessionsHint),
            value: s.recordSessions,
            onChanged: (v) => ctrl.change((x) => x.copyWith(recordSessions: v)),
          ),
          ListTile(
            title: Text(l.setRetention),
            trailing: DropdownButton<int>(
              value: const [0, 7, 30, 90].contains(s.retentionDays)
                  ? s.retentionDays
                  : 30,
              onChanged: (v) => ctrl.change(
                (x) => x.copyWith(retentionDays: v ?? x.retentionDays),
              ),
              items: [
                for (final d in const [7, 30, 90])
                  DropdownMenuItem(
                    value: d,
                    child: Text(l.setRetentionDays('$d')),
                  ),
                DropdownMenuItem(value: 0, child: Text(l.setRetentionForever)),
              ],
            ),
          ),
          ListTile(
            title: Text(l.setStorageUsed),
            subtitle: services.databaseError == null
                ? null
                : Text(l.errorWithMessage(services.databaseError!)),
            trailing: Text(
              size == null
                  ? l.notMeasured
                  : '${(size / 1024).toStringAsFixed(0)} kB',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever_outlined),
            title: Text(l.setClearHistory),
            onTap: () async {
              final ok = await confirmDialog(
                context,
                title: l.setClearHistory,
                body: l.setClearHistoryConfirm,
              );
              if (!ok) return;
              await services.storage.clearHistory();
              ref.read(alertLogRevisionProvider.notifier).bump();
              if (context.mounted) showSnack(context, l.deleted);
            },
          ),
          _Header(l.sectionApp),
          ListTile(
            leading: const Icon(Icons.replay),
            title: Text(l.setShowOnboarding),
            onTap: () {
              ctrl.change((x) => x.copyWith(onboardingDone: false));
              context.go('/onboarding');
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text, {this.tag});

  final String text;
  final String? tag;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: SectionTitle(text, trailing: tag == null ? null : TagChip(tag!)),
  );
}

/// Proje ve ekip bilgisi, ilkeler ve sınırlamalar.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String version = '0.10.0';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.titleAbout)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Icon(Icons.radar, size: 48, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.appTitle,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(l.appSubtitle),
                  ],
                ),
              ),
            ],
          ),
          SectionTitle(l.aboutProject),
          Text(l.aboutProjectBody),
          SectionTitle(l.aboutTeam),
          Text(l.teamName),
          SectionTitle(l.aboutLimitations),
          Text(l.aboutLimitationsBody),
          const SizedBox(height: 12),
          const DisclaimerCard(),
          SectionTitle(l.aboutVersion),
          const Text(version),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: l.appTitle,
              applicationVersion: version,
            ),
            icon: const Icon(Icons.article_outlined),
            label: Text(l.aboutLicenses),
          ),
        ],
      ),
    );
  }
}

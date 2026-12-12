import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/session_controller.dart';
import '../../app/theme.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/risk.dart';
import '../../domain/models/sensor.dart';
import '../common/mode_widgets.dart';
import '../common/widgets.dart';

/// "Diğer" menüsü: bütün ekranlara giriş. Henüz geliştirilmemiş ekranlar,
/// ekleneceği aşama numarasıyla açıkça belirtilir.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget item(IconData icon, String title, String route) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(route),
    );
    Widget soon(IconData icon, String title, int phase) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(l.moreComingPhase('$phase')),
      enabled: false,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.navMore)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionTitle(l.sectionPerception),
          ),
          item(Icons.sensors, l.titleSensorCenter, '/more/sensors'),
          item(Icons.history, l.titleAlertHistory, '/more/alerts'),
          item(Icons.photo_camera_outlined, l.titleCamera, '/more/camera'),
          item(Icons.hub_outlined, l.titleFusion, '/more/fusion'),
          item(Icons.track_changes, l.titleTracking, '/more/tracking'),
          item(Icons.analytics_outlined, l.titleRisk, '/more/risk'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionTitle(l.sectionVehicle),
          ),
          item(
            Icons.edit_location_alt_outlined,
            l.titleSensorLayout,
            '/more/layout',
          ),
          item(Icons.straighten, l.titleCalibration, '/more/calibration'),
          soon(Icons.handyman_outlined, l.titleMountingGuide, 13),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionTitle(l.sectionData),
          ),
          item(Icons.fact_check_outlined, l.titleTestCenter, '/more/tests'),
          item(Icons.bar_chart, l.titleStatistics, '/more/statistics'),
          item(Icons.description_outlined, l.titleReports, '/more/reports'),
          item(
            Icons.monitor_heart_outlined,
            l.titleSystemHealth,
            '/more/health',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionTitle(l.sectionApp),
          ),
          item(Icons.settings_outlined, l.titleSettings, '/more/settings'),
          item(Icons.info_outline, l.titleAbout, '/more/about'),
        ],
      ),
    );
  }
}

IconData sensorIcon(SensorType t) => switch (t) {
  SensorType.camera => Icons.photo_camera_outlined,
  SensorType.radar => Icons.radar,
  SensorType.lidar => Icons.blur_circular,
  SensorType.ultrasonic => Icons.wifi_tethering,
  SensorType.tof => Icons.straighten,
  SensorType.imu => Icons.screen_rotation_alt,
  SensorType.gps => Icons.gps_fixed,
  SensorType.magnetometer => Icons.explore_outlined,
  SensorType.wheelSpeed => Icons.speed,
  SensorType.steeringAngle => Icons.swap_horiz,
  SensorType.articulationAngle => Icons.rv_hookup,
  _ => Icons.sensors,
};

/// Sensör yönetim merkezi: her sensörün kaynağı, durumu, son veri zamanı
/// ve veri kaybı. Sensörler tek tek kapatılıp açılabilir.
class SensorCenterScreen extends ConsumerWidget {
  const SensorCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider);
    final ctrl = ref.read(sessionProvider.notifier);
    final sensors = session.profile.sensors;
    final status = session.output?.sensorStatus ?? const {};
    final now = session.time;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.titleSensorCenter)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(l.sensNoDataVsNoTarget, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          if (session.phone != null) ...[
            PhoneLiveCard(
              data: session.phone!,
              kmh: ref.watch(settingsProvider.select((s) => s.speedUnitKmh)),
            ),
            const SizedBox(height: 8),
          ],
          if (sensors.isEmpty) Text(l.sensNoneConfigured),
          for (final s in sensors)
            _SensorCard(
              config: s,
              status: status[s.id],
              now: now,
              enabled: ctrl.sensorManager.isSensorEnabled(s.id),
              onEnabled: (v) => ctrl.setSensorEnabled(s.id, v),
            ),
        ],
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  const _SensorCard({
    required this.config,
    required this.status,
    required this.now,
    required this.enabled,
    required this.onEnabled,
  });

  final SensorConfiguration config;
  final SensorStatus? status;
  final double now;
  final bool enabled;
  final ValueChanged<bool> onEnabled;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final s = config;
    final st = status;
    final state = !enabled
        ? SensorConnectionState.disabled
        : st?.state ?? SensorConnectionState.connecting;
    final frame = st?.frameStatus ?? FrameStatus.ok;
    final level = switch (state) {
      SensorConnectionState.fault => RiskLevel.sensorFault,
      SensorConnectionState.stale => RiskLevel.medium,
      SensorConnectionState.active =>
        frame == FrameStatus.ok ? RiskLevel.none : RiskLevel.medium,
      _ => RiskLevel.insufficientData,
    };
    final style = RiskStyle.of(level);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        shape: const Border(),
        leading: Icon(sensorIcon(s.type)),
        title: Text(s.name),
        subtitle: Row(
          children: [
            Icon(style.icon, size: 16, color: style.color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                '${l.connection(state, frame)} · ${l.dataSource(s.source)}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        trailing: Switch(value: enabled, onChanged: onEnabled),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          InfoRow(l.sensId, s.id),
          InfoRow(l.sectionVehicle, l.sensorType(s.type)),
          InfoRow(
            l.sensLastData,
            st?.lastFrameTime == null
                ? l.sensNever
                : l.agoSeconds(
                    (now - st!.lastFrameTime!).clamp(0, 999).toStringAsFixed(2),
                  ),
          ),
          InfoRow(l.sensFrames, '${st?.framesReceived ?? 0}'),
          InfoRow(l.sensLoss, Fmt.percent(st?.lossRatio)),
          InfoRow(l.sensRate, '${s.rateHz.toStringAsFixed(0)} Hz'),
          InfoRow(l.sensLatency, '${(s.latency * 1000).toStringAsFixed(0)} ms'),
          InfoRow(
            l.sensPosition,
            '${s.pose.x.toStringAsFixed(2)}, ${s.pose.y.toStringAsFixed(2)}, '
            '${s.pose.z.toStringAsFixed(2)} m',
          ),
          if (s.isPerception) ...[
            InfoRow(l.sensYaw, Fmt.deg(s.pose.yaw)),
            InfoRow(l.sensFov, Fmt.deg(s.fov)),
            InfoRow(
              l.sensRange,
              '${s.minRange.toStringAsFixed(1)} – '
              '${s.maxRange.toStringAsFixed(1)} m',
            ),
            InfoRow(l.sensNoise, '± ${Fmt.m(s.rangeNoiseStd, digits: 2)}'),
            InfoRow(l.sensMissProbability, Fmt.percent(s.missProbability)),
          ],
          if ((st?.message ?? '').isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(st!.message, style: theme.textTheme.bodySmall),
            ),
        ],
      ),
    );
  }
}

/// Uyarı geçmişi. Gerçek ve simülasyon kaynaklı uyarılar etiketlenir ve
/// ayrı süzülebilir.
class AlertHistoryScreen extends ConsumerStatefulWidget {
  const AlertHistoryScreen({super.key});

  @override
  ConsumerState<AlertHistoryScreen> createState() => _AlertHistoryState();
}

class _AlertHistoryState extends ConsumerState<AlertHistoryScreen> {
  bool? _synthetic;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final async = ref.watch(alertHistoryProvider(_synthetic));
    return Scaffold(
      appBar: AppBar(
        title: Text(l.titleAlertHistory),
        actions: [
          IconButton(
            tooltip: l.alertClearAll,
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () async {
              final ok = await confirmDialog(
                context,
                title: l.alertClearAll,
                body: l.alertClearConfirm,
              );
              if (!ok) return;
              await ref.read(appServicesProvider).alerts.clear();
              ref.read(alertLogRevisionProvider.notifier).bump();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 0, label: Text(l.alertFilterAll)),
                ButtonSegment(value: 1, label: Text(l.alertFilterSimulated)),
                ButtonSegment(value: 2, label: Text(l.alertFilterReal)),
              ],
              selected: {
                _synthetic == null
                    ? 0
                    : _synthetic!
                    ? 1
                    : 2,
              },
              onSelectionChanged: (s) => setState(
                () => _synthetic = switch (s.first) {
                  1 => true,
                  2 => false,
                  _ => null,
                },
              ),
            ),
          ),
          Expanded(
            child: async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(l.errorWithMessage('$e'))),
              data: (events) => events.isEmpty
                  ? Center(child: Text(l.alertEmpty))
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: events.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) => _AlertTile(events[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile(this.event);

  final AlertEvent event;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final e = event;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                RiskBadge(e.level),
                const SizedBox(width: 8),
                TagChip(e.synthetic ? l.syntheticTag : l.realTag),
                const Spacer(),
                Text(Fmt.time(e.wallTime), style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            Text(l.reason(e.reason, e.side, e.objectClass)),
            const SizedBox(height: 4),
            Text(
              [
                if (e.distance != null)
                  l.alertDistanceValue(e.distance!.toStringAsFixed(1)),
                if (e.ttc != null) l.alertTtcValue(e.ttc!.toStringAsFixed(1)),
                '${l.alertChannels}: '
                    '${e.channels.map(l.channel).join(', ')}',
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Henüz geliştirilmemiş ekranlar için dürüst yer tutucu.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.phase});

  final String phase;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(child: Text(context.l10n.moreComingPhase(phase))),
  );
}

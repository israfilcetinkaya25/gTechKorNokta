import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../core/math/vec2.dart';
import '../../domain/algorithms/mounting_guide.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/vehicle.dart';
import '../common/widgets.dart';
import '../layout/sensor_layout_screen.dart';
import '../more/more_screens.dart' show sensorIcon;

/// Teknik montaj rehberi: etkin araç profili için önerilen sensör
/// yerleşimi ve genel montaj yönergeleri. Öneriler ÖRNEK değerlerdir.
class MountingGuideScreen extends ConsumerWidget {
  const MountingGuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final profile = ref.watch(activeProfileProvider);
    final recommended = profile.copyWith(
      sensors: MountingGuide.recommendedSensors(profile),
    );
    final items = MountingGuide.recommendations(profile);

    String typeTips(SensorType t) => switch (t) {
      SensorType.ultrasonic => l.mntUltrasonicTips,
      SensorType.lidar => l.mntLidarTips,
      SensorType.camera => l.mntCameraTips,
      _ => l.mntRadarTips,
    };

    Widget textCard(String title, List<String> paragraphs, {Key? key}) => Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            for (final p in paragraphs)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(p)),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.titleMountingGuide)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(
            children: [
              TagChip(l.sampleTag),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.mntFor(profile.name, l.vehicleType(profile.type)),
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l.mntDisclaimer,
            key: const ValueKey('mount_disclaimer'),
            style: theme.textTheme.bodySmall,
          ),
          SectionTitle(l.mntLayoutTitle),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 300,
              child: CustomPaint(
                painter: SensorLayoutPainter(
                  profile: recommended,
                  sensors: recommended.sensors,
                  selectedId: null,
                  scheme: theme.colorScheme,
                ),
                size: Size.infinite,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const ValueKey('mount_open_editor'),
              onPressed: () => context.push('/more/layout'),
              icon: const Icon(Icons.edit_location_alt_outlined),
              label: Text(l.mntOpenEditor),
            ),
          ),
          SectionTitle(l.mntCoverageTitle),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                key: const ValueKey('mount_coverage'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.layCoverageNote, style: theme.textTheme.bodySmall),
                  for (final c in MountingGuide.recommendedCoverage(profile))
                    InfoRow(_zoneLabel(context, c.zone), Fmt.percent(c.ratio)),
                ],
              ),
            ),
          ),
          SectionTitle(l.mntSensorsTitle),
          for (final r in items) _RecommendationCard(r),
          SectionTitle(l.mntTypeTitle),
          for (final t in MountingGuide.sensorTypes(profile))
            textCard(l.sensorType(t), [typeTips(t)]),
          SectionTitle(l.mntPhoneTitle),
          textCard(l.mntPhoneTitle, [
            l.mntPhoneTips,
          ], key: const ValueKey('mount_phone')),
          SectionTitle(l.mntSafetyTitle),
          textCard(l.mntSafetyTitle, [
            l.mntSafety1,
            l.mntSafety2,
            l.mntSafety3,
            l.mntSafety4,
          ], key: const ValueKey('mount_safety')),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

String _zoneLabel(BuildContext context, RiskZone z) {
  final l = context.l10n;
  return l.layZoneLabel(l.zoneKind(z.kind), l.side(z.side));
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard(this.r);

  final MountingRecommendation r;

  static String _d(double v) => v.abs().toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final s = r.sensor;

    final String longitudinal;
    if (r.nearerRear) {
      longitudinal = r.fromRearEnd.abs() < 0.005
          ? l.mntAtRearEnd
          : r.fromRearEnd > 0
          ? l.mntFromRear(_d(r.fromRearEnd))
          : l.mntBehindRear(_d(r.fromRearEnd));
    } else {
      longitudinal = r.fromFrontEnd.abs() < 0.005
          ? l.mntAtFrontEnd
          : r.fromFrontEnd > 0
          ? l.mntFromFront(_d(r.fromFrontEnd))
          : l.mntAheadFront(_d(r.fromFrontEnd));
    }
    final lateral = r.fromCenterline.abs() < 0.005
        ? l.mntCenter
        : r.fromCenterline > 0
        ? l.mntLeftOfCenter(_d(r.fromCenterline))
        : l.mntRightOfCenter(_d(r.fromCenterline));
    final direction = switch (r.facing) {
      FacingDirection.forward => l.mntDirForward,
      FacingDirection.forwardLeft => l.mntDirForwardLeft,
      FacingDirection.left => l.mntDirLeft,
      FacingDirection.rearLeft => l.mntDirRearLeft,
      FacingDirection.rear => l.mntDirRear,
      FacingDirection.rearRight => l.mntDirRearRight,
      FacingDirection.right => l.mntDirRight,
      FacingDirection.forwardRight => l.mntDirForwardRight,
    };
    final zones = r.zones.isEmpty
        ? l.mntCoversNone
        : r.zones
              .map(
                (c) => l.mntZoneRatio(
                  Fmt.percent(c.ratio),
                  _zoneLabel(context, c.zone),
                ),
              )
              .join(', ');
    return Card(
      key: ValueKey('mount_sensor_${s.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  sensorIcon(s.type),
                  color: SensorLayoutPainter.typeColor(s.type),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(s.name, style: theme.textTheme.titleSmall),
                ),
                Text(l.sensorType(s.type), style: theme.textTheme.bodySmall),
              ],
            ),
            InfoRow(l.mntPosition, longitudinal),
            InfoRow(
              l.mntLateral,
              r.outsideBody > 0
                  ? '$lateral · ${l.mntOutside(_d(r.outsideBody))}'
                  : lateral,
            ),
            InfoRow(l.mntHeight, Fmt.m(s.pose.z, digits: 2)),
            InfoRow(
              l.mntFacing,
              l.mntFacingValue(
                '${radToDeg(normalizeAngle(s.pose.yaw)).round()}',
                direction,
              ),
            ),
            InfoRow(
              l.mntFovRange,
              l.mntFovRangeValue(
                '${radToDeg(s.fov).round()}',
                s.maxRange.toStringAsFixed(s.maxRange < 10 ? 1 : 0),
              ),
            ),
            InfoRow(l.mntCovers, zones),
          ],
        ),
      ),
    );
  }
}

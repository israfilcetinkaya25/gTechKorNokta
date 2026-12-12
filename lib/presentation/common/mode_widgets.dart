import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/session_controller.dart';
import '../../domain/models/enums.dart';
import '../../infrastructure/sensors/phone_sensor_provider.dart';
import 'widgets.dart';

/// Oturumdaki verinin kaynağını gösteren etiketler. Sentetik ve gerçek veri
/// her zaman ayrı etiketlenir.
List<Widget> sourceTags(BuildContext context, SessionState session) {
  final l = context.l10n;
  return [
    if (session.usesSimulation) TagChip(l.syntheticTag),
    if (session.usesPhone)
      TagChip(l.realTag, color: Theme.of(context).colorScheme.primary),
  ];
}

IconData modeIcon(OperatingMode m) => switch (m) {
  OperatingMode.fullSimulation => Icons.science_outlined,
  OperatingMode.phoneSensors => Icons.smartphone,
  OperatingMode.hybrid => Icons.merge_type,
  OperatingMode.replay => Icons.replay,
};

/// Çalışma modu seçimi. Mod değişince oturum baştan kurulur.
Future<void> showModePicker(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (ctx) => Consumer(
    builder: (ctx, ref, _) {
      final l = ctx.l10n;
      final current = ref.watch(
        settingsProvider.select((s) => s.operatingMode),
      );
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l.modeChoose,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            for (final m in OperatingMode.values)
              ListTile(
                key: ValueKey('mode_${m.name}'),
                enabled: m != OperatingMode.replay,
                selected: m == current,
                leading: Icon(modeIcon(m)),
                title: Text(l.mode(m)),
                subtitle: Text(
                  m == OperatingMode.replay
                      ? '${l.modeDescription(m)} ${l.modeReplayPending}'
                      : l.modeDescription(m),
                ),
                trailing: m == current ? const Icon(Icons.check) : null,
                onTap: () {
                  ref
                      .read(settingsProvider.notifier)
                      .change((s) => s.copyWith(operatingMode: m));
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      );
    },
  ),
);

/// Seçili modun ne yaptığını ve sınırını açıklayan not (tam simülasyonda
/// gösterilmez).
class ModeNote extends StatelessWidget {
  const ModeNote(this.mode, {super.key});

  final OperatingMode mode;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = switch (mode) {
      OperatingMode.phoneSensors => l.modePhoneNote,
      OperatingMode.hybrid => l.modeHybridNote,
      _ => null,
    };
    if (text == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(modeIcon(mode), color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// Telefon sensörlerinin son ham değerleri. Ölçülmeyen değerler "ölçülmedi"
/// olarak gösterilir; yerine sayı yazılmaz.
class PhoneLiveCard extends StatelessWidget {
  const PhoneLiveCard({super.key, required this.data, required this.kmh});

  final PhoneLiveData data;
  final bool kmh;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    String vec(Vec3? v) => v == null
        ? l.notMeasured
        : l.vec3Value(
            v.x.toStringAsFixed(2),
            v.y.toStringAsFixed(2),
            v.z.toStringAsFixed(2),
          );
    final fix = data.fix;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.phoneLiveTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                TagChip(l.realTag, color: theme.colorScheme.primary),
              ],
            ),
            const SizedBox(height: 6),
            InfoRow('${l.phoneAccel} (m/s²)', vec(data.accel)),
            InfoRow('${l.phoneGyro} (rad/s)', vec(data.gyro)),
            InfoRow(
              l.phoneYawRate,
              data.yawRate == null
                  ? l.notMeasured
                  : l.radPerSec(data.yawRate!.toStringAsFixed(3)),
            ),
            InfoRow(l.phoneLocation, switch (data.location) {
              LocationAccess.granted => l.phoneLocationGranted,
              LocationAccess.denied => l.phoneLocationDenied,
              LocationAccess.serviceDisabled => l.phoneLocationServiceOff,
              null => l.phoneLocationNotAsked,
            }),
            InfoRow(
              l.phoneGpsSpeed,
              fix?.speed == null
                  ? l.notMeasured
                  : Fmt.speed(fix!.speed, kmh: kmh),
            ),
            InfoRow(
              l.phoneGpsAccuracy,
              fix?.accuracy == null
                  ? l.notMeasured
                  : '± ${Fmt.m(fix!.accuracy, digits: 0)}',
            ),
            const SizedBox(height: 4),
            Text(l.phoneMountNote, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

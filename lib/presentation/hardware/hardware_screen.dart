import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/session_controller.dart';
import '../../domain/algorithms/hardware_protocol.dart';
import '../../domain/models/enums.dart';
import '../common/widgets.dart';

String hardwareErrorText(AppLocalizations l, HardwareLineError e) =>
    switch (e) {
      HardwareLineError.malformed => l.hwErrMalformed,
      HardwareLineError.tooLong => l.hwErrTooLong,
      HardwareLineError.badChecksum => l.hwErrChecksum,
      HardwareLineError.badVersion => l.hwErrVersion,
      HardwareLineError.unknownType => l.hwErrType,
      HardwareLineError.badPayload => l.hwErrPayload,
      HardwareLineError.noHandshake => l.hwErrNoHandshake,
      HardwareLineError.unknownSensor => l.hwErrUnknownSensor,
      HardwareLineError.typeMismatch => l.hwErrTypeMismatch,
      HardwareLineError.outOfOrder => l.hwErrOutOfOrder,
      HardwareLineError.badTimestamp => l.hwErrTimestamp,
    };

/// Harici donanım bağlantısı: protokol durumu ve sahte düğüm denemesi.
/// Gerçek donanım bağlantısı bu sürümde yoktur ve öyle sunulmaz.
class HardwareScreen extends ConsumerWidget {
  const HardwareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);
    final session = ref.watch(sessionProvider);
    final hw = session.hardware;
    final usesSim =
        session.mode == OperatingMode.fullSimulation ||
        session.mode == OperatingMode.hybrid;

    Widget card(String title, List<Widget> children, {Key? key}) => Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            ...children,
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.titleHardware)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            key: const Key('hw_disclaimer'),
            color: theme.colorScheme.errorContainer,
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                l.hwDisclaimer,
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Column(
              children: [
                SwitchListTile(
                  key: const Key('hw_mock_switch'),
                  title: Text(l.hwMockSwitch),
                  subtitle: Text(l.hwMockSwitchHint),
                  value: settings.mockHardwareEnabled,
                  onChanged: (v) =>
                      ctrl.change((s) => s.copyWith(mockHardwareEnabled: v)),
                ),
                SwitchListTile(
                  key: const Key('hw_fault_switch'),
                  title: Text(l.hwFaultSwitch),
                  subtitle: Text(l.hwFaultSwitchHint),
                  value: settings.mockHardwareFaults,
                  onChanged: settings.mockHardwareEnabled
                      ? (v) => ctrl.change(
                          (s) => s.copyWith(mockHardwareFaults: v),
                        )
                      : null,
                ),
                if (settings.mockHardwareEnabled && !usesSim)
                  Padding(
                    key: const Key('hw_needs_sim'),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Text(
                      l.hwNeedsSim,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
              ],
            ),
          ),
          if (hw == null)
            card(l.hwStatus, [
              Text(l.hwNotActive),
            ], key: const Key('hw_inactive'))
          else ...[
            card(l.hwStatus, [
              if (hw.synthetic)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: TagChip(
                    l.hwMockTag,
                    key: const Key('hw_mock_tag'),
                    color: theme.colorScheme.error,
                  ),
                ),
              InfoRow(
                l.hwStatus,
                !hw.connected
                    ? l.hwDisconnected
                    : hw.handshakeDone
                    ? l.hwConnected
                    : l.hwWaitingHello,
                key: const Key('hw_state'),
              ),
              InfoRow(l.hwTransport, hw.transportName),
              InfoRow(l.hwProtocol, 'GT${HardwareProtocol.version}'),
              InfoRow(l.hwNode, hw.node ?? '—'),
              InfoRow(l.hwFirmware, hw.firmware ?? '—'),
              InfoRow(
                l.hwClockOffset,
                hw.clockOffset == null
                    ? '—'
                    : '${hw.clockOffset!.toStringAsFixed(3)} s',
              ),
              InfoRow(l.hwAnnounced, '${hw.announcedSensors.length}'),
              if (hw.transportError != null)
                Text(
                  hw.transportError!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              if (session.time == 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(l.hwStartHint, style: theme.textTheme.bodySmall),
                ),
            ], key: const Key('hw_status')),
            card(l.hwLines, [
              InfoRow(
                l.hwLines,
                '${hw.linesReceived}',
                key: const Key('hw_lines'),
              ),
              InfoRow(
                l.hwAccepted,
                '${hw.framesAccepted}',
                key: const Key('hw_accepted'),
              ),
              InfoRow(
                l.hwRejected,
                '${hw.linesRejected}',
                key: const Key('hw_rejected'),
              ),
              InfoRow(l.hwLost, '${hw.framesLost}', key: const Key('hw_lost')),
              InfoRow(
                l.hwLastError,
                hw.lastError == null
                    ? l.hwNoError
                    : '${hardwareErrorText(l, hw.lastError!)}'
                          ' (${hw.lastErrorAt!.toStringAsFixed(1)} s)',
                key: const Key('hw_last_error'),
              ),
            ], key: const Key('hw_counters')),
            if (hw.rejectedBy.isNotEmpty)
              card(l.hwRejectReasons, [
                for (final e in HardwareLineError.values)
                  if (hw.rejectedBy[e] != null)
                    InfoRow(hardwareErrorText(l, e), '${hw.rejectedBy[e]}'),
              ], key: const Key('hw_reasons')),
          ],
          card(l.hwProtocolTitle, [Text(l.hwProtocolBody)]),
        ],
      ),
    );
  }
}

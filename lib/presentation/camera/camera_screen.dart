import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/session_controller.dart';
import '../../app/theme.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/measurements.dart';
import '../../infrastructure/camera/camera_detection_source.dart';
import '../../infrastructure/sensors/camera_sensor_provider.dart';
import '../common/mode_widgets.dart';
import '../common/widgets.dart';

/// Kamera ve cihaz üstü nesne algılama ekranı.
///
/// Kamera yalnızca kullanıcı burada açtığında ve oturum çalışırken
/// kullanılır. Görüntü kaydedilmez; mesafe değerleri "tahmin" olarak
/// etiketlenir.
class CameraScreen extends ConsumerWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final session = ref.watch(sessionProvider);
    final ctrl = ref.read(sessionProvider.notifier);
    final modeOk = session.usesPhone;
    final cam = session.camera;

    return Scaffold(
      appBar: AppBar(title: Text(l.titleCamera)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(l.camPrivacy)),
            ],
          ),
          const SizedBox(height: 8),
          if (!modeOk) ...[
            Text(l.camModeRequired),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonalIcon(
                key: const ValueKey('camera_choose_mode'),
                onPressed: () => showModePicker(context),
                icon: Icon(modeIcon(session.mode)),
                label: Text(l.modeChoose),
              ),
            ),
          ] else ...[
            SwitchListTile(
              key: const ValueKey('camera_enable'),
              contentPadding: EdgeInsets.zero,
              title: Text(l.camUseInSession),
              subtitle: Text(l.camUseInSessionDesc),
              value: settings.cameraEnabled,
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .change((s) => s.copyWith(cameraEnabled: v)),
            ),
            if (cam != null) ...[
              Row(
                children: [
                  FilledButton.icon(
                    key: const ValueKey('camera_start'),
                    onPressed: session.isRunning ? ctrl.pause : ctrl.start,
                    icon: Icon(
                      session.isRunning ? Icons.pause : Icons.play_arrow,
                    ),
                    label: Text(session.isRunning ? l.pause : l.start),
                  ),
                  const SizedBox(width: 12),
                  TagChip(l.realTag, color: theme.colorScheme.primary),
                ],
              ),
              const SizedBox(height: 8),
              _Preview(session: session, data: cam),
              const SizedBox(height: 8),
              _Stats(data: cam),
              SectionTitle(l.camDetections),
              if (cam.measurements.isEmpty)
                Text(l.camNoDetections, style: theme.textTheme.bodySmall)
              else
                for (final d in cam.measurements) _DetectionTile(d),
              const SizedBox(height: 8),
              Text(
                '${l.camThreshold}: '
                '${Fmt.percent(settings.cameraConfidenceThreshold)}',
              ),
              Slider(
                value: settings.cameraConfidenceThreshold.clamp(0.3, 0.9),
                min: 0.3,
                max: 0.9,
                divisions: 12,
                onChanged: (v) => ref
                    .read(settingsProvider.notifier)
                    .change((s) => s.copyWith(cameraConfidenceThreshold: v)),
              ),
              if (session.mode == OperatingMode.hybrid) ...[
                Text(l.camHybridNote, style: theme.textTheme.bodySmall),
                const SizedBox(height: 6),
              ],
              Text(l.camAssumptionNote, style: theme.textTheme.bodySmall),
            ],
          ],
        ],
      ),
    );
  }
}

class _Preview extends ConsumerWidget {
  const _Preview({required this.session, required this.data});

  final SessionState session;
  final CameraLiveData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final result = data.result;
    final preview = session.isRunning && data.access == CameraAccess.granted
        ? ref.read(appServicesProvider).camera.buildPreview()
        : null;

    if (preview == null) {
      final String message;
      if (!session.isRunning) {
        message = l.camStartHint;
      } else {
        message = switch (data.access) {
          CameraAccess.denied => l.camAccessDenied,
          CameraAccess.unavailable =>
            data.error == null
                ? l.camAccessUnavailable
                : '${l.camAccessUnavailable}\n${data.error}',
          _ => l.camOpening,
        };
      }
      return Container(
        key: const ValueKey('camera_placeholder'),
        height: 200,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(message, textAlign: TextAlign.center),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 420),
      child: AspectRatio(
        // İlk kare işlenene kadar tipik dik kamera oranı kullanılır.
        aspectRatio: result?.aspect ?? 3 / 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              preview,
              CustomPaint(
                painter: _BoxPainter(
                  data.measurements,
                  labelOf: (d) =>
                      '${l.objectClass(d.objectClass)} '
                      '${Fmt.percent(d.confidence)}',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter(this.detections, {required this.labelOf});

  final List<CameraDetection> detections;
  final String Function(CameraDetection d) labelOf;

  @override
  void paint(Canvas canvas, Size size) {
    final color = RiskStyle.of(RiskLevel.medium).color;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = color;
    for (final d in detections) {
      final b = d.bbox;
      if (b == null) continue;
      final rect = Rect.fromLTRB(
        b.left * size.width,
        b.top * size.height,
        b.right * size.width,
        b.bottom * size.height,
      );
      canvas.drawRect(rect, stroke);
      final tp = TextPainter(
        text: TextSpan(
          text: ' ${labelOf(d)} ',
          style: TextStyle(
            color: Colors.black,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            backgroundColor: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width);
      final dy = rect.top - tp.height < 0 ? rect.top : rect.top - tp.height;
      tp.paint(canvas, Offset(rect.left, dy));
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) => old.detections != detections;
}

class _Stats extends StatelessWidget {
  const _Stats({required this.data});

  final CameraLiveData data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final r = data.result;
    return Column(
      children: [
        InfoRow(l.camModel, data.modelName ?? l.notMeasured),
        InfoRow(
          l.camFps,
          data.fps == null
              ? l.notMeasured
              : l.camFpsValue(data.fps!.toStringAsFixed(1)),
        ),
        InfoRow(
          l.camLatency,
          r == null
              ? l.notMeasured
              : l.camMsValue((r.latencyMicros / 1000).toStringAsFixed(0)),
        ),
        InfoRow(l.camFrames, '${data.frames}'),
        if (data.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${l.camError}: ${data.error}',
              key: const ValueKey('camera_error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}

class _DetectionTile extends StatelessWidget {
  const _DetectionTile(this.d);

  final CameraDetection d;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final range = d.estimatedRange;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.center_focus_weak),
      title: Text(
        '${l.objectClass(d.objectClass)} · ${Fmt.percent(d.confidence)}',
      ),
      subtitle: Text(
        '${l.camBearing}: ${Fmt.deg(d.azimuth)} · '
        '${range == null ? l.camNoRangeEstimate : l.camRangeEstimate(range.toStringAsFixed(0))}',
      ),
    );
  }
}
